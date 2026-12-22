import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/prayer_time.dart';
import '../../services/campaign_names.dart';
import '../../services/device_timezone.dart';
import '../../services/reminders_format.dart';
import '../../state/app_state.dart';
import '../../state/prayer_times.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../cards/elevated_card.dart';
import '../forms/checked_field.dart';
import '../inputs/field_error_text.dart';
import '../inputs/select_field.dart';
import '../inputs/time_field.dart';
import '../inputs/timezone_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/plus_icon.dart';
import '../misc/titles.dart';
import 'reminder_status.dart';
import 'add_to_calendar_button.dart';
import 'weekday_selector.dart';

/// The most prayer times one sign-up adds, as on the web.
const int kMaxTimesPerSignup = 10;

/// The prayer times of a sign-up to [campaignKey], in the shape the web's
/// sign-up form makes them: a time, its days (weekdays, or for a monthly
/// campaign a day of the month or the first weekday of the month), and how
/// long when the campaign asks. One time zone covers them all. Below them it
/// says how the person is reminded ([ReminderStatus]).
///
/// A new sign-up can hold several times, except on a personal-start campaign,
/// which has one (decision D24). Given [initial], it edits that one time.
class PrayerTimeForm extends StatefulWidget {
  const PrayerTimeForm({
    super.key,
    required this.campaignKey,
    this.campaign,
    this.initial,
    this.onSaved,
    this.onDelete,
    this.onChanged,
    this.saveLabel,
    this.title,
    this.campaignField,
    this.formKey,
  });

  final String campaignKey;

  /// The campaign, when the caller has it (one not followed yet). Otherwise
  /// it is looked up in the campaign list.
  final Campaign? campaign;
  final PrayerTime? initial;
  final Future<void> Function(List<PrayerTime>)? onSaved;
  final Future<void> Function()? onDelete;

  /// The times as they stand after each change, or null while one is
  /// incomplete: for a caller with its own buttons (the wizard).
  final ValueChanged<List<PrayerTime>?>? onChanged;
  final String? saveLabel;
  final String? title;

  /// Shown under the title: the choice of campaign, when the caller offers
  /// one.
  final Widget? campaignField;

  /// For a caller with its own buttons, to check the form with [checkFields].
  final GlobalKey<FormState>? formKey;

  @override
  State<PrayerTimeForm> createState() => _PrayerTimeFormState();
}

/// One time being filled in.
class _Draft {
  _Draft({
    required this.id,
    required this.time,
    required this.weekdays,
    required this.monthDay,
    this.duration,
  });

  final String id;

  /// Finds the draft's card, to scroll a new one into view.
  final GlobalKey cardKey = GlobalKey();
  TimeOfDay time;

  /// Dart weekdays; all seven is daily.
  Set<int> weekdays;

  /// A monthly campaign's day: `d1`, `d15`, or `w<server weekday>` for the
  /// first of that weekday.
  String monthDay;
  int? duration;
}

/// The days of the month the server allows a monthly prayer time on.
const List<int> _monthDays = [1, 15];

