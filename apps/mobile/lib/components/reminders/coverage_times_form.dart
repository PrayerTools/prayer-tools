import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/coverage.dart';
import '../../models/prayer_time.dart';
import '../../services/campaign_days.dart';
import '../../services/coverage_slots.dart';
import '../../services/device_timezone.dart';
import '../../services/locale_controller.dart';
import '../../services/reminder_schedule.dart';
import '../../services/reminders_format.dart';
import '../../services/reminders_notifications.dart';
import '../../state/app_state.dart';
import '../../state/prayer_times.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../forms/checked_field.dart';
import '../forms/form_sheet_body.dart';
import '../inputs/field_error_text.dart';
import '../inputs/select_field.dart';
import '../inputs/timezone_field.dart';
import '../inputs/toggle_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';

/// Whether [campaign] is signed up for with the 24/7 picker: it has slots to
/// fill between two dates.
bool usesCoveragePicker(Campaign? campaign) =>
    campaign != null &&
    campaign.goal == 'coverage' &&
    campaign.startDate != null &&
    campaign.endDate != null;

/// The most dates one sign-up picks, as on the website.
const int kMaxPickedSlots = 100;

/// A 24/7 campaign's sign-up, step for step the website's: first how long and
/// how often, then the times, chosen from a grid that shows which still need
/// someone. "Every day" gives one daily prayer time; chosen dates give one
/// prayer time holding each moment picked. Either way this phone reminds the
/// person at those times, unless they turn that off.
///
/// [onSubmit] gets the result of the second step. [steps] is how many the
/// whole sign-up has, for "Step 1 of 3".
class CoverageTimesForm extends StatefulWidget {
  const CoverageTimesForm({
    super.key,
    required this.campaign,
    required this.onSubmit,
    required this.submitLabel,
    this.steps = 2,
    this.onBack,
    this.maxWidth,
  });

  final Campaign campaign;
  final Future<void> Function(List<PrayerTime>) onSubmit;
  final String submitLabel;
  final int steps;

  /// Leaves the form from its first step, when there is somewhere to go.
  final VoidCallback? onBack;

  /// See [ButtonBarWrap.maxWidth].
  final double? maxWidth;

  @override
  State<CoverageTimesForm> createState() => _CoverageTimesFormState();
}

class _CoverageTimesFormState extends State<CoverageTimesForm> {
  final String _id = PrayerTimesArea.newId();
  int _step = 1;
  bool _busy = false;
  final _formKey = GlobalKey<FormState>();

  late int? _duration = _campaign.durationRule == 'hidden'
      ? null
      : _campaign.defaultDuration;

  /// One time every day, rather than chosen dates. A monthly campaign only
  /// has chosen dates.
  late bool _daily = _campaign.cadence != 'monthly';
  String? _dailyTime;
  final Set<String> _picks = {};

  String? _zone;
  bool _remind = true;

  Coverage? _coverage;
  bool _loadFailed = false;
  String? _date;
  DayPart? _part;

  Campaign get _campaign => widget.campaign;

  /// How long each prayer covers, for showing the slots it fills.
  int get _minutes =>
      _duration ??
      _campaign.defaultDuration ??
      _coverage?.slotMinutes ??
      defaultPrayerMinutes;

  @override
  void initState() {
    super.initState();
    deviceTimezone().then((zone) {
      if (mounted) setState(() => _zone ??= zone);
    });
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final coverage = await app.campaignRepository.coverage(_campaign.slug);
      if (mounted) setState(() => _coverage = coverage);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _toTimes() {
    setState(() => _step = 2);
    if (_coverage == null) _load();
  }

  void _back() {
    if (_step == 2) {
      setState(() => _step = 1);
    } else {
      widget.onBack?.call();
    }
  }

  bool get _complete => _daily ? _dailyTime != null : _picks.isNotEmpty;

  /// The choice as prayer times.
  List<PrayerTime> _times() {
    final zone = _zone!;
    if (_daily) {
      return [
        PrayerTime(
          id: _id,
          campaignKey: _campaign.slug,
          time: _dailyTime!,
          timezone: zone,
          durationMin: _duration,
          remind: _remind,
        ),
      ];
    }
    final picks = _picks.toList()..sort();
    final first = timeIn(zone, DateTime.parse(picks.first));
    return [
      PrayerTime(
        id: _id,
        campaignKey: _campaign.slug,
        kind: 'dates',
        frequency: null,
        dates: picks,
        time: clockTime(first.hour, first.minute),
        timezone: zone,
        durationMin: _minutes,
        remind: _remind,
      ),
    ];
  }

  Future<void> _submit() async {
    if (checkFields(_formKey) != null) return;
    setState(() => _busy = true);
    try {
      await widget.onSubmit(_times());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final canGoBack = _step == 2 || widget.onBack != null;
    final next = ActionButton(
      label: _step == 1 ? l.continueLabel : widget.submitLabel,
      color: ActionButtonColor.secondary,
      onPressed: _busy
          ? null
          : _step == 1
          ? _toTimes
          : _coverage != null && _zone != null
          ? _submit
          : null,
    );
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xl,
        children: [
          SignupSteps(step: _step, of: widget.steps),
          Center(
            child: H2(
              _step == 1 ? l.commitmentTitle : l.whenWillYouPray,
              textAlign: TextAlign.center,
            ),
          ),
          if (_step == 1) ..._commitment(l) else ..._slots(l),
          if (canGoBack)
            ButtonBarWrap(
              maxWidth: widget.maxWidth,
              leading: ActionButton(
                label: l.back,
                color: ActionButtonColor.white,
                isOutlined: true,
                onPressed: _busy ? null : _back,
              ),
              trailing: next,
            )
          else
            Align(alignment: AlignmentDirectional.centerEnd, child: next),
        ],
      ),
    );
  }

