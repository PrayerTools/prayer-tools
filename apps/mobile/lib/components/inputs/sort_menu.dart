import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// The current sort, as a small primary-coloured label that opens a menu of
/// the others: the Campaigns tab's list and the Prayer times screen.
class SortMenu<T> extends StatelessWidget {
  const SortMenu({
    super.key,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onSelected,
  });

  final T value;
  final List<T> values;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return PopupMenuButton<T>(
      tooltip: AppStrings.of(context).sortBy,
      initialValue: value,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final v in values)
          PopupMenuItem(value: v, child: Text(labelOf(v))),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Icon(Icons.sort, size: 18, color: primary),
            Text(
              labelOf(value),
              style: AppTypography.bodySmall.copyWith(
                color: primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
