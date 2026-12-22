import 'dart:async';
import 'dart:developer' as developer;

import 'package:mobile_prayer_tools/components/misc/triangle_icon.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/review_prompt.dart';
import '../../services/locale_controller.dart';

import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart' as intl;

import '../../strings/app_strings.dart';
import '../../layouts/page_scaffold.dart';
import '../../models/campaign.dart';
import '../../models/prayer_content.dart';
import '../../router.dart';
import '../../services/app_log.dart';
import '../../services/campaign_days.dart';
import '../../services/campaign_names.dart';
import '../../services/prayer_content_service.dart';
import '../../services/thank_you_verse_service.dart';
import '../../state/app_state.dart';
import '../../state/subscribed_campaigns.dart' show CampaignServerState;
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../feedback/report_campaign_sheet.dart';
import '../misc/share_prompt.dart';
import '../misc/app_icon.dart';
import '../misc/cached_data_builder.dart';
import '../misc/error_retry_view.dart';
import 'praying_now_banner.dart';
import 'praying_as_group.dart';
import 'prayer_timer.dart';
import 'prayer_content_skeleton.dart';
import '../nav/sheet_page.dart';
import 'campaign_not_started_view.dart';
import 'prayer_calendar_sheet.dart';
import 'prayer_day_list_sheet.dart';
import 'prayer_content_view.dart';
import 'prayer_thank_you_modal.dart';
import '../misc/hyphenated_text.dart';

const _minimumDurationInSeconds = 5;

/// Space under the page so the prayer timer, which floats over its end,
/// never covers the last button.
const double _timerClearance = 72;

/// How often a running session re-reports itself, and for how long. The server
/// treats a session's most recent report as its "last seen" time, so these pings
/// are what keep a live prayer visible in the "praying now" count. Mirrors the
/// web prayer page's cadence.
const _sessionPingInterval = Duration(seconds: 60);
const _sessionPingMaxAge = Duration(minutes: 15);

/// Renders the prayer content for a single campaign [slug] on a given day,
/// with day navigation, the Amen action, and prayer-session tracking.
///
/// A campaign that starts on a date is read by the calendar: a date bar, a
/// calendar to pick a day, from its start to today (or its last day once it
/// has ended). A personal-start campaign is read a day at a time from the
/// person's own start: "Day 3 of 40", and a list of the days they have
/// reached. One that hasn't started yet says when it will.
///
/// Used both by the Pray tab ([PrayScreen]) and the standalone deep-link screen.
/// [isActive] reports whether this view is the currently visible prayer surface
/// — it drives session start/stop (the Pray tab tracks `path == '/pray'`; the
/// standalone screen is always active while shown). The session and Amen posts
/// are keyed on [slug], so deep-linked prayers count for the right group.
class PrayerSessionView extends StatefulWidget {
  const PrayerSessionView({
    super.key,
    required this.slug,
    required this.isActive,
    this.initialDate,
    this.inPrayTab = false,
    this.header,
  });

  final String slug;
  final bool Function() isActive;
  final DateTime? initialDate;

  /// Whether this is the Pray tab's view rather than a standalone prayer
  /// screen. The calendar sheet it opens says so in its location, so the tab
  /// knows the user is still on it — choosing a day — and keeps its session
  /// and any deep-link override.
  final bool inPrayTab;

  /// Shown above the prayer, inside its scroll, and kept as it is when the
  /// prayer under it changes — the Pray tab's group cards. A change of [slug]
  /// then only fades the prayer itself: the view is not rebuilt for it.
  final Widget? header;

  @override
  State<PrayerSessionView> createState() => _PrayerSessionViewState();
}

