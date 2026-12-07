import 'package:material_ui/material_ui.dart';

import '../../services/reminders_notifications.dart';

/// Gives a [State] the OS notification permission as [notificationsGranted],
/// checked when the widget appears and again whenever the app comes back to
/// the foreground, since the user may have changed it in the OS settings.
///
/// Mix in after [WidgetsBindingObserver]:
/// `with WidgetsBindingObserver, WatchesNotificationPermission`.
mixin WatchesNotificationPermission<T extends StatefulWidget>
    on State<T>, WidgetsBindingObserver {
  /// Null until the first check finishes.
  bool? notificationsGranted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refreshNotificationPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) refreshNotificationPermission();
  }

  Future<void> refreshNotificationPermission() async {
    final granted = await notificationsAuthorized();
    if (mounted) setState(() => notificationsGranted = granted);
  }
}