  List<Widget> _commitment(AppStrings l) => [
    if (_campaign.durationRule != 'hidden' &&
        _campaign.durationOptions.isNotEmpty)
      SelectField<int>(
        label: l.howLongWillYouPray,
        value: _duration,
        items: [
          for (final minutes in _campaign.durationOptions)
            DropdownMenuItem(
              value: minutes,
              child: HyphenatedText(l.minutesLabel(minutes)),
            ),
        ],
        onChanged: (v) => setState(() => _duration = v),
      ),
    if (_campaign.cadence != 'monthly')
      RadioGroup<bool>(
        groupValue: _daily,
        onChanged: (v) => setState(() {
          _daily = v ?? true;
          _part = null;
        }),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            HyphenatedText(l.howOften, style: AppTypography.titleMedium),
            for (final (daily, label) in [
              (true, l.dailyOption),
              (false, l.datesOption),
            ])
              _OptionCard(
                selected: _daily == daily,
                child: RadioListTile<bool>(
                  value: daily,
                  title: Text(label, style: AppTypography.bodyMedium),
                ),
              ),
          ],
        ),
      ),
  ];

  List<Widget> _slots(AppStrings l) {
    final coverage = _coverage;
    final zone = _zone == null ? null : timeZoneNamed(_zone!);
    if (_loadFailed) {
      return [
        FormErrorText(l.couldNotLoadTimes),
        Center(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text(l.retry),
            onPressed: _load,
          ),
        ),
      ];
    }
    if (coverage == null || zone == null) {
      return const [Center(child: CircularProgressIndicator())];
    }
    final now = DateTime.now();
    final days = openCoverageDays(coverage, now);
    final day =
        days.where((d) => d.date == _date).firstOrNull ?? days.firstOrNull;
    final slots = _daily
        ? slotsByTimeOfDay(coverage, zone, now)
        : day == null
        ? const <SlotChoice>[]
        : slotsOfDay(coverage, day, zone, now);
    final parts = [
      for (final p in DayPart.values)
        if (slots.any((s) => s.part == p)) p,
    ];
    final wanted = _part ?? DayPart.morning;
    final part = parts.contains(wanted) ? wanted : parts.firstOrNull;
    return [
      HyphenatedText(
        requiredLabel(_daily ? l.pickTime : l.pickSlots),
        style: AppTypography.titleMedium,
      ),
      HyphenatedText(
        l.timesShownIn(timezoneLabel(_zone!)),
        style: AppTypography.caption,
      ),
      if (!_daily && day != null) _datePicker(l, days, day),
      if (slots.isNotEmpty) ...[
        if (parts.length > 1) _partPicker(l, parts, part!),
        _legend(l),
      ],
      CheckedField(
        problem: _complete ? null : l.questionRequired,
        builder: (errorText) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            if (slots.isEmpty)
              HyphenatedText(l.noUpcomingTimes, style: AppTypography.bodyMedium)
            else
              _grid([
                for (final s in slots)
                  if (s.part == part) s,
              ], day),
            if (errorText != null) FieldErrorText(errorText),
          ],
        ),
      ),
      if (!_daily && _picks.isNotEmpty) _pickedList(l),
      TimezoneField(
        value: _zone,
        onChanged: (z) => setState(() {
          // The times on offer are this zone's, so one chosen may not be.
          _zone = z;
          _dailyTime = null;
        }),
      ),
      ValueListenableBuilder<bool>(
        valueListenable: notificationsBlocked,
        builder: (context, blocked, _) => ToggleField(
          label: l.remindMeOnThisPhone,
          subtitle: _remind && blocked ? l.notificationsAreOff : null,
          value: _remind,
          onChanged: (v) => setState(() => _remind = v),
        ),
      ),
    ];
  }

  Widget _datePicker(AppStrings l, List<CoverageDay> days, CoverageDay day) {
    final open = {for (final d in days) d.date};
    final shown = DateTime.parse(day.date);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.calendar_today_outlined, size: 18),
        label: Text(MaterialLocalizations.of(context).formatFullDate(shown)),
        onPressed: () async {
          final picked = await showDatePicker(
            context: context,
            helpText: l.pickDate,
            initialDate: shown,
            firstDate: DateTime.parse(days.first.date),
            lastDate: DateTime.parse(days.last.date),
            selectableDayPredicate: (d) => open.contains(isoDate(d)),
          );
          if (picked != null) setState(() => _date = isoDate(picked));
        },
      ),
    );
  }

  Widget _partPicker(AppStrings l, List<DayPart> parts, DayPart selected) {
    String hour(int h) => TimeOfDay(hour: h % 24, minute: 0).format(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final p in parts)
              SizedBox(
                width: width,
                child: _OptionCard(
                  selected: p == selected,
                  filled: true,
                  onTap: () => setState(() => _part = p),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        Text(
                          switch (p) {
                            DayPart.overnight => l.overnight,
                            DayPart.morning => l.morning,
                            DayPart.afternoon => l.afternoon,
                            DayPart.evening => l.evening,
                          },
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${hour(p.index * 6)} – ${hour(p.index * 6 + 6)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _legend(AppStrings l) {
    final p = context.palette;
    Widget entry(Widget mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        mark,
        Text(label, style: AppTypography.caption),
      ],
    );
    Widget swatch(Color color) => DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(3),
      ),
      child: const SizedBox.square(dimension: 12),
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.xs,
        children: [
          entry(swatch(p.surface), l.slotOpen),
          entry(swatch(p.border), l.slotCovered),
          entry(swatch(p.primary), l.slotSelected),
          entry(const Icon(Icons.person_outline, size: 14), l.slotCountKey),
        ],
      ),
    );
  }

  Widget _grid(List<SlotChoice> slots, CoverageDay? day) => LayoutBuilder(
    builder: (context, box) {
      const gap = 6.0;
      // Three across, as on the website's phone layout, fewer when large text
      // needs the room.
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = box.maxWidth > 480
          ? 4
          : scale > 1.5
          ? 2
          : 3;
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final s in slots) SizedBox(width: width, child: _slot(s, day)),
        ],
      );
    },
  );

  Widget _slot(SlotChoice s, CoverageDay? day) {
    final l = AppStrings.of(context);
    final p = context.palette;
    final picked = _daily ? _dailyTime == s.key : _picks.contains(s.key);
    final filled = _daily
        ? inDailyPrayer(s.key, _dailyTime, _minutes)
        : inPickedPrayer(s.key, _picks, _minutes);
    final full = !_daily && !picked && _picks.length >= kMaxPickedSlots;
    final people = s.minPeople == s.maxPeople
        ? '${s.minPeople}'
        : '${s.minPeople}–${s.maxPeople}';
    var time = TimeOfDay(hour: s.hour, minute: s.minute).format(context);
    // A slot of the campaign's day can fall on another date here.
    if (s.date case final date? when day != null && date != day.date) {
      final weekday = intl.DateFormat.E(dateLocaleOf(l.localeName))
          .format(DateTime.parse(date));
      time = '$weekday $time';
    }
    final background = filled
        ? p.primary
        : s.covered
        ? p.border
        : p.surface;
    final foreground = filled ? p.onPrimary : p.text;
    final state = filled
        ? l.slotSelected
        : s.covered
        ? l.slotCovered
        : l.slotOpen;
    return Semantics(
      button: true,
      selected: picked,
      enabled: !full,
      label: '$time, $state, ${l.peopleInSlot(people)}',
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: filled ? p.primary : p.border),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: full ? null : () => _toggle(s.key),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    time,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_outline, size: 12, color: foreground),
                      Text(
                        people,
                        style: AppTypography.caption.copyWith(
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _toggle(String key) => setState(() {
    if (_daily) {
      _dailyTime = _dailyTime == key ? null : key;
    } else if (!_picks.remove(key)) {
      _picks.add(key);
    }
  });

  Widget _pickedList(AppStrings l) {
    final picks = _picks.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HyphenatedText(l.pickedTimes, style: AppTypography.titleMedium),
        for (final pick in picks)
          Row(
            children: [
              Expanded(
                child: Text(
                  formatMoment(context, DateTime.parse(pick), _zone!),
                  style: AppTypography.bodyMedium,
                ),
              ),
              IconButton(
                tooltip: l.removeThisTime,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _picks.remove(pick)),
              ),
            ],
          ),
      ],
    );
  }
}

/// "Step 1 of 3" over a bar for each step.
class SignupSteps extends StatelessWidget {
  const SignupSteps({super.key, required this.step, required this.of});

  final int step;
  final int of;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text(
          AppStrings.of(context).stepOf('$step', '$of'),
          style: AppTypography.caption,
        ),
        ExcludeSemantics(
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              for (var i = 1; i <= of; i++)
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: i <= step ? p.secondary : p.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: const SizedBox(height: 4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A bordered choice, marked when [selected]: tinted, or [filled] with the
/// campaign's colour.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.selected,
    required this.child,
    this.filled = false,
    this.onTap,
  });

  final bool selected;
  final bool filled;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final card = Material(
      color: !selected
          ? p.surface
          : filled
          ? p.primary
          : p.primary.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: selected ? p.primary : p.border),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      textStyle: AppTypography.bodyMedium.copyWith(
        color: selected && filled ? p.onPrimary : p.text,
      ),
      child: onTap == null ? child : InkWell(onTap: onTap, child: child),
    );
    if (onTap == null) return card;
    return Semantics(button: true, selected: selected, child: card);
  }
}
