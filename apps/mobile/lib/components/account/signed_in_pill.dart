import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// "Signed in as …" on a soft green band with a check, as on the website's
/// sign-up.
class SignedInPill extends StatelessWidget {
  const SignedInPill({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final background = Color.alphaBlend(
      p.success.withValues(alpha: 0.12),
      p.surface,
    );
    final foreground = readableOn(p.success, background);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Icon(Icons.verified_outlined, size: 20, color: foreground),
          Expanded(
            child: Text(
              AppStrings.of(context).signedInAs(email),
              style: AppTypography.bodySmall.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
