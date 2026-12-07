import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:mobile_prayer_tools/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// An info button over a photo that shows who took it.
class CreditPopoverButton extends StatefulWidget {
  const CreditPopoverButton({super.key, required this.credit});

  /// The photo credit, as the champion wrote it.
  final String credit;

  @override
  State<CreditPopoverButton> createState() => _CreditPopoverButtonState();
}

class _CreditPopoverButtonState extends State<CreditPopoverButton> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[TextSpan(text: widget.credit)];

    return MenuAnchor(
      controller: _controller,
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(context.palette.surface),
        padding: WidgetStateProperty.all(EdgeInsets.zero),
      ),
      menuChildren: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text.rich(
              TextSpan(
                style: AppTypography.caption.copyWith(
                  color: context.palette.text.withValues(alpha: 0.75),
                ),
                children: spans,
              ),
            ),
          ),
        ),
      ],
      builder: (context, controller, _) {
        return Semantics(
          button: true,
          label: AppStrings.of(context).pictureCreditLabel,
          child: Material(
            color: context.palette.black.withValues(alpha: 0.45),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: Icon(
                  Icons.info_outline,
                  size: AppTypography.lg,
                  color: context.palette.white,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
