import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../build_env.dart';
import '../../services/device_details.dart';
import '../../services/feedback_client.dart';
import '../../state/app_state.dart';
import '../../state/identity.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../inputs/segmented_field.dart';
import '../inputs/text_field.dart';
import '../inputs/toggle_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/screen_capture.dart';
import '../misc/titles.dart';
import '../misc/notice.dart';

/// Opens the feedback sheet, which sends a problem or an idea to the app's
/// project on the go-apps Feedback board. [screen] is the route the person
/// was on, sent along so the team can see where it happened, with a picture
/// of it taken before the sheet covers it (the person can leave it out).
/// Thanks them with a snackbar once it has gone.
Future<void> showFeedbackSheet(
  BuildContext context, {
  String? screen,
  FeedbackSender? sender,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final thanks = AppStrings.of(context).feedbackSent;
  final screenshot = await captureScreen();
  if (!context.mounted) return;
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _FeedbackSheet(
      screen: screen,
      screenshot: screenshot,
      sender: sender ?? FeedbackClient(),
    ),
  );
  if (sent == true) {
    showNotice(messenger, thanks, kind: NoticeKind.success);
  }
}

class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet({required this.sender, this.screen, this.screenshot});

  final FeedbackSender sender;
  final String? screen;

  /// The screen as it was when the sheet was asked for; null when it
  /// couldn't be taken.
  final Uint8List? screenshot;

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  /// The name and email typed last time, so the next send starts with them.
  static const _nameKey = 'feedback_name';
  static const _emailKey = 'feedback_email';

  final _prefs = SharedPreferencesAsync();
  final _message = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();

  FeedbackKind _kind = FeedbackKind.problem;
  bool _includeScreenshot = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadContact();
    for (final c in [_message, _name]) {
      c.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _message.dispose();
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _loadContact() async {
    final name = await _prefs.getString(_nameKey);
    final email = await _prefs.getString(_emailKey);
    if (!mounted) return;
    if (_name.text.isEmpty && name != null) _name.text = name;
    if (_email.text.isEmpty && email != null) _email.text = email;
  }

  void _onTextChanged() => setState(() {});

  bool get _canSend =>
      !_sending &&
      _message.text.trim().isNotEmpty &&
      _name.text.trim().isNotEmpty;

  Future<Map<String, Object?>> _clientContext() async => {
    ...await deviceInfo(app.language.code.value),
    ...await deviceDetails(),
    'build': isProductionBuild
        ? 'production'
        : kDebugMode
        ? 'debug'
        : 'testing',
    'server': app.config.baseHost,
    if (app.identity.state.value case Registered(:final deviceId))
      'device_id': deviceId,
  };

  Future<void> _send() async {
    final l = AppStrings.of(context);
    final name = _name.text.trim();
    final email = _email.text.trim();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.sender.send(
        FeedbackSubmission(
          kind: _kind,
          message: _message.text.trim(),
          name: name,
          email: email,
          screen: widget.screen,
          context: await _clientContext(),
          screenshot: _includeScreenshot ? widget.screenshot : null,
        ),
      );
      await _prefs.setString(_nameKey, name);
      await _prefs.setString(_emailKey, email);
      if (mounted) Navigator.of(context).pop(true);
    } on FeedbackException catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = switch (e.failure) {
          FeedbackFailure.network => l.feedbackOffline,
          FeedbackFailure.tooMany => l.feedbackTooMany,
          FeedbackFailure.rejected
              when email.isNotEmpty &&
                  (e.message?.toLowerCase().contains('email') ?? false) =>
            l.feedbackInvalidEmail,
          FeedbackFailure.rejected ||
          FeedbackFailure.server => l.feedbackFailed,
        };
      });
    }
  }

  /// A thumbnail of the screenshot beside the switch that leaves it out.
  Widget _screenshotRow(AppStrings l, Uint8List shot) => Row(
    children: [
      AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: _includeScreenshot ? 1 : 0.35,
        child: Container(
          width: 56,
          height: 96,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: context.palette.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Image.memory(
            shot,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            semanticLabel: l.feedbackScreenshot,
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.lg),
      Expanded(
        child: ToggleField(
          label: l.feedbackIncludeScreenshot,
          subtitle: l.feedbackScreenshotHint,
          value: _includeScreenshot,
          onChanged: (v) => setState(() => _includeScreenshot = v),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final error = _error;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: H2(l.sendFeedback)),
            const SizedBox(height: AppSpacing.md),
            HyphenatedText(
              l.feedbackIntro,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            SegmentedField<FeedbackKind>(
              options: [
                SegmentedOption(
                  value: FeedbackKind.problem,
                  label: l.feedbackProblem,
                  icon: Icons.bug_report_outlined,
                ),
                SegmentedOption(
                  value: FeedbackKind.idea,
                  label: l.feedbackIdea,
                  icon: Icons.lightbulb_outline,
                ),
              ],
              value: _kind,
              onChanged: (k) => setState(() => _kind = k),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: _kind == FeedbackKind.problem
                  ? l.feedbackProblemLabel
                  : l.feedbackIdeaLabel,
              controller: _message,
              keyboardType: TextInputType.multiline,
              minLines: 4,
              maxLines: 8,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: l.feedbackYourName,
              controller: _name,
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: l.feedbackYourEmail,
              hint: l.feedbackEmailHint,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),
            if (widget.screenshot case final shot?) ...[
              const SizedBox(height: AppSpacing.lg),
              _screenshotRow(l, shot),
            ],
            const SizedBox(height: AppSpacing.md),
            HyphenatedText(
              l.feedbackDetailsIncluded,
              style: AppTypography.caption.copyWith(
                color: context.palette.textMuted,
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.lg),
              HyphenatedText(
                error,
                style: AppTypography.bodySmall.copyWith(
                  color: context.palette.danger,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ActionButton(
                  label: l.feedbackSend,
                  onPressed: _canSend ? _send : null,
                  color: ActionButtonColor.secondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
