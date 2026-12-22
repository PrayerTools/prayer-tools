import 'package:material_ui/material_ui.dart';

import '../../data/api/api_client.dart';
import '../../models/campaign.dart';
import '../../services/app_log.dart';
import '../../services/reminders_notifications.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_typography.dart';
import '../account/email_sign_in_sheet.dart';
import '../misc/hyphenated_text.dart';
import '../misc/notice.dart';
import '../notifications/enable_notifications_prompt.dart';
import 'section_card.dart';

/// "Notify me when this campaign runs again", on an ended campaign's page.
/// One tap asks for a push. A signed-in person hears by email too; anyone
/// else can add their email afterwards.
class NotifyCard extends StatefulWidget {
  const NotifyCard({super.key, required this.campaign});

  final Campaign campaign;

  @override
  State<NotifyCard> createState() => _NotifyCardState();
}

class _NotifyCardState extends State<NotifyCard> {
  bool _busy = false;

  Future<void> _ask({required bool email}) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    setState(() => _busy = true);
    try {
      await app.runNotices.ask(
        widget.campaign,
        language: app.content.languageFor(widget.campaign.slug),
        email: email,
      );
    } catch (e, s) {
      final offline = e is ApiException && e.isNetwork;
      if (!offline) reportError(e, s, reason: 'notify request failed');
      showNotice(
        messenger,
        offline ? l.notifyOffline : l.notifyFailed,
        kind: offline ? NoticeKind.warning : NoticeKind.error,
      );
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    // The push needs permission. Only a first ask shows anything; someone who
    // said no before gets the prompt on the card instead.
    await ensureNotificationPermission();
  }

  Future<void> _addEmail() async {
    if (app.identity.account.value == null) {
      final signedIn = await showEmailSignInSheet(
        context,
        intro: AppStrings.of(context)
            .notifyEmailIntro(widget.campaign.siteName),
      );
      if (!signedIn || !mounted) return;
    }
    await _ask(email: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    Widget text(String s) => HyphenatedText(
      s,
      style: AppTypography.bodyMedium,
      textAlign: TextAlign.center,
    );
    return ListenableBuilder(
      listenable: Listenable.merge([
        app.runNotices.state,
        app.identity.account,
      ]),
      builder: (context, _) {
        final byEmail = app.runNotices.state.value[widget.campaign.slug];
        final account = app.identity.account.value;
        final emailNote = account == null
            ? null
            : l.notifyEmailNote(account.email, widget.campaign.siteName);
        return SectionCard.titled(
          title: l.betweenNotifyTitle,
          children: switch (byEmail) {
            null => [
              if (emailNote != null) text(emailNote),
              _button(
                icon: Icons.notifications_outlined,
                label: l.betweenNotifyButton,
                onPressed: () => _ask(email: account != null),
              ),
            ],
            true => [
              text(l.notifyAskedEmail),
              const EnableNotificationsPrompt(),
            ],
            false => [
              text(l.notifyAsked),
              const EnableNotificationsPrompt(),
              if (emailNote != null) text(emailNote),
              _button(
                icon: Icons.mail_outline,
                label: l.notifyAddEmail,
                onPressed: _addEmail,
              ),
            ],
          },
        );
      },
    );
  }

  Widget _button({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) => Center(
    child: OutlinedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      onPressed: _busy ? null : onPressed,
    ),
  );
}
