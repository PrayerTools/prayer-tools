import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/models/campaign_detail.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:mobile_prayer_tools/theme/app_typography.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class CreditPopoverButton extends StatefulWidget {
  const CreditPopoverButton({super.key, required this.credit});

  final List<PictureCreditSegment> credit;

  @override
  State<CreditPopoverButton> createState() => _CreditPopoverButtonState();
}

class _CreditPopoverButtonState extends State<CreditPopoverButton> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[
      for (final part in widget.credit)
        if (part.link != null && part.link!.isNotEmpty)
          TextSpan(
            text: part.text,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                launchUrl(Uri.parse(part.link!));
              },
            style: TextStyle(
              color: context.palette.secondary,
              decoration: TextDecoration.underline,
              decorationColor: context.palette.secondary,
            ),
          )
        else
          TextSpan(text: part.text),
    ];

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
