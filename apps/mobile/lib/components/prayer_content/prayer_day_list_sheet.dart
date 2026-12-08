import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../layouts/page_scaffold.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../misc/check_icon.dart';
import '../nav/root_pop_scope.dart';
import '../nav/sheet_header.dart';
import '../nav/sheet_page.dart';

/// What the day list is opened with: the `/days` route's `extra`.
@immutable
class PrayerDayListArgs {
  const PrayerDayListArgs({
    required this.selected,
    required this.latest,
    required this.prayed,
    this.total,
  });

  /// The day the Pray screen is showing.
  final int selected;

  /// The furthest day the person may open now.
  final int latest;

  /// How many days they have prayed: days 1 to [prayed] are done.
  final int prayed;

  /// How many days the campaign has; null for one that never ends, when
  /// only the days reached are listed.
  final int? total;
}

/// The days of a personal-start campaign, to pick which one the Pray screen
/// shows: the days prayed ticked, the day the person is on marked, and the
/// days still to come greyed out — they open one a day. In a sheet, like the
/// calendar; pops with the picked day, or with nothing when dismissed.
class PrayerDayListScreen extends StatelessWidget {
  const PrayerDayListScreen({super.key, required this.args});

  final PrayerDayListArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    final sheet = SheetScope.maybeOf(context);
    final count = args.total ?? args.latest;
    return Scaffold(
      backgroundColor: context.palette.surface,
      appBar: SheetHeader(
        title: l10n.chooseDay,
        onClose: () => safeBack(context),
      ),
      body: ListView.builder(
        // Dragged down from its top, it pulls the sheet down to dismiss it.
        physics: SheetScrollPhysics(sheet: sheet),
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom + AppSpacing.lg,
        ),
        itemCount: count,
        itemBuilder: (context, i) => _DayRow(day: i + 1, args: args),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.args});

  final int day;
  final PrayerDayListArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    final open = day <= args.latest;
    final prayed = day <= args.prayed;
    final selected = day == args.selected;
    final current = day == args.latest && !prayed;
    final label = l10n.dayNumber(day);
    return Semantics(
      button: open,
      enabled: open,
      selected: selected,
      label: prayed
          ? l10n.dayPrayed(day)
          : open
          ? label
          : l10n.dayLocked(day),
      excludeSemantics: true,
      child: Material(
        color: selected
            ? context.palette.secondary.withValues(alpha: 0.12)
            : Colors.transparent,
        child: InkWell(
          onTap: open
              ? () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop(day);
                }
              : null,
          child: PageContainer(
            verticalPadding: AppSpacing.md,
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                      color: open
                          ? context.palette.primary
                          : context.palette.border,
                      fontWeight: selected || current
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
                if (prayed)
                  CheckIcon(size: 16, color: context.palette.secondary)
                else if (!open)
                  Icon(
                    Icons.lock_outline,
                    size: 16,
                    color: context.palette.border,
                  )
                else if (current)
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: context.palette.secondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
