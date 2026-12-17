import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';

/// The weekday initials over a month, starting on the locale's first day of
/// the week.
class WeekdayRow extends StatelessWidget {
  const WeekdayRow({super.key});

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final first = material.firstDayOfWeekIndex; // 0 = Sunday
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Text(
                material.narrowWeekdays[(first + i) % 7],
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: context.palette.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One month's days in weeks, as squares built by [day].
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.day,
    this.shrinkWrap = false,
  });

  final DateTime month;
  final Widget Function(BuildContext context, DateTime day) day;

  /// Whether it is only as tall as its weeks, inside a page that scrolls.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final leading = (DateTime(month.year, month.month).weekday % 7 - first) % 7;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: shrinkWrap,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        for (var i = 0; i < leading; i++) const SizedBox.shrink(),
        for (var d = 1; d <= days; d++)
          day(context, DateTime(month.year, month.month, d)),
      ],
    );
  }
}
