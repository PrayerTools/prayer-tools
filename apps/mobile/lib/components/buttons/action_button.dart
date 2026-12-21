import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../misc/hyphenated_text.dart';

enum _ActionButtonKind { label, iconLabel, icon, fullWidth }

enum ActionButtonColor { primary, secondary, secondaryLight, white }

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = ActionButtonColor.primary,
    this.isOutlined = false,
  }) : _kind = _ActionButtonKind.label,
       semanticLabel = null;

  const ActionButton.iconLabel({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = ActionButtonColor.primary,
    this.isOutlined = false,
  }) : _kind = _ActionButtonKind.iconLabel,
       semanticLabel = null;

  const ActionButton.icon({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.label = '',
    this.color = ActionButtonColor.primary,
    this.isOutlined = false,
  }) : _kind = _ActionButtonKind.icon;

  const ActionButton.fullWidth({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = ActionButtonColor.primary,
    this.isOutlined = false,
  }) : _kind = _ActionButtonKind.fullWidth,
       semanticLabel = null;

  final String label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final ActionButtonColor? color;
  final bool isOutlined;

  /// Accessible label for the icon-only [ActionButton.icon] variant, which has
  /// no visible text for a screen reader to announce.
  final String? semanticLabel;
  final _ActionButtonKind _kind;

  static const borderWidth = 1.5;

  ButtonStyle getStyle(BuildContext context, ActionButtonColor color) {
    switch (color) {
      case ActionButtonColor.primary:
        return FilledButton.styleFrom(
          backgroundColor: context.palette.primary,
          foregroundColor: context.palette.onPrimary,
          side: isOutlined
              ? BorderSide(color: context.palette.white, width: borderWidth)
              : null,
        );
      case ActionButtonColor.secondary:
        return FilledButton.styleFrom(
          backgroundColor: context.palette.secondary,
          foregroundColor: context.palette.onSecondary,
          side: isOutlined
              ? BorderSide(color: context.palette.white, width: borderWidth)
              : null,
        );
      case ActionButtonColor.secondaryLight:
        // The brand at 75% over the page, made solid, so the text colour
        // can be picked for what is actually behind it; a mid-tone fill
        // that neither white nor dark text reads on is nudged until one does.
        final blend = Color.alphaBlend(
          context.palette.secondary.withValues(alpha: 0.75),
          context.palette.background,
        );
        final text = onColorFor(blend);
        return FilledButton.styleFrom(
          backgroundColor: readableOn(blend, text),
          foregroundColor: text,
          side: isOutlined
              ? BorderSide(color: context.palette.white, width: borderWidth)
              : null,
        );
      case ActionButtonColor.white:
        return FilledButton.styleFrom(
          backgroundColor: context.palette.white,
          // In dark mode the brand is lightened to read on the dark page, so
          // on white it is darkened again until it reads.
          foregroundColor: readableOn(
            context.palette.primary,
            context.palette.white,
          ),
          // In the brand colour, so the button keeps its edge on the white
          // cards and sheets it usually sits on.
          side: isOutlined
              ? BorderSide(color: context.palette.primary, width: borderWidth)
              : null,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sentence case, as the site's buttons are.
    final upper = label;
    switch (_kind) {
      case _ActionButtonKind.label:
        return FilledButton(
          onPressed: onPressed,
          style: getStyle(context, color!),
          child: HyphenatedText(upper, textAlign: TextAlign.center),
        );
      case _ActionButtonKind.iconLabel:
        return FilledButton.icon(
          onPressed: onPressed,
          style: getStyle(context, color!),
          icon: icon!,
          label: HyphenatedText(upper, textAlign: TextAlign.center),
        );
      case _ActionButtonKind.icon:
        return Semantics(
          button: true,
          label: semanticLabel,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(8),
              minimumSize: const Size(48, 48),
            ),
            child: ExcludeSemantics(child: icon!),
          ),
        );
      case _ActionButtonKind.fullWidth:
        return SizedBox(
          width: double.infinity,
          child: icon == null
              ? FilledButton(
                  onPressed: onPressed,
                  style: getStyle(context, color!),
                  child: HyphenatedText(upper, textAlign: TextAlign.center),
                )
              : FilledButton.icon(
                  onPressed: onPressed,
                  style: getStyle(context, color!),
                  icon: icon!,
                  label: HyphenatedText(upper),
                ),
        );
    }
  }
}
