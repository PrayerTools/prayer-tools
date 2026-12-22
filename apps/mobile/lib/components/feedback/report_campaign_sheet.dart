import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../forms/checked_field.dart';
import '../forms/form_sheet_body.dart';
import '../forms/sends_form.dart';
import '../inputs/field_error_text.dart';
import '../inputs/text_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/notice.dart';
import '../nav/form_sheet.dart';

/// Why someone reports a campaign. [code] is what operators read, in
/// English like the rest of the admin, whatever the app's language.
enum ReportReason {
  notPrayer('Not a real prayer campaign'),
  harmful('Offensive or harmful content'),
  spam('Spam or scam'),
  other('Something else');

  const ReportReason(this.code);

  final String code;

  /// "Something else" says nothing on its own, so it needs a note.
  bool get needsNote => this == ReportReason.other;

  String label(AppStrings l) => switch (this) {
    ReportReason.notPrayer => l.reportNotPrayer,
    ReportReason.harmful => l.reportHarmful,
    ReportReason.spam => l.reportSpam,
    ReportReason.other => l.reportOther,
  };
}

/// The quiet "Report this campaign" link at the foot of a campaign's details
/// and of its prayer, which opens [showReportCampaignSheet].
class ReportCampaignButton extends StatelessWidget {
  const ReportCampaignButton({super.key, required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        icon: const Icon(Icons.flag_outlined, size: 18),
        label: Text(AppStrings.of(context).reportCampaign),
        style: TextButton.styleFrom(foregroundColor: context.palette.textMuted),
        onPressed: () => showReportCampaignSheet(context, campaign: campaign),
      ),
    );
  }
}

/// Opens the sheet that reports [campaign]'s site to Prayer.Tools, and
/// thanks the person once the report has gone.
Future<void> showReportCampaignSheet(
  BuildContext context, {
  required Campaign campaign,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final thanks = AppStrings.of(context).reportSent;
  final sent = await showFormSheet<bool>(
    context,
    builder: (_) => _ReportSheet(campaign: campaign),
  );
  if (sent == true) showNotice(messenger, thanks, kind: NoticeKind.success);
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.campaign});

  final Campaign campaign;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet>
    with SendsForm<_ReportSheet> {
  final _note = TextEditingController();
  final _email = TextEditingController();
  ReportReason? _reason;

  @override
  void dispose() {
    _note.dispose();
    _email.dispose();
    super.dispose();
  }

  /// The signed-in account's address, which goes with the report by itself.
  String? get _accountEmail => app.identity.account.value?.email;

  Future<void> _send() async {
    if (!checkForm()) return;
    final l = AppStrings.of(context);
    final note = _note.text.trim();
    final sent = await sendForm(
      () => app.reportCampaign(
        widget.campaign.siteSlug,
        reason: _reason!.code,
        details: note.isEmpty ? null : note,
        email: _accountEmail == null ? _email.text.trim() : null,
      ),
      what: 'report',
      messageOf: (e) => e.isNetwork ? l.reportOffline : null,
    );
    if (sent && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final accountEmail = _accountEmail;
    return FormSheetBody(
      formKey: formKey,
      title: l.reportCampaign,
      children: [
        HyphenatedText(
          l.reportIntro(widget.campaign.name),
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        CheckedField(
          problem: _reason == null ? l.questionRequired : null,
          builder: (errorText) => RadioGroup<ReportReason>(
            groupValue: _reason,
            onChanged: (r) {
              _reason = r;
              changed();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HyphenatedText(
                  requiredLabel(l.reportReason),
                  style: AppTypography.titleMedium,
                ),
                if (errorText != null) FieldErrorText(errorText),
                for (final r in ReportReason.values)
                  RadioListTile<ReportReason>(
                    value: r,
                    fillColor: errorText == null
                        ? null
                        : WidgetStatePropertyAll(context.palette.danger),
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.label(l), style: AppTypography.bodyMedium),
                  ),
              ],
            ),
          ),
        ),
        CheckedField(
          problem: _reason?.needsNote == true
              ? blankProblem(l, _note.text)
              : null,
          builder: (errorText) => AppTextField(
            errorText: errorText,
            label: _reason?.needsNote == true
                ? requiredLabel(l.reportNoteRequired)
                : l.reportNote,
            controller: _note,
            keyboardType: TextInputType.multiline,
            minLines: 3,
            maxLines: 6,
            onChanged: (_) => changed(),
          ),
        ),
        if (accountEmail == null)
          CheckedField(
            problem: emailProblem(l, _email.text),
            builder: (errorText) => AppTextField(
              errorText: errorText,
              label: requiredLabel(l.emailAddress),
              hint: l.feedbackEmailHint,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => changed(),
            ),
          )
        else
          HyphenatedText(
            l.reportSignedInEmail(accountEmail),
            style: AppTypography.bodyMedium,
          ),
        HyphenatedText(
          l.reportConfidential,
          style: AppTypography.caption.copyWith(
            color: context.palette.textMuted,
          ),
        ),
        if (error case final message?) FormErrorText(message),
        // Cancel as well as a swipe: once the form is taller than the
        // screen (the keyboard up, or its errors showing), a swipe down
        // scrolls it instead of closing the sheet.
        Row(
          children: [
            TextButton(
              onPressed: () => closeFormSheet(context, false),
              child: Text(l.cancel),
            ),
            const Spacer(),
            ActionButton(
              label: l.reportSend,
              onPressed: busy ? null : _send,
              color: ActionButtonColor.secondary,
            ),
          ],
        ),
      ],
    );
  }
}