class _PrayerSessionViewState extends State<PrayerSessionView>
    with WidgetsBindingObserver {
  /// The day on show of a campaign read by the calendar.
  late DateTime _date;

  /// The day on show of a personal-start campaign.
  late int _entry;

  /// The scroll the header and the prayer share; back to the top for a new
  /// day.
  final ScrollController _scroll = ScrollController();

  /// Which way the last change of day went: +1 later, -1 earlier. The date's
  /// words slide that way; nothing else in the bar moves.
  int _dayDirection = 0;
  DateTime? _openedAt;
  String? _sessionId;
  Timer? _sessionOpenTimer;
  Timer? _sessionPingTimer;
  bool _submitting = false;
  bool _amenFired = false;
  bool _sessionActive = false;

  /// How many prayed together in this session, when the person said so
  /// before the Amen; it goes with the Amen.
  int? _groupSize;

  /// Whether the day on show has a prayer: a day without one is no day
  /// prayed.
  bool _hasPrayer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    appRouter.routerDelegate.addListener(_onRouteChanged);
    app.campaigns.state.addListener(_onCampaignsChanged);
    campaignsPublished.addListener(_onCampaignsPublished);
    _placeAt(widget.initialDate);
    if (widget.isActive()) {
      _startSession();
    }
    _prefetchNeighbouringDays();
  }

  /// Once the day on show has loaded, the days either side of it — where the
  /// arrows go next — so stepping to one is a slide, not a skeleton. After the
  /// day on show, not alongside it, so they never slow it down.
  void _prefetchNeighbouringDays() {
    final day = _day;
    _load().then((_) {
      if (!mounted || day != _day) return;
      if (_canGoPrevious) {
        prefetchPrayer(slug: widget.slug, day: _neighbour(-1));
      }
      if (_canGoNext) {
        prefetchPrayer(slug: widget.slug, day: _neighbour(1));
      }
    }, onError: (_) {});
  }

  /// The campaign as the list last loaded it; null until it has.
  Campaign? get _campaign => knownCampaign(widget.slug);

  /// How long the person's prayer time for this campaign is, for the timer.
  int? get _prayerTimeMinutes => app.prayerTimes
      .forCampaign(widget.slug)
      .map((t) => t.durationMin)
      .nonNulls
      .firstOrNull;

  /// Read a day at a time from the person's own start, not by the calendar.
  bool get _personal => app.content.isPersonal(widget.slug);

  /// A campaign that starts on a date, before that date: nothing to pray.
  bool get _notStarted {
    final c = _campaign;
    return !_personal && c != null && notStarted(c, DateTime.now());
  }

  /// The API's day number of the prayer on show for [slug] (the old group's,
  /// as a session for it ends).
  int? _dayOf(String slug) => app.content.isPersonal(slug)
      ? _entry
      : app.content.dayNumber(slug, _date);

  int? get _day => _dayOf(widget.slug);

  /// The day number one step from the one on show.
  int? _neighbour(int by) => _personal
      ? _entry + by
      : app.content.dayNumber(widget.slug, _addDays(_date, by));

  /// The first date with a prayer: the campaign's start, once known.
  DateTime? get _firstDate {
    final start = _campaign?.startDate;
    return start == null ? null : localDate(start);
  }

  /// The last date with a prayer: today, or the campaign's end once it has
  /// ended.
  DateTime get _lastDate {
    final c = _campaign;
    return c == null
        ? _dateOnly(DateTime.now())
        : lastPrayerDate(c, DateTime.now());
  }

  /// [d] kept within the campaign's dates.
  DateTime _clampDate(DateTime d) {
    final day = _dateOnly(d);
    final first = _firstDate;
    if (day.isAfter(_lastDate)) return _lastDate;
    if (first != null && day.isBefore(first)) return first;
    return day;
  }

  /// Puts the view on the prayer for now — today's, the last one of a
  /// campaign that has ended, the person's own day of a personal-start one —
  /// or on [date], a dated deep link's day, kept within the campaign's.
  void _placeAt(DateTime? date) {
    _entry = app.content.latestEntry(widget.slug);
    _date = _clampDate(date ?? DateTime.now());
  }

  /// The campaign list has loaded: its dates and length now bound the days.
  /// After the frame, as it may have loaded during one.
  void _onCampaignsPublished() => scheduleMicrotask(() {
    if (!mounted) return;
    setState(() {
      _date = _clampDate(_date);
      _entry = _entry.clamp(1, app.content.latestEntry(widget.slug));
    });
  });

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouter.routerDelegate.removeListener(_onRouteChanged);
    app.campaigns.state.removeListener(_onCampaignsChanged);
    campaignsPublished.removeListener(_onCampaignsPublished);
    if (_sessionActive) {
      _endSession();
    }
    _cancelSessionPings();
    _scroll.dispose();
    super.dispose();
  }

  /// The Pray tab keeps this view and hands it a new [PrayerSessionView.slug]
  /// when the user switches group, rather than building another — so the
  /// cards above the prayer stay exactly as they were mid-swipe, and only the
  /// prayer fades. The old group's session ends here as it would have on
  /// dispose, and the new group's starts. The date on show stays, within the
  /// new group's dates; a personal-start group opens on the person's day.
  ///
  /// A new [PrayerSessionView.initialDate] (a dated deep link) moves to that
  /// day. When it goes back to null — the one-visit override has cleared — the
  /// view returns to today rather than staying on the linked day.
  @override
  void didUpdateWidget(PrayerSessionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final dateChanged = widget.initialDate != oldWidget.initialDate;
    final slugChanged = widget.slug != oldWidget.slug;
    if (!dateChanged && !slugChanged) return;
    // The session that ends belongs to the old group and the old day, so it
    // is recorded before either moves on.
    if (_sessionActive) _endSession(slug: oldWidget.slug);
    _cancelSessionPings();
    if (dateChanged) {
      _placeAt(widget.initialDate);
      _dayDirection = 0;
    } else {
      _entry = app.content.latestEntry(widget.slug);
      _date = _clampDate(_date);
    }
    if (widget.isActive()) _startSession(refreshCount: slugChanged);
    _prefetchNeighbouringDays();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    developer.log('App Lifecycle State: $state', name: 'pray_screen');
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (_sessionActive) {
        _endSession();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (widget.isActive() && !_sessionActive) {
        _startSession();
      }
    }
  }

  /// The person picked another language for this campaign (decision D13),
  /// or moved on a day in it: show the prayer in that language — the cache
  /// key names it — and the day bar as it now stands.
  void _onCampaignsChanged() => setState(() {});

  void _onRouteChanged() {
    final active = widget.isActive();
    if (active && !_sessionActive) {
      _startSession();
    } else if (!active && _sessionActive) {
      _endSession();
    }
  }

  /// [refreshCount] is false for a change of day, which is a new session but
  /// not a new visit, so the praying-now count isn't refetched for it.
  void _startSession({bool refreshCount = true}) {
    // Nothing to pray before the campaign starts, so nothing to record.
    if (_notStarted) return;
    _openedAt = DateTime.now();
    // Generated up front, not at the end: every report a session makes upserts
    // on this id, so the pings and the final Amen all land on one row rather
    // than creating several.
    _sessionId = app.prayer.newSessionId();
    _amenFired = false;
    _groupSize = null;
    _sessionActive = true;
    _scheduleSessionPings();
    // Refresh the praying-now count on every session start. This is the only
    // thing that moves the number: the Pray tab sits in an IndexedStack, so the
    // banner is never disposed and cannot refetch on mount. Fires on first open,
    // on app resume, and whenever the tab becomes current.
    final site = knownCampaign(widget.slug)?.siteSlug;
    if (refreshCount && site != null) {
      unawaited(app.prayer.refreshPrayingNow(site));
    }
    developer.log('Session started at: $_openedAt', name: 'pray_screen');
  }

  /// [slug] is the group the session was for — the old one, when the view
  /// has just been handed a new group.
  void _endSession({String? slug}) {
    _sessionActive = false;
    _cancelSessionPings();
    if (!_amenFired) {
      _amenFired = true;
      _recordAmenInBackground(slug ?? widget.slug);
    }
  }

  /// Reports the session as it runs, so it shows up in the "praying now" count
  /// for as long as the user is actually here.
  ///
  /// The first report waits out [_minimumDurationInSeconds] so that merely
  /// glancing at the screen doesn't register as a prayer session — the same
  /// threshold the end-of-session record already applies.
  void _scheduleSessionPings() {
    _cancelSessionPings();
    _sessionOpenTimer = Timer(
      const Duration(seconds: _minimumDurationInSeconds),
      () {
        _postSessionPing();
        // Past the threshold the day counts as prayed, as the server counts
        // it from this first ping: on a personal-start campaign the next day
        // opens tomorrow, even if the ping can't be sent now.
        if (_hasPrayer) unawaited(app.content.prayed(widget.slug, _day));
        _sessionPingTimer = Timer.periodic(_sessionPingInterval, (timer) {
          final openedAt = _openedAt;
          // Stop reporting well after anyone is plausibly still praying, rather
          // than pinging forever on a screen left open.
          if (openedAt != null &&
              DateTime.now().difference(openedAt) > _sessionPingMaxAge) {
            timer.cancel();
            return;
          }
          _postSessionPing();
        });
      },
    );
  }

  void _cancelSessionPings() {
    _sessionOpenTimer?.cancel();
    _sessionOpenTimer = null;
    _sessionPingTimer?.cancel();
    _sessionPingTimer = null;
  }

  /// One "still here" report, sent only while online (decision D20). A
  /// dropped ping only means this session is briefly missing from a count.
  void _postSessionPing() {
    final sessionId = _sessionId;
    if (_openedAt == null || sessionId == null || !_sessionActive) return;
    unawaited(
      app.prayer.ping(
        campaignKey: widget.slug,
        sessionId: sessionId,
        day: _day,
        language: app.content.languageFor(widget.slug),
      ),
    );
  }

  /// Records the session that is ending: in the history, and through the
  /// outbox to the server. A session left without the Amen button counts
  /// only past the minimum; [explicit] (the button) always counts.
  Future<void> _recordAmen(String slug, {bool explicit = false}) async {
    final openedAt = _openedAt;
    final sessionId = _sessionId;
    final groupSize = _groupSize;
    if (openedAt == null || sessionId == null) return;
    final seconds = DateTime.now().difference(openedAt).inSeconds;
    // A group's count is a prayer however short the session.
    if (!explicit &&
        groupSize == null &&
        seconds <= _minimumDurationInSeconds) {
      return;
    }
    final day = _dayOf(slug);
    await app.prayer.amen(
      campaignKey: slug,
      sessionId: sessionId,
      day: day,
      language: app.content.languageFor(slug),
      openedAt: openedAt,
      seconds: seconds,
      groupSize: groupSize,
    );
    if (_hasPrayer) await app.content.prayed(slug, day);
  }

  void _recordAmenInBackground(String slug) {
    _recordAmen(slug).catchError((Object e, StackTrace s) {
      // Best-effort background record; never surfaces to the user.
      reportError(e, s, reason: 'prayer session record failed (background)');
    });
  }

  Future<PrayerContentResponse> _load({bool forceRefresh = false}) =>
      fetchPrayerContent(
        slug: widget.slug,
        day: _day,
        forceRefresh: forceRefresh,
      );

  /// Moves to [date] (a campaign read by the calendar) or [entry] (a
  /// personal-start one) and repaints. The load itself is driven by
  /// [CachedDataBuilder] keying on the day, so stepping back to a day already
  /// read shows it immediately, with no skeleton.
  ///
  /// Stepping to another day is a new prayer session, not a continuation, as
  /// it is on the web where changing day is a full page navigation. The day
  /// being left is recorded first (unless Amen already did), and the new day
  /// gets a fresh session with its own id, so Amen works again there.
  void _show({DateTime? date, int? entry, required int direction}) {
    if (_sessionActive) _endSession();
    _cancelSessionPings();
    // Back to the top for the new day, gliding rather than jumping.
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
    setState(() {
      _dayDirection = direction;
      if (date != null) _date = _dateOnly(date);
      if (entry != null) _entry = entry;
      if (widget.isActive()) _startSession(refreshCount: false);
    });
    _prefetchNeighbouringDays();
  }

  /// Date-only value (midnight local), for day-boundary comparisons.
  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// [d] moved by whole calendar days. Built from the date's parts rather than
  /// adding a Duration, which is 24 real hours and lands on the wrong day
  /// across a daylight-saving change.
  DateTime _addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  bool get _canGoNext => _personal
      ? _entry < app.content.latestEntry(widget.slug)
      : _date.isBefore(_lastDate);

  bool get _canGoPrevious {
    if (_personal) return _entry > 1;
    final first = _firstDate;
    return first == null || _date.isAfter(first);
  }

  void _step(int by) {
    if (!(by < 0 ? _canGoPrevious : _canGoNext)) return;
    _personal
        ? _show(entry: _entry + by, direction: by)
        : _show(date: _addDays(_date, by), direction: by);
  }

  /// How far back the calendar reaches when the campaign's start isn't known
  /// yet (no day has loaded): far enough for any real campaign, and the
  /// server answers a day before its start with "no content".
  static const Duration _calendarFallbackReach = Duration(days: 365 * 2);

  /// Picks the day from a calendar, in a sheet over the prayer, rather than
  /// stepping one day at a time.
  Future<void> _openCalendar() async {
    final last = _lastDate;
    final picked = await pushSheet<DateTime>(
      context,
      widget.inPrayTab ? '/calendar?from=pray' : '/calendar',
      extra: PrayerCalendarArgs(
        selected: _date,
        firstDay: _firstDate ?? last.subtract(_calendarFallbackReach),
        lastDay: last,
      ),
    );
    if (!mounted || picked == null) return;
    if (_dateOnly(picked) == _date) return;
    _show(date: picked, direction: _dateOnly(picked).isAfter(_date) ? 1 : -1);
  }

  /// Picks a day of a personal-start campaign from the list of its days.
  Future<void> _openDayList() async {
    final followed = app.campaigns.value.bySlug(widget.slug);
    final picked = await pushSheet<int>(
      context,
      widget.inPrayTab ? '/days?from=pray' : '/days',
      extra: PrayerDayListArgs(
        selected: _entry,
        latest: app.content.latestEntry(widget.slug),
        prayed: followed?.progress.done ?? 0,
        total: _campaign?.entries,
      ),
    );
    if (!mounted || picked == null || picked == _entry) return;
    _show(entry: picked, direction: picked > _entry ? 1 : -1);
  }

  /// What the bar above the prayer says: the date, or "Day 3 of 40".
  String _dayLabel(AppStrings l10n) {
    if (!_personal) {
      return intl.DateFormat.yMMMMd(
        dateLocaleOf(Localizations.localeOf(context).toString()),
      ).format(_date);
    }
    final total = _campaign?.entries;
    return total == null
        ? l10n.dayNumber(_entry)
        : l10n.dayOfTotal(_entry, total);
  }

  /// A line above the bar once the campaign is over for this person: it has
  /// ended, or they have prayed every day of it.
  String? _overNote(AppStrings l10n) {
    final followed = app.campaigns.value.bySlug(widget.slug);
    if (_personal) {
      final finished =
          app.content.finishedEntries(widget.slug) ||
          followed?.serverState == CampaignServerState.finished;
      return finished ? l10n.campaignFinishedNote : null;
    }
    final c = _campaign;
    final ended =
        (c != null && hasEnded(c, DateTime.now())) ||
        followed?.serverState == CampaignServerState.ended;
    if (!ended) return null;
    final end = c?.endDate;
    return end == null
        ? l10n.campaignEndedNoteUndated
        : l10n.campaignEndedNote(
            intl.DateFormat.yMMMMd(
              dateLocaleOf(Localizations.localeOf(context).toString()),
            ).format(end),
          );
  }

  /// "Praying as a group?": held for the Amen, or added to the session
  /// already recorded.
  Future<void> _onGroup(int count) async {
    final sessionId = _sessionId;
    if (!_amenFired) {
      _groupSize = count;
    } else if (sessionId != null) {
      await app.prayer.addGroup(
        campaignKey: widget.slug,
        sessionId: sessionId,
        count: count,
      );
    }
  }

  Future<void> _onAmen() async {
    if (_submitting || _amenFired) return;
    final openedAt = _openedAt;
    if (openedAt == null) return;
    _amenFired = true;
    _sessionActive = false;
    _cancelSessionPings();
    setState(() => _submitting = true);
    try {
      await _recordAmen(widget.slug, explicit: true);
    } catch (error, stackTrace) {
      // Recording the prayer is best-effort; failures must not interrupt the
      // user's experience. Log for local dev and report as a non-fatal.
      developer.log(
        'Failed to record prayer session',
        name: 'prayer_session_view',
        error: error,
        stackTrace: stackTrace,
      );
      reportError(error, stackTrace, reason: 'prayer session record failed');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
    if (!mounted) return;
    // Announce the outcome for screen-reader users, since the visual
    // confirmation (the thank-you modal) isn't spoken automatically.
    SemanticsService.sendAnnouncement(
      View.of(context),
      AppStrings.of(context).prayerRecordedAnnouncement,
      Directionality.of(context),
    );
    // Each "Amen" advances the rotation, so a returning user gets a new verse.
    final verse = await nextThankYouVerse(
      Localizations.localeOf(context).languageCode,
    );
    if (!mounted) return;
    await showPrayerThankYouModal(context, verse: verse);
    if (!mounted) return;
    // One question at a time: sharing can wait for the next Amen.
    final asked = await maybeAskForReview(amens: await app.prayer.totalAmens());
    if (asked || !mounted) return;
    await maybePromptShare(context, widget.slug);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    if (_notStarted) return _notStartedView();
    final cacheKey = prayerContentCacheKey(slug: widget.slug, day: _day);
    final note = _overNote(l10n);
    return SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          if (note != null) _OverNote(note),
          _DayBar(
            label: _dayLabel(l10n),
            direction: _dayDirection,
            canGoPrevious: _canGoPrevious,
            canGoNext: _canGoNext,
            onPrevious: () => _step(-1),
            onNext: () => _step(1),
            onPick: _personal ? _openDayList : _openCalendar,
          ),
          Expanded(
            // A SingleChildScrollView + Column rather than a ListView: a
            // ListView collapsed the whole prayer into one merged semantics
            // node (TalkBack read the page at once, stopping only on
            // headings); this keeps every block its own accessibility stop.
            // The Column stretches so the full-bleed colour bands fill the
            // width.
            child: Stack(
              children: [
                SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.header case final header?)
                        ColoredBox(
                          color: context.palette.surface,
                          child: header,
                        ),
                      // One builder for every group and day: a change swaps the
                      // prayer in place — the old one stays up until the new one
                      // is here, then only the blocks that differ fade over —
                      // under a header and date bar that never rebuild for it.
                      // Only the very first load shows the skeleton.
                      CachedDataBuilder<PrayerContentResponse>(
                        cacheKey: cacheKey,
                        keepPreviousWhileLoading: true,
                        fadeDuration: const Duration(milliseconds: 220),
                        fetch: _load,
                        loading: (context) => const PrayerContentSkeleton(),
                        error: (context, retry) => PageContainer(
                          child: ErrorRetryView(
                            message: l10n.couldNotLoadPrayerContent,
                            onRetry: retry,
                          ),
                        ),
                        builder: (context, data) => _prayer(l10n, data),
                      ),
                      // Room for the timer over the end of the page.
                      const SizedBox(height: _timerClearance),
                    ],
                  ),
                ),
                if (_campaign case final campaign?)
                  PositionedDirectional(
                    end: AppSpacing.md,
                    bottom: AppSpacing.md,
                    child: PrayerTimer(
                      key: ValueKey(widget.slug),
                      siteSlug: campaign.siteSlug,
                      campaignName: campaign.name,
                      minutes: _prayerTimeMinutes,
                      lengths: campaign.durationOptions,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A campaign that hasn't started: when it will, under the group cards,
  /// in place of a date bar and a prayer.
  Widget _notStartedView() => SafeArea(
    child: SingleChildScrollView(
      controller: _scroll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.header case final header?)
            ColoredBox(color: context.palette.surface, child: header),
          CampaignNotStartedView(campaign: _campaign!),
        ],
      ),
    ),
  );

  /// One day's prayer: the action zone, then the information band.
  Widget _prayer(AppStrings l10n, PrayerContentResponse data) {
    _hasPrayer = data.hasContent;
    if (!data.hasContent) {
      return PageContainer(
        child: HyphenatedText(
          l10n.noPrayerContentAvailable,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium,
        ),
      );
    }
    // Everything below the Amen is information only. It is rendered on a
    // full-bleed `mutedSurface` band so the change of zone is unmistakable and
    // the Amen clearly reads as the end of the prayer action rather than
    // another block in the flow.
    final notices = data.copyrightNotices;
    final infoBlocks = <Widget>[
      if (notices.isNotEmpty)
        BlockSwap(
          child: _CopyrightNotices(
            // Changes only when the translations quoted do.
            key: ValueKey(notices.map((n) => n.id).join(',')),
            notices: notices,
          ),
        ),
      if (_campaign case final campaign?)
        ReportCampaignButton(campaign: campaign),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Action zone: an explicit white surface so the prayer content reads
        // as a distinct zone against both the app's patterned background and
        // the muted info band below. The scaffold is transparent over that
        // pattern, so without this the prayer section and the band have too
        // little contrast.
        ColoredBox(
          color: context.palette.surface,
          child: PageContainer(
            verticalPadding: AppSpacing.xs,
            bottomPadding: AppSpacing.xxxl,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PrayingNowBanner(),
                PrayerContentView(response: data),
                const SizedBox(height: AppSpacing.xxl),
                ActionButton(
                  label: l10n.amen,
                  onPressed: _submitting ? null : _onAmen,
                  color: ActionButtonColor.secondary,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrayingAsGroup(key: ValueKey(_sessionId), onSend: _onGroup),
              ],
            ),
          ),
        ),
        if (infoBlocks.isNotEmpty)
          ColoredBox(
            color: context.palette.surfaceMuted,
            child: PageContainer(
              verticalPadding: AppSpacing.xxxl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xxl,
                children: infoBlocks,
              ),
            ),
          ),
      ],
    );
  }
}

