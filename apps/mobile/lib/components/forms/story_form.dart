import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../cards/section_card.dart';
import '../inputs/checkbox_field.dart';
import '../inputs/text_field.dart';
import '../misc/hyphenated_text.dart';
import 'checked_field.dart';
import 'form_sheet_body.dart';
import 'reply_fields.dart';
import 'sends_form.dart';

/// "Share a story or feedback" on an ended campaign's page, as the website's:
/// the story, who it is from, and how it may be used.
class StoryFormCard extends StatefulWidget {
  const StoryFormCard({super.key, required this.campaign});

  final Campaign campaign;

  @override
  State<StoryFormCard> createState() => _StoryFormCardState();
}

class _StoryFormCardState extends State<StoryFormCard>
    with SendsForm<StoryFormCard> {
  final _from = ReplyAddress();
  final _story = TextEditingController();
  bool _mayPublish = false;
  bool _mayPlatform = false;
  bool _useName = false;
  bool _sent = false;

  @override
  void dispose() {
    _from.dispose();
    _story.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!checkForm()) return;
    final shared = _mayPublish || _mayPlatform;
    final sent = await sendForm(
      () => app.sendStory(widget.campaign.siteSlug, {
        ..._from.toJson(),
        'story': _story.text.trim(),
        'campaign': ?widget.campaign.campaignId,
        'may_publish': _mayPublish,
        'may_platform': _mayPlatform,
        'use_name': shared && _useName,
      }),
      what: 'story form',
    );
    if (sent && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    if (_sent) {
      return SectionCard.titled(
        title: l.storyTitle,
        children: [
          Semantics(
            liveRegion: true,
            child: HyphenatedText(
              l.storyDone,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }
    return Form(
      key: formKey,
      child: SectionCard.titled(
        title: l.storyTitle,
        children: [
          HyphenatedText(
            l.storyIntro(widget.campaign.siteName),
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          CheckedField(
            problem: blankProblem(l, _story.text),
            builder: (errorText) => AppTextField(
              errorText: errorText,
              label: requiredLabel(l.storyLabel),
              controller: _story,
              keyboardType: TextInputType.multiline,
              minLines: 5,
              maxLines: 12,
              onChanged: (_) => changed(),
            ),
          ),
          ReplyFields(address: _from, onChanged: changed),
          HyphenatedText(l.storyPermissions, style: AppTypography.titleMedium),
          CheckboxField(
            label: l.storyMayPublish,
            value: _mayPublish,
            onChanged: (v) => setState(() => _mayPublish = v),
          ),
          CheckboxField(
            label: l.storyMayPlatform,
            value: _mayPlatform,
            onChanged: (v) => setState(() => _mayPlatform = v),
          ),
          if (_mayPublish || _mayPlatform) ...[
            HyphenatedText(l.storyNameChoice, style: AppTypography.bodyMedium),
            RadioGroup<bool>(
              groupValue: _useName,
              onChanged: (v) => setState(() => _useName = v ?? false),
              child: Column(
                children: [
                  for (final (value, label) in [
                    (false, l.storyKeepAnonymous),
                    (true, l.storyUseName),
                  ])
                    RadioListTile<bool>(
                      value: value,
                      contentPadding: EdgeInsets.zero,
                      title: Text(label, style: AppTypography.bodyMedium),
                    ),
                ],
              ),
            ),
          ],
          if (error case final message?) FormErrorText(message),
          ActionButton.fullWidth(
            label: l.storySend,
            color: ActionButtonColor.secondary,
            onPressed: busy ? null : _send,
          ),
        ],
      ),
    );
  }
}