class _PrayerTimeFormState extends State<PrayerTimeForm> {
  late final List<_Draft> _drafts;
  String? _timezone;
  bool _saving = false;
  late final _formKey = widget.formKey ?? GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    _drafts = [
      t == null
          ? _blank()
          : _Draft(
              id: t.id,
              time: TimeOfDay(hour: t.hour, minute: t.minute),
              weekdays: {
                ...t.weekdays ?? const [1, 2, 3, 4, 5, 6, 7],
              },
              monthDay: t.dayOfMonth != null
                  ? 'd${t.dayOfMonth}'
                  : t.frequency == 'monthly' && t.daysOfWeek.isNotEmpty
                  ? 'w${t.daysOfWeek.first}'
                  : 'd${_monthDays.first}',
              duration: t.durationMin,
            ),
    ];
    _timezone = t?.timezone;
    if (_timezone == null) {
      deviceTimezone().then((zone) {
        if (!mounted) return;
        setState(() => _timezone = zone);
        _emitChanged();
      });
    }
    if (widget.onChanged != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _emitChanged());
    }
  }

  _Draft _blank() => _Draft(
    id: PrayerTimesArea.newId(),
    time: const TimeOfDay(hour: 8, minute: 0),
    weekdays: {1, 2, 3, 4, 5, 6, 7},
    monthDay: 'd${_monthDays.first}',
  );

  Campaign? get _campaign =>
      widget.campaign ?? knownCampaign(widget.campaignKey);

  bool get _monthly =>
      _campaign?.cadence == 'monthly' || widget.initial?.frequency == 'monthly';

  bool get _personalStart =>
      _campaign?.personalStart ??
      app.campaigns.value.bySlug(widget.campaignKey)?.personalStart ??
      false;

  /// Prayer times the person already has in this campaign.
  int get _held => app.prayerTimes.forCampaign(widget.campaignKey).length;

  /// The campaign holds as many prayer times as it can with these drafts.
  bool get _atCampaignLimit =>
      widget.initial == null &&
      _held + _drafts.length >= maxPrayerTimesPerCampaign;

  bool get _canAddAnother =>
      widget.initial == null &&
      !_personalStart &&
      _drafts.length < kMaxTimesPerSignup &&
      !_atCampaignLimit;

  /// Whether this campaign's prayer times say how long.
  bool get _asksDuration =>
      _campaign != null &&
      _campaign!.durationRule != 'hidden' &&
      _campaign!.durationOptions.isNotEmpty;

  List<PrayerTime>? _currentValid() {
    final zone = _timezone;
    if (zone == null) return null;
    final times = <PrayerTime>[];
    for (final d in _drafts) {
      final t = _timeOf(d, zone);
      if (t == null) return null;
      times.add(t);
    }
    return times;
  }

  PrayerTime? _timeOf(_Draft d, String zone) {
    if (!_monthly && d.weekdays.isEmpty) return null;
    final initial = widget.initial;
    final base = PrayerTime(
      id: d.id,
      serverId: initial?.serverId,
      campaignKey: widget.campaignKey,
      time: clockTime(d.time.hour, d.time.minute),
      timezone: zone,
      durationMin: _asksDuration
          ? d.duration ?? _campaign!.defaultDuration
          : initial?.durationMin,
      paused: initial?.paused ?? false,
      startsOn: initial?.startsOn,
      endsOn: initial?.endsOn,
      progress: initial?.progress,
    );
    if (_monthly) {
      final n = int.parse(d.monthDay.substring(1));
      return d.monthDay.startsWith('d')
          ? base.copyWith(frequency: 'monthly', dayOfMonth: n)
          : base.copyWith(frequency: 'monthly', daysOfWeek: [n]);
    }
    final all = d.weekdays.length == 7;
    return base.copyWith(
      frequency: all ? 'daily' : 'weekly',
      daysOfWeek: all
          ? const []
          : ([for (final w in d.weekdays) serverWeekdayOf(w)]..sort()),
    );
  }

  /// Adds a time and brings its card into view.
  void _addDraft() {
    final d = _blank();
    _change(() => _drafts.add(d));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final card = d.cardKey.currentContext;
      if (card == null || !card.mounted) return;
      Scrollable.ensureVisible(
        card,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  void _emitChanged() => widget.onChanged?.call(_currentValid());

  /// The person has changed something since the form opened.
  bool _edited = false;

  void _change(VoidCallback fn) {
    setState(() {
      fn();
      _edited = true;
    });
    _emitChanged();
  }

  Future<void> _save() async {
    if (checkFields(_formKey) != null) return;
    final onSaved = widget.onSaved;
    final next = _currentValid();
    if (_saving || onSaved == null || next == null) return;
    setState(() => _saving = true);
    try {
      await onSaved(next);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final title =
        widget.title ??
        (widget.initial != null ? l.editPrayerTime : l.newPrayerTime);
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title.isNotEmpty) ...[
            Center(child: H2(title)),
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (widget.campaignField case final field?) ...[
            field,
            const SizedBox(height: AppSpacing.xl),
          ],
          // Each time on its own card, as on the Prayer times screen, so
          // several read as separate prayer times.
          for (final (i, d) in _drafts.indexed) ...[
            ElevatedAppCard(
              key: d.cardKey,
              padding: AppSpacing.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_drafts.length > 1) _draftHeader(l, i, d),
                  ..._draftFields(context, l, d),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          if (_atCampaignLimit && !_personalStart) ...[
            HyphenatedText(
              l.prayerTimeLimitReached,
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          if (_canAddAnother) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _addDraft,
                icon: const PlusIcon(size: 16),
                label: HyphenatedText(l.addAnotherTime),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          TimezoneField(
            value: _timezone,
            onChanged: (zone) => _change(() => _timezone = zone),
          ),
          const SizedBox(height: AppSpacing.md),
          ReminderStatus(
            campaignKey: widget.campaignKey,
            paused: widget.initial?.paused ?? false,
          ),
          if (widget.initial case final saved?)
            Align(
              alignment: AlignmentDirectional.centerStart,
              // Saved first: the "saved" notice then offers the calendar.
              child: AddToCalendarButton(
                time: saved,
                enabled: !_edited,
                campaignName:
                    app.campaigns.value.bySlug(saved.campaignKey)?.name ?? '',
              ),
            ),
          if (widget.onSaved != null) ...[
            const SizedBox(height: AppSpacing.xxl),
            _buildButtonRow(l),
          ],
        ],
      ),
    );
  }

  Widget _draftHeader(AppStrings l, int i, _Draft d) => Row(
    children: [
      Expanded(
        child: HyphenatedText(
          l.prayerTimeNumber(i + 1),
          style: AppTypography.titleMedium,
        ),
      ),
      IconButton(
        tooltip: l.removeThisTime,
        icon: const Icon(Icons.close),
        onPressed: () => _change(() => _drafts.remove(d)),
      ),
    ],
  );

  List<Widget> _draftFields(BuildContext context, AppStrings l, _Draft d) {
    final campaign = _campaign;
    return [
      TimeField(
        label: l.time,
        value: d.time,
        onChanged: (t) => _change(() => d.time = t),
      ),
      const SizedBox(height: AppSpacing.xl),
      if (_monthly)
        SelectField<String>(
          label: l.dayOfMonth,
          value: d.monthDay,
          items: [
            for (final day in _monthDays)
              DropdownMenuItem(
                value: 'd$day',
                child: HyphenatedText(l.monthlyOnDay(day)),
              ),
            for (final weekday in weekdaysInLocaleOrder(context))
              DropdownMenuItem(
                value: 'w${serverWeekdayOf(weekday)}',
                child: HyphenatedText(
                  l.monthlyOnWeekday(fullWeekdayLabel(context, weekday)),
                ),
              ),
          ],
          onChanged: (v) {
            if (v != null) _change(() => d.monthDay = v);
          },
        )
      else ...[
        CheckedField(
          problem: d.weekdays.isEmpty ? l.questionRequired : null,
          builder: (errorText) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              HyphenatedText(
                requiredLabel(l.daysOfWeek),
                style: AppTypography.titleMedium,
              ),
              WeekdaySelector(
                selected: d.weekdays,
                onChanged: (s) => _change(() => d.weekdays = s),
              ),
              if (errorText != null) FieldErrorText(errorText),
            ],
          ),
        ),
      ],
      if (_asksDuration && campaign != null) ...[
        const SizedBox(height: AppSpacing.xl),
        SelectField<int>(
          label: l.prayerLength,
          value: d.duration ?? campaign.defaultDuration,
          items: [
            for (final minutes in campaign.durationOptions)
              DropdownMenuItem(
                value: minutes,
                child: HyphenatedText(l.minutesLabel(minutes)),
              ),
          ],
          onChanged: (minutes) => _change(() => d.duration = minutes),
        ),
      ],
    ];
  }

  Widget _buildButtonRow(AppStrings l) {
    final saveButton = ActionButton(
      label: widget.saveLabel ?? l.save,
      onPressed: _saving || _timezone == null ? null : _save,
      color: ActionButtonColor.secondary,
    );
    if (widget.onDelete != null) {
      // A button bar so delete + save sit side by side when they fit and stack
      // full width (instead of overflowing) when a large font scale widens
      // their labels.
      return ButtonBarWrap(
        leading: ActionButton(
          label: l.stopPrayerTime,
          color: ActionButtonColor.white,
          isOutlined: true,
          onPressed: _saving ? null : () => widget.onDelete!(),
        ),
        trailing: saveButton,
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [saveButton],
    );
  }
}