/// Header showing the day on show — a date, or "Day 3 of 40" — flanked by
/// previous/next day arrows. A tap on it picks a day.
///
/// The buttons are laid out as a `Row` using semantic previous/next roles, so
/// Flutter mirrors them automatically under RTL (Arabic): the visual left arrow
/// moves forward and the visual right arrow moves backward. Chevron glyphs are
/// chosen from the ambient text direction so the leading arrow always points
/// "back" and the trailing arrow "forward". Disabled arrows are greyed out.
class _DayBar extends StatefulWidget {
  const _DayBar({
    required this.label,
    required this.direction,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
  });

  final String label;

  /// Which way the last change of day went (+1 later, -1 earlier), for the
  /// way the date's words slide.
  final int direction;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  /// Opens the calendar or the list of days, from a tap on the label.
  final VoidCallback onPick;

  @override
  State<_DayBar> createState() => _DayBarState();
}

/// The bar stays as it is for a change of day — only the date's words slide
/// over — and never changes for a change of group.
///
/// A sideways swipe on the bar steps a day, as the arrows do: toward the
/// start of the row for the day before, as reading order runs. The swipe is
/// the bar's alone: it starts on the bar, so the tabs underneath don't move.
class _DayBarState extends State<_DayBar> {
  /// How far the current swipe has travelled.
  double _drag = 0;

