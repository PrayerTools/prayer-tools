import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/reminders_notifications.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// A countdown for the person's time of prayer, as the website's prayer page
/// has: a pill with the minutes left and a ring that fills as the time
/// passes, and a menu for its length and whether time's up makes a sound.
///
/// Its length is the one last picked for this site, else how long the
/// person's prayer time is ([minutes]), else 15 minutes. It counts down to
/// an end time, so it is right again after the phone has been locked, and
/// a notification says when time is up even then. Leaving the prayer takes
/// the notification back.
class PrayerTimer extends StatefulWidget {
  const PrayerTimer({
    super.key,
    required this.siteSlug,
    required this.campaignName,
    this.minutes,
    this.lengths = const [],
  });

  final String siteSlug;

  /// The notification's title.
  final String campaignName;

  /// How long the person's prayer time is, when they have one.
  final int? minutes;

  /// The lengths the campaign offers; the website's own list when none.
  final List<int> lengths;

  static const int defaultMinutes = 15;
  static const List<int> fallbackLengths = [5, 10, 15, 20, 30, 45, 60];

  @override
  State<PrayerTimer> createState() => _PrayerTimerState();
}

class _PrayerTimerState extends State<PrayerTimer> {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  int? _picked;
  bool _sound = true;
  DateTime? _endsAt;

  /// Time left once started; null before it has run.
  Duration? _remaining;
  Timer? _tick;

  String get _lengthKey => 'prayer_timer_length:${widget.siteSlug}';
  String get _soundKey => 'prayer_timer_sound:${widget.siteSlug}';

  int get _length => _picked ?? widget.minutes ?? PrayerTimer.defaultMinutes;
  Duration get _total => Duration(minutes: _length);
  bool get _running => _endsAt != null;
  bool get _done => _remaining == Duration.zero;

  List<int> get _lengths => {
    ...(widget.lengths.isEmpty ? PrayerTimer.fallbackLengths : widget.lengths),
    _length,
  }.toList()..sort();

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final length = await _prefs.getInt(_lengthKey);
    final sound = await _prefs.getBool(_soundKey);
    if (!mounted) return;
    setState(() {
      if (length != null && length > 0 && length <= 240) _picked = length;
      _sound = sound ?? true;
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    if (_running) unawaited(cancelTimerEnd());
    super.dispose();
  }

  void _update() {
    final end = _endsAt;
    if (end == null) return;
    final left = end.difference(DateTime.now());
    setState(() => _remaining = left.isNegative ? Duration.zero : left);
    if (_done) {
      _endsAt = null;
      _tick?.cancel();
      _tick = null;
      // The notification brings the sound; the phone buzzes here as well.
      HapticFeedback.heavyImpact();
    }
  }

  void _toggle() {
    if (_running) {
      _update();
      setState(() => _endsAt = null);
      _tick?.cancel();
      _tick = null;
      unawaited(cancelTimerEnd());
      return;
    }
    final from = _done || _remaining == null ? _total : _remaining!;
    final end = DateTime.now().add(from);
    setState(() {
      _endsAt = end;
      _remaining = from;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _update());
    _notify(end);
  }

  void _notify(DateTime end) {
    final l = AppStrings.of(context);
    unawaited(
      scheduleTimerEnd((
        at: end,
        title: widget.campaignName,
        body: l.timerNotificationBody,
        sound: _sound,
      )),
    );
  }

  void _choose(int minutes) {
    _tick?.cancel();
    _tick = null;
    setState(() {
      _picked = minutes;
      _endsAt = null;
      _remaining = null;
    });
    unawaited(cancelTimerEnd());
    unawaited(_prefs.setInt(_lengthKey, minutes));
  }

  void _setSound(bool on) {
    setState(() => _sound = on);
    unawaited(_prefs.setBool(_soundKey, on));
    if (_endsAt case final end?) _notify(end);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final p = context.palette;
    final background = _done ? p.success : p.primary;
    final foreground = onColorFor(background);
    final shown = _remaining ?? _total;
    final minutesLeft = (shown.inSeconds / 60).ceil();
    final progress = _total.inSeconds == 0
        ? 0.0
        : math.min(1.0, 1 - shown.inSeconds / _total.inSeconds);
    final label = _done ? l.timerDone : l.timerMin(minutesLeft);
    final icon = _done
        ? Icons.check
        : _running
        ? Icons.pause
        : Icons.play_arrow;
    final action = _done
        ? l.timerRestart
        : _running
        ? l.timerPause
        : l.timerStart;
    return Material(
      color: background,
      elevation: 4,
      // An outline in the page's colour, so the pill stands out over content
      // in the same brand colour (a verse block, say).
      shape: StadiumBorder(side: BorderSide(color: p.surface, width: 2)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: action,
            value: label,
            excludeSemantics: true,
            child: InkWell(
              onTap: _toggle,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.xs,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  AppSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    SizedBox.square(
                      dimension: 28,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 3,
                            color: foreground,
                            backgroundColor: foreground.withValues(alpha: 0.3),
                          ),
                          Icon(icon, size: 16, color: foreground),
                        ],
                      ),
                    ),
                    Text(
                      label,
                      style: AppTypography.bodySmall.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: 1,
            height: 24,
            color: foreground.withValues(alpha: 0.3),
          ),
          PopupMenuButton<int>(
            tooltip: l.timerLength,
            icon: Icon(Icons.expand_more, color: foreground),
            onSelected: (v) => v < 0 ? _setSound(!_sound) : _choose(v),
            itemBuilder: (context) => [
              for (final n in _lengths)
                CheckedPopupMenuItem<int>(
                  value: n,
                  checked: n == _length,
                  child: Text(l.timerMin(n)),
                ),
              const PopupMenuDivider(),
              CheckedPopupMenuItem<int>(
                value: -1,
                checked: _sound,
                child: Text(l.timerSound),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
