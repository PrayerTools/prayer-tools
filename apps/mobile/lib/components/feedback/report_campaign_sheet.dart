import 'package:material_ui/material_ui.dart';

import '../../data/api/api_client.dart';
import '../../models/campaign.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../inputs/text_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/notice.dart';
import '../misc/titles.dart';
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
        style: TextButton.styleFrom(
          foregroundColor: context.palette.textMuted,
        ),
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

class _ReportSheetState extends State<_ReportSheet> {
  final _note = TextEditingController();
  ReportReason? _reason;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _canSend {
    final reason = _reason;
    if (_sending || reason == null) return false;
    return !reason.needsNote || _note.text.trim().isNotEmpty;
  }

  Future<void> _send() async {
    final l = AppStrings.of(context);
    final note = _note.text.trim();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await app.reportCampaign(
        widget.campaign.siteSlug,
        reason: _reason!.code,
        details: note.isEmpty ? null : note,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.isNetwork
            ? l.reportOffline
            : e.statusCode == 429
            ? l.feedbackTooMany
            : l.reportFailed;
      });
    }
  }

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
            Center(child: H2(l.reportCampaign)),
            const SizedBox(height: AppSpacing.md),
            HyphenatedText(
              l.reportIntro(widget.campaign.name),
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (r) => setState(() => _reason = r),
              child: Column(
                children: [
                  for (final r in ReportReason.values)
                    RadioListTile<ReportReason>(
                      value: r,
                      contentPadding: EdgeInsets.zero,
                      title: Text(r.label(l), style: AppTypography.bodyMedium),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: _reason?.needsNote == true
                  ? l.reportNoteRequired
                  : l.reportNote,
              controller: _note,
              keyboardType: TextInputType.multiline,
              minLines: 3,
              maxLines: 6,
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
                  label: l.reportSend,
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
