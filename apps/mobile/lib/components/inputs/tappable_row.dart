import 'package:material_ui/material_ui.dart';

/// A form row that toggles when tapped anywhere along it, read by screen
/// readers as one control. [CheckboxField] and [ToggleField] are built on it.
class TappableRow extends StatelessWidget {
  const TappableRow({
    super.key,
    required this.onTap,
    required this.children,
    this.verticalPadding = 4,
  });

  /// Null disables the row.
  final VoidCallback? onTap;
  final List<Widget> children;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: Row(children: children),
        ),
      ),
    );
  }
}
