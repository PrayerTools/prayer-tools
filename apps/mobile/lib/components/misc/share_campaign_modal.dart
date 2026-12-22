import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/campaign.dart';
import '../../services/campaign_names.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import 'app_icon.dart';
import 'closable_dialog.dart';
import 'hyphenated_text.dart';

/// Shares campaign [slug], called [name]: the modal below, with the
/// campaign's page on its site's Prayer.Tools address, and the share sheet's
/// message. The page opens in the app on phones that have it. A site with its
/// own domain is shared by this address too: its domain can't open the app,
/// and this address leads browsers there.
Future<void> shareCampaign(
  BuildContext context, {
  required String slug,
  required String name,
}) {
  final (site, campaign) = parseCampaignKey(slug)!;
  final url = app.config.site(site, '/$campaign').toString();
  // The campaign's own message, in the words its website shares it with.
  final message =
      knownCampaign(slug)?.shareMessage ??
      AppStrings.of(context).shareMessage(name);
  final text = '$message $url';
  return showShareCampaignModal(
    context,
    url: url,
    campaignName: name,
    // iPads require a popover anchor; the modal reports where it was.
    onShareLink: (origin) => SharePlus.instance.share(
      ShareParams(text: text, sharePositionOrigin: origin),
    ),
  );
}

/// Shows the single share surface for a campaign: a QR code of [url] for
/// someone physically nearby to scan, and a button handing the same link to
/// the device's share sheet for everyone else.
///
/// The two are one modal rather than two card buttons because they are the
/// same act — the QR is just the in-person channel.
Future<void> showShareCampaignModal(
  BuildContext context, {
  required String url,
  required String campaignName,
  required ValueChanged<Rect?> onShareLink,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => ShareCampaignModal(
      url: url,
      campaignName: campaignName,
      onShareLink: onShareLink,
    ),
  );
}

class ShareCampaignModal extends StatelessWidget {
  const ShareCampaignModal({
    super.key,
    required this.url,
    required this.campaignName,
    required this.onShareLink,
  });

  final String url;
  final String campaignName;

  /// Called once the modal has closed, with the modal's own bounds — iPads
  /// need a popover anchor for the share sheet, and the modal is the last
  /// thing the user touched.
  final ValueChanged<Rect?> onShareLink;

  void _shareLink(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    // Close first: the share sheet is the end of this interaction, and
    // returning from it to a stale QR dialog reads as a dead end.
    Navigator.of(context).pop();
    onShareLink(origin);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return ClosableDialog(
      // A QR code scans best dark on white, so this dialog stays light.
      alwaysLight: true,
      builder: (context) => [
        QrImageView(
          data: url,
          version: QrVersions.auto,
          // Shrink on short viewports so a scannable code stays fully
          // visible without scrolling (the QR itself never scales with
          // font size, only the caption does).
          size: math.min(240.0, MediaQuery.sizeOf(context).height * 0.4),
          backgroundColor: context.palette.white,
          eyeStyle: QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: context.palette.primary,
          ),
          dataModuleStyle: QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: context.palette.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        HyphenatedText(
          l.scanToPray(campaignName),
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        ActionButton.fullWidth(
          label: l.shareLink,
          icon: AppIcon(AppIconName.share, color: context.palette.white),
          onPressed: () => _shareLink(context),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
