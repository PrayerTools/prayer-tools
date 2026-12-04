import 'package:mobile_prayer_tools/layouts/fill_viewport_scroll_view.dart';
import 'package:mobile_prayer_tools/layouts/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../strings/app_strings.dart';
import '../../services/wizard_controller.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../../theme/app_palette.dart';
import '../misc/brand_logo.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';

class WizardStepWelcome extends StatelessWidget {
  const WizardStepWelcome({super.key, required this.controller});

  final WizardController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SvgPicture.asset(
            'assets/images/worldmap.svg',
            fit: BoxFit.contain,
            excludeFromSemantics: true,
            colorFilter: ColorFilter.mode(
              context.palette.textDimmed.withValues(alpha: 0.35),
              BlendMode.srcIn,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            foregroundDecoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.palette.background,
                  context.palette.background.withValues(alpha: 0.5),
                ],
                stops: const [0.0, 1],
              ),
            ),
            child: Image.asset(
              'assets/images/pray-03-bottom-unsplash.jpg',
              fit: BoxFit.fitWidth,
              excludeFromSemantics: true,
            ),
          ),
        ),
        // The logo is part of the content column (not a Positioned layer) so
        // it reserves space and the centered text can never rise underneath
        // it on short viewports; the scroll view takes over when even the
        // collapsed column doesn't fit.
        Positioned.fill(
          child: PageContainer(
            verticalPadding: 0,
            child: FillViewportScrollView(
              padKeyboardInset: false,
              builder: (context, maxWidth) => Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 50.0,
                children: [
                  const BrandLogo(height: 72),
                  // Cross-faded when the language is changed below, rather
                  // than the text jumping to the new language mid-read.
                  _FadeOnLocaleChange(
                    child: Column(
                      spacing: 50.0,
                      children: [
                        H1(l.wizardWelcomeTitle, textAlign: TextAlign.center),
                        HyphenatedText(
                          l.wizardWelcomeBody,
                          style: AppTypography.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  // Resolves a deferred "Pray on the app" referral (if any)
                  // and jumps to the confirm step with that group pre-filled;
                  // otherwise advances to the campaigns list. Shows a
                  // spinner while the referred group is being looked up.
                  if (controller.resolvingReferral)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: CircularProgressIndicator(),
                    )
                  else
                    ActionButton(
                      label: l.wizardGetStarted,
                      onPressed: controller.startFromWelcome,
                      color: ActionButtonColor.primary,
                    ),
                  SizedBox(height: AppSpacing.xxxs),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Cross-fades [child] when the app's language changes, and eases the change
/// in height between the old text and the new.
class _FadeOnLocaleChange extends StatelessWidget {
  const _FadeOnLocaleChange({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        child: KeyedSubtree(key: ValueKey(locale), child: child),
      ),
    );
  }
}
