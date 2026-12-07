import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the browser or the app that handles it. A link that can't
/// be parsed, or isn't absolute, is ignored; returns whether one was opened.
Future<bool> openExternal(String url) async {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) return false;
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
