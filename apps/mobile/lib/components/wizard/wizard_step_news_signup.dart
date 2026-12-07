import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../services/wizard_controller.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import 'wizard_step_layout.dart';
import '../widgets/news_signup.dart';

class WizardStepNewsSignup extends StatefulWidget {
  const WizardStepNewsSignup({super.key, required this.controller});

  final WizardController controller;

  @override
  State<WizardStepNewsSignup> createState() => _WizardStepNewsSignupState();
}

class _WizardStepNewsSignupState extends State<WizardStepNewsSignup> {
  final GlobalKey<NewsSignupState> _signupKey = GlobalKey<NewsSignupState>();
  bool _submitting = false;
  bool _signedUp = false;

  /// First stage: run the signup (campaign + email). On success NewsSignup
  /// shows its in-place "check your email" confirmation and the button becomes
  /// Finish; on failure the error is shown inline and the button stays "Sign up".
  Future<void> _signup() async {
    if (_submitting) return;
    final state = _signupKey.currentState;
    if (state == null) return;
    setState(() => _submitting = true);
    final ok = await state.runSubmit(
      (data) => widget.controller.signUp(newsSignup: data),
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      if (ok) _signedUp = true;
    });
  }

  /// Second stage: onboarding is done, route home.
  Future<void> _finish() async {
    if (_submitting) return;
    await widget.controller.complete(context);
  }

  Future<void> _skip() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    await widget.controller.skip(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    // The keyboard overlays this step (resizeToAvoidBottomInset is off on the
    // wizard Scaffold) rather than shrinking it; FillViewportScrollView adds
    // scroll padding equal to the keyboard height so the buttons can be
    // scrolled up above the keyboard without dismissing it, while staying
    // pinned to the bottom when there is room.
    return WizardStepLayout(
      content: [
        // Once signed up, NewsSignup shows its own thank-you/verify
        // message, so the step's heading and blurb are hidden.
        if (!_signedUp) ...[
          H1(l.wizardNewsSignupTitle, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          HyphenatedText(
            l.wizardNewsSignupBody,
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        NewsSignup(key: _signupKey),
      ],
      actions: (maxWidth) => _signedUp
          ? ActionButton.fullWidth(
              label: l.finish,
              color: ActionButtonColor.secondary,
              onPressed: _submitting ? null : _finish,
            )
          : ButtonBarWrap(
              maxWidth: maxWidth,
              leading: ActionButton(
                label: l.skip,
                color: ActionButtonColor.white,
                isOutlined: true,
                onPressed: _submitting ? null : _skip,
              ),
              trailing: ActionButton(
                label: l.signUp,
                color: ActionButtonColor.secondary,
                onPressed: _submitting ? null : _signup,
              ),
            ),
    );
  }
}
