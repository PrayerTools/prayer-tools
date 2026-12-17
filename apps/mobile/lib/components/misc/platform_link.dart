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
  String? Function(PlatformLinks links) pick,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppStrings.of(context).couldNotOpenLink;
  try {
    // Links loaded earlier in the session may be from before the server had
    // this one, so a missing link is asked for again.
    final url =
        pick(await fetchPlatformLinks()) ??
        pick(await fetchPlatformLinks(forceRefresh: true));
    if (url != null && await openExternal(url)) return;
  } catch (_) {
    // Offline with nothing stored: said below.
  }
  showNotice(messenger, failed, kind: NoticeKind.error);
}

/// Shows [child] only once the platform links are loaded and have a
/// donation page, so no Give link leads nowhere.
class IfCanGive extends StatefulWidget {
  const IfCanGive({super.key, required this.child});

  final Widget child;

  @override
  State<IfCanGive> createState() => _IfCanGiveState();
}

class _IfCanGiveState extends State<IfCanGive> {
  late final Future<PlatformLinks> _links = fetchPlatformLinks();

  @override
  Widget build(BuildContext context) => FutureBuilder<PlatformLinks>(
    future: _links,
    builder: (context, snap) =>
        snap.data?.donateUrl == null ? const SizedBox.shrink() : widget.child,
  );
}
