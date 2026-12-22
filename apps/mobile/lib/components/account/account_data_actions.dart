import 'dart:convert';
import 'dart:io';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/api/api_client.dart';
import '../../services/app_log.dart';
import '../../services/device_reset.dart';
import '../../services/open_external.dart';
import '../../state/app_state.dart';
import '../../state/identity.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../buttons/action_button.dart';
import '../misc/action_modal.dart';
import '../misc/hyphenated_text.dart';
import '../misc/notice.dart';

/// Settings' "Open My prayer on the web" (while signed in), "Download my
/// data" and "Delete my account", as My prayer on the website has them. The
/// first opens the website signed in, with a one-time link from the server. The download is the same file as the website's,
/// handed to the share sheet. Deleting says first what will stay (a
/// champion's account does, and so do the others the website keeps), then
/// clears the phone and starts onboarding again.
class AccountDataActions extends StatefulWidget {
  const AccountDataActions({super.key});

  @override
  State<AccountDataActions> createState() => _AccountDataActionsState();
}

class _AccountDataActionsState extends State<AccountDataActions> {
  bool _busy = false;

  Future<void> _openMyPrayer() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    setState(() => _busy = true);
    try {
      if (await openExternal(await app.identity.webLink())) return;
    } catch (e, s) {
      if (e is! ApiException || !e.isNetwork) {
        reportError(e, s, reason: 'web link failed');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    showNotice(messenger, l.couldNotOpenLink, kind: NoticeKind.error);
  }

  Future<void> _download(Rect? origin) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    setState(() => _busy = true);
    try {
      final data = await app.exportMyData();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/my-prayer-data.json');
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          sharePositionOrigin: origin,
        ),
      );
    } catch (e, s) {
      if (e is! ApiException || !e.isNetwork) {
        reportError(e, s, reason: 'data download failed');
      }
      showNotice(messenger, l.downloadMyDataFailed, kind: NoticeKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l = AppStrings.of(context);
    setState(() => _busy = true);
    try {
      final preview = await app.deletionPreview();
      if (!mounted) return;
      final keeps = switch (preview.keeps) {
        null => null,
        'team' => l.deleteAccountKeepsChampion(preview.championOf.join(', ')),
        _ => l.deleteAccountKeepsAdmin,
      };
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => ActionModal(
          message: [
            l.deleteAccountConfirmTitle,
            l.deleteAccountConfirmBody,
            ?keeps,
          ].join('\n\n'),
          // The safe choice trails, as in the sign-out confirm.
          actionButtons: [
            ActionButton(
              label: l.deleteMyAccount,
              onPressed: () => Navigator.of(ctx).pop(true),
              color: ActionButtonColor.secondaryLight,
              isOutlined: true,
            ),
            ActionButton(
              label: l.cancel,
              onPressed: () => Navigator.of(ctx).pop(false),
              color: ActionButtonColor.white,
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      final kept = await deleteAccountAndReset();
      showNotice(
        messenger,
        switch (kept) {
          null => l.accountDeleted,
          'operator' => l.accountDeletedKeptOperator,
          'team' => l.accountDeletedKeptTeam,
          'admin_sign_in' => l.accountDeletedKeptAdminSignIn,
          _ => l.accountDeletedKeptRecords,
        },
        kind: NoticeKind.success,
        duration: const Duration(seconds: 8),
      );
      router.go('/wizard');
    } catch (e, s) {
      if (e is! ApiException || !e.isNetwork) {
        reportError(e, s, reason: 'account deletion failed');
      }
      showNotice(messenger, l.deleteAccountFailed, kind: NoticeKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return Column(
      children: [
        ValueListenableBuilder<SignedInAccount?>(
          valueListenable: app.identity.account,
          builder: (context, account, _) => account == null
              ? const SizedBox.shrink()
              : ListTile(
                  contentPadding: EdgeInsets.zero,
                  enabled: !_busy,
                  title: HyphenatedText(l.openMyPrayerOnWeb),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: _openMyPrayer,
                ),
        ),
        Builder(
          builder: (context) => ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: !_busy,
            title: HyphenatedText(l.downloadMyData),
            trailing: const Icon(Icons.download_outlined),
            onTap: () {
              final box = context.findRenderObject() as RenderBox?;
              _download(
                box == null ? null : box.localToGlobal(Offset.zero) & box.size,
              );
            },
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          enabled: !_busy,
          title: HyphenatedText(
            l.deleteMyAccount,
            style: TextStyle(color: context.palette.danger),
          ),
          trailing: Icon(Icons.delete_outline, color: context.palette.danger),
          onTap: _delete,
        ),
      ],
    );
  }
}