  /// A swipe this long, or this fast, changes day.
  static const double _swipeDistance = 40;
  static const double _swipeVelocity = 300;

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final distance = _drag;
    _drag = 0;
    final moved = distance.abs() >= _swipeDistance
        ? distance
        : velocity.abs() >= _swipeVelocity
        ? velocity
        : 0.0;
    if (moved == 0) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Dragged toward the end of the row (right, in a left-to-right
    // language): the day before comes in from the start.
    final towardEnd = (moved > 0) != rtl;
    if (towardEnd) {
      if (widget.canGoPrevious) widget.onPrevious();
    } else {
      if (widget.canGoNext) widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final label = widget.label;
    final slide = 0.25 * widget.direction.sign * (isRtl ? -1 : 1);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => _drag = 0,
      onHorizontalDragUpdate: (d) => _drag += d.primaryDelta ?? 0,
      onHorizontalDragEnd: _onDragEnd,
      onHorizontalDragCancel: () => _drag = 0,
      child: ColoredBox(
        color: context.palette.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.md,
            children: [
              IconButton(
                icon: TriangleIcon(
                  direction: TriangleDirection.start,
                  color: widget.canGoPrevious
                      ? context.palette.primary
                      : context.palette.textMuted,
                  size: 12,
                ),
                tooltip: l10n.previousDay,
                onPressed: widget.canGoPrevious ? widget.onPrevious : null,
              ),
              Expanded(
                child: Tooltip(
                  message: l10n.chooseDay,
                  child: Semantics(
                    button: true,
                    hint: l10n.chooseDay,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: widget.onPick,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: AppSpacing.sm,
                          children: [
                            AppIcon(
                              AppIconName.calendar,
                              size: 18,
                              color: context.palette.primary,
                            ),
                            Flexible(
                              child: ClipRect(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 240),
                                  reverseDuration: const Duration(
                                    milliseconds: 120,
                                  ),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeIn,
                                  transitionBuilder: (child, animation) {
                                    final incoming =
                                        child.key == ValueKey(label);
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: Offset(
                                            incoming ? slide : -slide,
                                            0,
                                          ),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: HyphenatedText(
                                    label,
                                    key: ValueKey(label),
                                    textAlign: TextAlign.center,
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: TriangleIcon(
                  direction: TriangleDirection.end,
                  color: widget.canGoNext
                      ? context.palette.primary
                      : context.palette.onPrimary,
                  size: 12,
                ),
                tooltip: l10n.nextDay,
                onPressed: widget.canGoNext ? widget.onNext : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scripture copyright notices shown at the very bottom of the prayer content,
/// mirroring the web `PrayerFuelDisplay`: a thin left rule with small, italic,
/// muted lines — one per quoted translation.
class _CopyrightNotices extends StatelessWidget {
  const _CopyrightNotices({super.key, required this.notices});

  final List<CopyrightNotice> notices;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: context.palette.border, width: 2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xxs,
          children: [
            for (final notice in notices)
              HyphenatedText(
                notice.notice,
                style: AppTypography.caption.copyWith(
                  fontSize: AppTypography.xxs,
                  fontStyle: FontStyle.italic,
                  color: context.palette.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A line above the day bar once the campaign is over for this person —
/// ended, or every day prayed — so the prayers below read as ones to look
/// back on.
class _OverNote extends StatelessWidget {
  const _OverNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.surfaceMuted,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: HyphenatedText(
          text,
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(
            color: context.palette.textMuted,
          ),
        ),
      ),
    );
  }
}
