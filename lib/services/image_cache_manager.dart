import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Disk cache for the campaign photos rendered by `AppImage`.
class AppImageCacheManager {
  AppImageCacheManager._();

  static const key = 'prayer_tools_image_cache';

  static final Config config = Config(
    key,
    stalePeriod: const Duration(days: 30),
    maxNrOfCacheObjects: 400,
  );

  static final CacheManager instance = CacheManager(config);

  /// Downloads [url] into the cache without displaying it, so a screen opens
  /// with its photos already local. Best effort: failures are ignored.
  static Future<void> warm(String? url) {
    if (url == null || url.isEmpty) return Future.value();
    return _warming[url] ??= _warm(url)
        .whenComplete(() => _warming.remove(url));
  }

  static final Map<String, Future<void>> _warming = {};

  static Future<void> _warm(String url) async {
    try {
      final cached = await instance.getFileFromCache(url);
      if (cached != null) return;
      await instance.downloadFile(url);
    } catch (_) {
      // Offline, or a bad URL — the widget shows its placeholder.
    }
  }

  static Future<void> clear() => instance.emptyCache();
}
