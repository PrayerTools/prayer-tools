import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/app_state.dart';
import 'site_links.dart';

/// Opens [url] in the browser or the app that handles it. A link that can't
/// be parsed, or isn't absolute, is ignored; returns whether one was opened.
///
/// On Android a page of our own sites opens in a browser tab over the app:
/// handed to the system, the app itself could be what opens it. iOS never
/// hands an app its own links.
Future<bool> openExternal(String url) async {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) return false;
  try {
    final ours =
        defaultTargetPlatform == TargetPlatform.android &&
        isServerLink(uri, app.config);
    return await launchUrl(
      uri,
      mode: ours ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}
