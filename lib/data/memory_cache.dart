import 'dart:async';

/// A small in-memory cache in front of the repositories.
///
/// It keeps the API that DOXA's disk-backed response cache gave the widgets:
/// [peekCached] lets a screen paint already-loaded data in its first frame
/// (see `CachedDataBuilder`), and [addCacheListener] lets it hear about a
/// refreshed value. What sits behind it — sample data now, the real server
/// later — is the repositories' business.

final Map<String, Object> _memory = <String, Object>{};
final Map<String, Future<Object>> _inFlight = <String, Future<Object>>{};
final Map<String, Set<void Function(Object)>> _listeners =
    <String, Set<void Function(Object)>>{};

/// The value cached for [cacheKey], if one was loaded this session.
T? peekCached<T>(String cacheKey) {
  final value = _memory[cacheKey];
  return value is T ? value : null;
}

/// The value for [cacheKey], loading it with [load] when it isn't cached (or
/// when [forceRefresh]). Concurrent calls for the same key share one load.
Future<T> cachedValue<T extends Object>(
  String cacheKey,
  Future<T> Function() load, {
  bool forceRefresh = false,
}) async {
  if (!forceRefresh) {
    final hit = _memory[cacheKey];
    if (hit is T) return hit;
  }
  final pending = _inFlight[cacheKey];
  if (pending != null) return await pending as T;
  final future = load();
  _inFlight[cacheKey] = future;
  try {
    final value = await future;
    final previous = _memory[cacheKey];
    _memory[cacheKey] = value;
    if (previous != null && !identical(previous, value)) {
      for (final l in [...?_listeners[cacheKey]]) {
        l(value);
      }
    }
    return value;
  } finally {
    _inFlight.remove(cacheKey);
  }
}

void addCacheListener(String cacheKey, void Function(Object value) listener) {
  _listeners
      .putIfAbsent(cacheKey, () => <void Function(Object)>{})
      .add(listener);
}

void removeCacheListener(String cacheKey, void Function(Object) listener) {
  final set = _listeners[cacheKey];
  set?.remove(listener);
  if (set != null && set.isEmpty) _listeners.remove(cacheKey);
}

/// Drops everything cached. The debug screen's "reset sample state" uses it.
void clearMemoryCache() {
  _memory.clear();
}

/// Puts [value] in the cache, for tests.
void seedMemoryCache(String cacheKey, Object value) =>
    _memory[cacheKey] = value;
