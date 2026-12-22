import 'dart:convert' show HtmlEscape, HtmlEscapeMode;

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../models/campaign_detail.dart';
import '../../services/open_external.dart';

/// A champion's video, played in the page as the website plays it: a
/// YouTube or Vimeo player, or the phone's own player for a video file, in a
/// 16:9 frame with rounded corners.
///
/// [baseUrl] is the site's address, which the player sees as the page it is
/// embedded in. Links that leave the player (the YouTube logo, say) open
/// outside the app.
class VideoEmbed extends StatefulWidget {
  const VideoEmbed({super.key, required this.video, this.baseUrl});

  final CampaignVideo video;
  final String? baseUrl;

  @override
  State<VideoEmbed> createState() => _VideoEmbedState();
}

class _VideoEmbedState extends State<VideoEmbed> {
  WebViewController? _controller;

  @override
  void initState() {
    super.initState();
    // No web view in widget tests: the frame stays black.
    if (WebViewPlatform.instance == null) return;
    final params = WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(allowsInlineMediaPlayback: true)
        : const PlatformWebViewControllerCreationParams();
    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (!request.isMainFrame || _isPlayerPage(request.url)) {
              return NavigationDecision.navigate;
            }
            openExternal(request.url);
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadHtmlString(_html(widget.video), baseUrl: widget.baseUrl);
  }

  /// The page the player is loaded into: [VideoEmbed.baseUrl] as iOS and
  /// Android report it (with or without a trailing `/`), or `about:blank`
  /// when there is none.
  bool _isPlayerPage(String url) {
    final u = Uri.tryParse(url);
    if (u == null) return false;
    if (u.scheme == 'about') return true;
    final base = Uri.tryParse(widget.baseUrl ?? '');
    return base != null &&
        u.scheme == base.scheme &&
        u.host == base.host &&
        u.port == base.port &&
        (u.path.isEmpty || u.path == '/') &&
        !u.hasQuery;
  }

  static String _html(CampaignVideo video) {
    final src = const HtmlEscape(HtmlEscapeMode.attribute).convert(video.src);
    final player = video.isFile
        ? '<video src="$src" controls playsinline preload="metadata"></video>'
        : '<iframe src="$src" allow="autoplay; fullscreen; picture-in-picture; '
              'encrypted-media" allowfullscreen '
              'referrerpolicy="strict-origin-when-cross-origin"></iframe>';
    return '<!doctype html><html><head>'
        '<meta name="viewport" content="width=device-width, initial-scale=1">'
        '<style>html,body{margin:0;height:100%;background:#000}'
        'iframe,video{position:absolute;inset:0;width:100%;height:100%;'
        'border:0}</style></head><body>$player</body></html>';
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: controller == null
            ? const ColoredBox(color: Colors.black)
            : WebViewWidget(controller: controller),
      ),
    );
  }
}
