import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/campaign_form.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../inputs/text_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/notice.dart';
import '../nav/form_sheet.dart';
import 'form_sheet_body.dart';
import 'question_fields.dart';
import 'reply_fields.dart';
import 'sends_form.dart';

/// Opens the form that writes to the champion of [campaign]'s site, with the
/// questions they added to it, and says so once it has gone. [title] is the
/// section's own heading.
Future<void> showContactSheet(
  BuildContext context, {
  required Campaign campaign,
  required String title,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final done = AppStrings.of(context).contactDone;
  final sent = await showFormSheet<bool>(
    context,
    builder: (_) => _ContactSheet(campaign: campaign, title: title),
  );
  if (sent == true) showNotice(messenger, done, kind: NoticeKind.success);
}

class _ContactSheet extends StatefulWidget {
  const _ContactSheet({required this.campaign, required this.title});

  final Campaign campaign;
  final String title;

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet>
    with SendsForm<_ContactSheet> {
  final _from = ReplyAddress();
  final _message = TextEditingController();
  final FormAnswers _answers = {};

  /// Null while they load; none when they can't be.
  List<FormQuestion>? _questions;

  @override
  void initState() {
    super.initState();
    app.campaignRepository
        .contactQuestions(
          widget.campaign.siteSlug,
          language: app.content.languageFor(widget.campaign.slug),
        )
        .then((q) => _questions = q, onError: (_) => _questions = const [])
        .whenComplete(() {
          if (mounted) setState(() {});
        });
  }

  @override
  void dispose() {
    _from.dispose();
    _message.dispose();
    super.dispose();
  }

  bool get _canSend =>
      !busy &&
      _questions != null &&
      looksLikeEmail(_from.email.text) &&
      _message.text.trim().isNotEmpty &&
      requiredAnswered(_questions!, _answers);

  Future<void> _send() async {
    final sent = await sendForm(
      () => app.contactChampion(widget.campaign.siteSlug, {
        ..._from.toJson(),
        'message': _message.text.trim(),
        'answers': _answers,
      }),
      what: 'contact form',
    );
    if (sent && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    void changed() => setState(() {});
    return FormSheetBody(
      title: widget.title,
      children: [
        HyphenatedText(
          l.contactIntro(widget.campaign.siteName),
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        ReplyFields(address: _from, onChanged: changed),
        AppTextField(
          label: l.contactMessage,
          controller: _message,
          keyboardType: TextInputType.multiline,
          minLines: 4,
          maxLines: 8,
          onChanged: (_) => changed(),
        ),
        if (_questions case final questions? when questions.isNotEmpty)
          QuestionFields(
            questions: questions,
            answers: _answers,
            onChanged: changed,
          ),
        if (error case final message?) FormErrorText(message),
        ActionButton.fullWidth(
          label: l.contactSend,
          color: ActionButtonColor.secondary,
          onPressed: _canSend ? _send : null,
        ),
      ],
    );
  }
}
