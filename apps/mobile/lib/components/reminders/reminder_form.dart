import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/prayer_time.dart';
import '../../services/campaign_names.dart';
import '../../services/device_timezone.dart';
import '../../state/app_state.dart';
import '../../state/prayer_times.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../inputs/adaptive_time_picker.dart';
import '../inputs/select_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import 'reminder_group_field.dart';
import 'weekday_selector.dart';

/// Edits one prayer time: which campaign, what time, and which days. The
/// days follow the campaign: weekdays for daily and weekly campaigns, a day
/// of the month for monthly ones. A campaign whose prayer times say how long
/// asks for that too.
class ReminderForm extends StatefulWidget {
  const ReminderForm({
    super.key,
    this.initial,
    this.onSaved,
    this.onDelete,
    this.onChanged,
    this.saveLabel,
    this.title,
  });

  final PrayerTime? initial;
  final Future<void> Function(PrayerTime)? onSaved;
  final Future<void> Function()? onDelete;
  final ValueChanged<PrayerTime?>? onChanged;
  final String? saveLabel;
  final String? title;

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

/// The days of the month the server allows a monthly prayer time on.
const List<int> _monthDays = [1, 15];

class _ReminderFormState extends State<ReminderForm> {
  late final String _id;
  late String _slug;
  late TimeOfDay _time;
  late Set<int> _weekdays;
  late int _dayOfMonth;
  int? _duration;
  String? _timezone;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    _id = t?.id ?? PrayerTimesArea.newId();
    // A new prayer time is for the campaign the user is currently praying
    // for: by far the most likely answer, and one tap saves without touching
    // it.
    _slug = t?.campaignKey ?? app.campaigns.active?.slug ?? '';
    _time = t != null
        ? TimeOfDay(hour: t.hour, minute: t.minute)
        : const TimeOfDay(hour: 8, minute: 0);
    _weekdays = {
      ...t?.weekdays ?? const [1, 2, 3, 4, 5, 6, 7],
    };
    _dayOfMonth = t?.dayOfMonth ?? _monthDays.first;
    _duration = t?.durationMin;
    _timezone = t?.timezone;
    if (_timezone == null) {
      deviceTimezone().then((zone) {
        if (!mounted) return;
        setState(() => _timezone = zone);
        _emitChanged();
      });
    }
    if (widget.onChanged != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onChanged!(_currentValid());
      });
    }
  }

  bool get _isEditing => widget.initial != null;

  Campaign? get _campaign => knownCampaign(_slug);

  bool get _monthly => _campaign?.cadence == 'monthly';

  /// Whether this campaign's prayer times say how long.
  bool get _asksDuration =>
      _campaign != null &&
      _campaign!.durationRule != 'hidden' &&
      _campaign!.durationOptions.isNotEmpty;

  bool get _canSave => !_saving && _currentValid() != null;

  PrayerTime? _currentValid() {
    final zone = _timezone;
    if (zone == null || _slug.isEmpty) return null;
    if (!_monthly && _weekdays.isEmpty) return null;
    final base = PrayerTime(
      id: _id,
      serverId: widget.initial?.serverId,
      campaignKey: _slug,
      time: clockTime(_time.hour, _time.minute),
      timezone: zone,
      durationMin: _asksDuration
          ? _duration ?? _campaign!.defaultDuration
          : widget.initial?.durationMin,
      paused: widget.initial?.paused ?? false,
      startsOn: widget.initial?.startsOn,
      endsOn: widget.initial?.endsOn,
      currentEntry: widget.initial?.currentEntry,
    );
    if (_monthly) {
      return base.copyWith(frequency: 'monthly', dayOfMonth: _dayOfMonth);
    }
    final all = _weekdays.length == 7;
    return base.copyWith(
      frequency: all ? 'daily' : 'weekly',
      daysOfWeek: all
          ? const []
          : ([for (final d in _weekdays) serverWeekdayOf(d)]..sort()),
    );
  }

  void _emitChanged() => widget.onChanged?.call(_currentValid());

  Future<void> _pickTime() async {
    final picked = await showAdaptiveTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null) {
      setState(() => _time = picked);
      _emitChanged();
    }
  }

  Future<void> _save() async {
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
    final saveLabel = widget.saveLabel ?? l.save;
    final title = widget.title ?? (_isEditing ? l.editReminder : l.newReminder);
    final campaign = _campaign;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: H2(title)),
        if (title.isNotEmpty) const SizedBox(height: AppSpacing.xxl),
        ReminderGroupField(
          slug: _slug,
          onChanged: (value) {
            setState(() {
              _slug = value;
              _duration = null;
            });
            _emitChanged();
          },
        ),
        if (app.campaigns.value.list.length > 1)
          const SizedBox(height: AppSpacing.xl),
        MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: _pickTime,
              borderRadius: BorderRadius.circular(28),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l.time,
                  suffixIcon: const Icon(Icons.access_time),
                ),
                child: HyphenatedText(
                  _time.format(context),
                  style: AppTypography.bodyMedium,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (_monthly)
          SelectField<int>(
            label: l.dayOfMonth,
            value: _dayOfMonth,
            items: [
              for (final day in _monthDays)
                DropdownMenuItem(
                  value: day,
                  child: HyphenatedText(l.monthlyOnDay(day)),
                ),
            ],
            onChanged: (day) {
              if (day == null) return;
              setState(() => _dayOfMonth = day);
              _emitChanged();
            },
          )
        else ...[
          HyphenatedText(l.daysOfWeek, style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          WeekdaySelector(
            selected: _weekdays,
            onChanged: (s) {
              setState(() => _weekdays = s);
              _emitChanged();
            },
          ),
        ],
        if (_asksDuration && campaign != null) ...[
          const SizedBox(height: AppSpacing.xl),
          SelectField<int>(
            // A new campaign brings its own lengths.
            key: ValueKey('duration-$_slug'),
            label: l.prayerLength,
            value: _duration ?? campaign.defaultDuration,
            items: [
              for (final minutes in campaign.durationOptions)
                DropdownMenuItem(
                  value: minutes,
                  child: HyphenatedText(l.minutesLabel(minutes)),
                ),
            ],
            onChanged: (minutes) {
              setState(() => _duration = minutes);
              _emitChanged();
            },
          ),
        ],
        if (widget.onSaved != null) ...[
          const SizedBox(height: AppSpacing.xxl),
          _buildButtonRow(l, saveLabel),
        ],
      ],
    );
  }

  Widget _buildButtonRow(AppStrings l, String saveLabel) {
    final saveButton = ActionButton(
      label: saveLabel,
      onPressed: _canSave ? _save : null,
      color: ActionButtonColor.secondary,
    );
    if (widget.onDelete != null) {
      // A button bar so delete + save sit side by side when they fit and stack
      // full width (instead of overflowing) when a large font scale widens
      // their labels.
      return ButtonBarWrap(
        leading: ActionButton(
          label: l.delete,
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
