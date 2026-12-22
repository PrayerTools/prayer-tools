import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/foundation.dart' show kDebugMode;

import '../build_env.dart';

/// The base host every server address is derived from, as the server's own
/// `PT_SITE_BASE_HOST`: `prayer.tools` for production builds, the local dev
/// server `localhost:3031` (`bun run all`) for debug builds, and the staging
/// server `v3.prayer.tools` for other release builds.
/// `--dart-define=PT_BASE_HOST=…` overrides it, e.g. for a debug build on a
/// physical phone, where `localhost` is the phone itself.
///
/// The special value [sampleBaseHost] runs the app on the recorded sample
/// responses in `assets/sample/api/`, with no server at all.
const String buildBaseHost = String.fromEnvironment(
  'PT_BASE_HOST',
  defaultValue: isProductionBuild
      ? 'prayer.tools'
      : kDebugMode
      ? 'localhost:3031'
      : 'v3.prayer.tools',
);

/// The base host that selects the bundled sample data instead of a server.
const String sampleBaseHost = 'sample';

/// Where the app's server is: the API on `api.<base>`.
class ServerConfig {
  const ServerConfig(this.baseHost);

  /// `prayer.tools`, `localhost:3031` or [sampleBaseHost].
  final String baseHost;

  bool get isSample => baseHost == sampleBaseHost;

  String get _host => baseHost.split(':').first;

  int? get _port {
    final parts = baseHost.split(':');
    return parts.length == 2 ? int.tryParse(parts[1]) : null;
  }

  /// A local server is reached over plain HTTP; everything else over HTTPS.
  bool get _local => _host == 'localhost' || _host.endsWith('.localhost');

  String get scheme => _local ? 'http' : 'https';

  /// [path] on the API host, such as `/v1/directory`.
  Uri api(String path, [Map<String, String>? query]) =>
      _uri('api.$_host', path, query);

  /// The base of site addresses: campaigns live at `<site>.<siteBase>` and
  /// short links at `go.<siteBase>`. Sample data uses the real one.
  String get siteBase => isSample ? 'prayer.tools' : _host;

  /// [path] on site [slug]'s own address.
  Uri site(String slug, String path) => isSample
      ? Uri.https('$slug.$siteBase', path)
      : _uri('$slug.$_host', path, null);

  /// [path] on the platform host itself, such as `/my`.
  Uri platform(String path) => _uri(_host, path, null);

  Uri _uri(String host, String path, Map<String, String>? query) => Uri(
    scheme: scheme,
    host: host,
    port: _port,
    path: path,
    queryParameters: query == null || query.isEmpty ? null : query,
  );

  @override
  bool operator ==(Object other) =>
      other is ServerConfig && other.baseHost == baseHost;

  @override
  int get hashCode => baseHost.hashCode;
}

const _overrideKey = 'server_base_host_override';

/// The server this run uses: the Debug screen's override when one is set,
/// otherwise the build's [buildBaseHost].
Future<ServerConfig> loadServerConfig() async {
  final override = await SharedPreferencesAsync().getString(_overrideKey);
  return ServerConfig(
    override == null || override.isEmpty ? buildBaseHost : override,
  );
}

/// Stores the Debug screen's choice of server, or clears it with null. It
/// takes effect on the next launch, after the local data has been cleared
/// (one server's ids mean nothing to another).
Future<void> saveServerOverride(String? baseHost) async {
  final prefs = SharedPreferencesAsync();
  if (baseHost == null || baseHost.isEmpty) {
    await prefs.remove(_overrideKey);
  } else {
    await prefs.setString(_overrideKey, baseHost);
  }
}
