import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/campaign_detail.dart';
import '../../models/campaign_form.dart';
import '../../models/prayer_time.dart';
import '../../services/campaigns_service.dart';
import '../../state/app_state.dart';
import '../../state/identity.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../account/email_sign_in_sheet.dart';
import '../account/sign_in_buttons.dart';
import '../account/signed_in_pill.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../forms/form_sheet_body.dart';
import '../forms/question_fields.dart';
import '../forms/reply_fields.dart';
import '../forms/sends_form.dart';
import '../inputs/checkbox_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import '../reminders/coverage_times_form.dart';
import 'schedule_summary.dart';

/// The sign-up's second step, as the second half of the website's form: who
/// the person is (Apple, Google, or a name and email), the champion's own
/// questions, and what they agree to hear. Someone signed in already sees
/// only the questions and consents. A 24/7 sign-up shows the chosen times
/// first, to check them.
///
/// Skip leaves all of it out, and the person follows the campaign without an
/// account. Either way [onDone] signs them up; it gets what to send as the
/// sign-up's details, or null when skipped.
class SignupDetailsStep extends StatefulWidget {
  const SignupDetailsStep({
    super.key,
    required this.campaign,
    required this.times,
    required this.onDone,
    this.onBack,
    this.maxWidth,
  });

  final Campaign campaign;

  /// The prayer times chosen in the first step.
  final List<PrayerTime> times;
  final Future<void> Function(Map<String, dynamic>? details) onDone;

  /// Back to the prayer times, when the caller has no back of its own.
  final VoidCallback? onBack;

  /// See [ButtonBarWrap.maxWidth].
  final double? maxWidth;

  @override
  State<SignupDetailsStep> createState() => _SignupDetailsStepState();
}

class _SignupDetailsStepState extends State<SignupDetailsStep>
    with SendsForm<SignupDetailsStep> {
  final _who = ReplyAddress();
  final FormAnswers _answers = {};
  bool _siteUpdates = false;
  bool _platformNews = false;
  final Set<String> _custom = {};

  /// The campaign's page, which carries the form's questions. Without it (no
  /// connection) there is only the rest to ask.
  late final Future<CampaignDetail> _detail = fetchCampaignDetail(
    widget.campaign.slug,
    lang: app.content.languageFor(widget.campaign.slug),
  );

  @override
  void dispose() {
    _who.dispose();
    super.dispose();
  }

  Future<void> _submit(SignupForm form) async {
    final l = AppStrings.of(context);
    if (!requiredAnswered(form.questions, _answers)) {
      setState(() => error = l.requiredQuestions);
      return;
    }
    if (app.identity.account.value == null) {
      if (!looksLikeEmail(_who.email.text)) {
        setState(() => error = l.feedbackInvalidEmail);
        return;
      }
      final signedIn = await showEmailSignInSheet(
        context,
        intro: l.signInIntro,
        askName: true,
        email: _who.email.text.trim(),
        name: _who.name.text.trim(),
      );
      if (!signedIn || !mounted) return;
    }
    await _finish({
      'answers': _answers,
      'consents': {
        'site_updates': _siteUpdates,
        'platform_news': _platformNews,
        'custom': _custom.toList(),
      },
    });
  }

  Future<void> _finish(Map<String, dynamic>? details) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.onDone(details);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CampaignDetail>(
      future: _detail,
      builder: (context, snapshot) {
        final waiting = snapshot.connectionState != ConnectionState.done;
        return ValueListenableBuilder<SignedInAccount?>(
          valueListenable: app.identity.account,
          builder: (context, account, _) => _form(
            context,
            snapshot.data?.form ?? const SignupForm(),
            account,
            waiting: waiting,
          ),
        );
      },
    );
  }

  Widget _form(
    BuildContext context,
    SignupForm form,
    SignedInAccount? account, {
    required bool waiting,
  }) {
    final l = AppStrings.of(context);
    final picker = usesCoveragePicker(widget.campaign);
    void changed() => setState(() => error = null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        if (widget.onBack case final back?)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: busy ? null : back,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(l.back),
            ),
          ),
        // The last of the steps the 24/7 picker counts.
        if (picker) const SignupSteps(step: 3, of: 3),
        Center(child: H2(l.signupContactInfo, textAlign: TextAlign.center)),
        if (picker) ScheduleSummary(times: widget.times),
        if (account == null) ...[
          HyphenatedText(
            l.signupStepBody,
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SignInButtons(signUp: true),
          ReplyFields(address: _who, onChanged: changed),
          HyphenatedText(
            l.signInNamedNote,
            style: AppTypography.caption.copyWith(
              color: context.palette.textMuted,
            ),
          ),
        ] else
          SignedInPill(email: account.email),
        if (waiting) const Center(child: CircularProgressIndicator()),
        if (form.questions.isNotEmpty)
          QuestionFields(
            questions: form.questions,
            answers: _answers,
            onChanged: changed,
          ),
        HyphenatedText(l.signupConsentTitle, style: AppTypography.titleMedium),
        CheckboxField(
          label: l.consentSiteUpdates(widget.campaign.siteName),
          value: _siteUpdates,
          onChanged: (v) => setState(() => _siteUpdates = v),
        ),
        CheckboxField(
          label: l.consentPlatformNews,
          value: _platformNews,
          onChanged: (v) => setState(() => _platformNews = v),
        ),
        for (final c in form.consents)
          CheckboxField(
            label: c.label,
            value: _custom.contains(c.key),
            onChanged: (v) =>
                setState(() => v ? _custom.add(c.key) : _custom.remove(c.key)),
          ),
        if (error case final message?) FormErrorText(message),
        ButtonBarWrap(
          maxWidth: widget.maxWidth,
          leading: ActionButton(
            label: l.skip,
            color: ActionButtonColor.white,
            isOutlined: true,
            onPressed: busy ? null : () => _finish(null),
          ),
          trailing: ActionButton(
            label: l.signUp,
            color: ActionButtonColor.secondary,
            onPressed: busy || waiting ? null : () => _submit(form),
          ),
        ),
      ],
    );
  }
}
