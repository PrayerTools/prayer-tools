import 'package:material_ui/material_ui.dart';

import '../../models/platform_links.dart';
import '../../services/campaigns_service.dart';
import '../../services/open_external.dart';
import '../../strings/app_strings.dart';
import 'notice.dart';

/// Opens one of Prayer.Tools' own pages ([pick] chooses which) in the
/// browser, or says so when its address can't be loaded.
Future<void> openPlatformLink(
  BuildContext context,
  String Function(PlatformLinks links) pick,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppStrings.of(context).couldNotOpenLink;
  try {
    if (await openExternal(pick(await fetchPlatformLinks()))) return;
  } catch (_) {
    // Offline with nothing stored: said below.
  }
  showNotice(messenger, failed, kind: NoticeKind.error);
}
