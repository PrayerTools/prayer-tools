import 'package:material_ui/material_ui.dart';

import '../../models/campaign_detail.dart';
import '../../services/campaign_days.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../misc/month_grid.dart';

/// A campaign's days on a calendar, as the website's `GoalCalendar`: each
/// with a ring for how much of its goal is covered, or filled when the goal
/// isn't counted by day. Days gone by are fainter; today stands out.
class GoalCalendarView extends StatelessWidget {
  const GoalCalendarView({
    super.key,
    required this.calendar,
    required this.today,
  });

  final GoalCalendar calendar;

  /// Today in the campaign's own time zone.
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    return Column(
      spacing: AppSpacing.xl,
      children: [
        for (final month in calendar.months)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(
              spacing: AppSpacing.sm,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    material.formatMonthYear(month),
                    style: AppTypography.titleMedium,
                  ),
                ),
                const WeekdayRow(),
                MonthGrid(month: month, shrinkWrap: true, day: _day),
              ],
            ),
          ),
      ],
    );
  }

  Widget _day(BuildContext context, DateTime day) {
    final material = MaterialLocalizations.of(context);
    final p = context.palette;
    final date = isoDate(day);
    final inRun = calendar.days.containsKey(date);
    final percent = calendar.days[date];
    final isToday = date == isoDate(today);
    final past = date.compareTo(isoDate(today)) < 0;
    final number = Text(
      material.formatDecimal(day.day),
      style: AppTypography.bodySmall.copyWith(
        fontWeight: isToday ? FontWeight.w700 : null,
        color: !inRun
            ? p.textMuted.withValues(alpha: 0.6)
            : isToday && percent == null
            ? p.onPrimary
            : p.text,
      ),
    );
    if (!inRun) return ExcludeSemantics(child: Center(child: number));
    return Semantics(
      label: [
        material.formatMediumDate(day),
        if (isToday) AppStrings.of(context).todayLabel,
        if (percent != null) '$percent%',
      ].join(', '),
      excludeSemantics: true,
      child: Opacity(
        opacity: past ? 0.55 : 1,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: switch ((isToday, percent)) {
                (true, null) => p.primary,
                (true, _) => p.primary.withValues(alpha: 0.15),
                (false, null) => p.primary.withValues(alpha: 0.1),
                (false, _) => null,
              },
            ),
            child: Stack(
              alignment: Alignment.center,
              fit: StackFit.expand,
              children: [
                if (percent != null)
                  CircularProgressIndicator(
                    value: (percent / 100).clamp(0, 1).toDouble(),
                    strokeWidth: 3,
                    backgroundColor: p.border,
                    color: p.secondary,
                  ),
                Center(child: number),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
