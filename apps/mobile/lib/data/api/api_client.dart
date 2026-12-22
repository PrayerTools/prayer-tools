import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException, HandshakeException;

import 'package:http/http.dart' as http;

import '../../config/server_config.dart';

/// A request that didn't succeed. [statusCode] is null when the server was
/// never reached (offline, DNS, TLS, timeout).
class ApiException implements Exception {
  const ApiException(
    this.statusCode,
    this.message, {
    this.body,
    this.retryAfter,
  });

  final int? statusCode;
  final String message;

  /// The decoded error body, when the server sent JSON.
  final Object? body;

  /// How long the server asked to wait before trying again, when it said.
  final Duration? retryAfter;

  /// The server was never reached; the request can be retried as it is.
  bool get isNetwork => statusCode == null;

  /// The server failed; the request can be retried later as it is.
  bool get isServer => statusCode != null && statusCode! >= 500;

  @override
  String toString() => 'ApiException($statusCode, $message)';
}

/// How a `GET` uses the stored copy of its response.
enum CachePolicy {
  /// Ask the server; use the stored copy only when it can't be reached.
  networkFirst,

  /// Use the stored copy when there is one; ask the server otherwise.
  cacheFirst,

  /// Always ask the server, and store what it says.
  refresh,
}

/// Stored `GET` responses, by URL.
abstract interface class ResponseCache {
  Future<String?> read(Uri uri);
  Future<void> write(Uri uri, String body);
}

/// Where the device credential comes from, for authed requests.
abstract interface class CredentialSource {
  /// The bearer credential, or null when the device isn't registered.
  String? get credential;
}

/// JSON over HTTP to the public server's `/v1` API. Every failure becomes an
/// [ApiException].
class ApiClient {
  ApiClient({
    required this.config,
    required http.Client httpClient,
    this.credentials,
    this.cache,
    this.timeout = const Duration(seconds: 20),
  }) : _http = httpClient;

  final ServerConfig config;
  final CredentialSource? credentials;

  /// Where public `GET` responses are kept for offline use.
  final ResponseCache? cache;
  final Duration timeout;
  final http.Client _http;

  /// GET [uri]'s JSON body. [authed] sends the device credential; authed
  /// responses are never stored. Public ones are, and [policy] says when
  /// the stored copy is used.
  Future<Object?> get(
    Uri uri, {
    bool authed = false,
    CachePolicy policy = CachePolicy.networkFirst,
  }) async {
    final cache = authed ? null : this.cache;
    if (cache == null) return _send('GET', uri, authed: authed);
    if (policy == CachePolicy.cacheFirst) {
      final stored = await cache.read(uri);
      if (stored != null) return jsonDecode(stored);
    }
    try {
      final body = await _send('GET', uri, authed: false);
      await cache.write(uri, jsonEncode(body));
      return body;
    } on ApiException catch (e) {
      if (!e.isNetwork || policy == CachePolicy.refresh) rethrow;
      final stored = await cache.read(uri);
      if (stored == null) rethrow;
      return jsonDecode(stored);
    }
  }

  /// POST, PUT, PATCH or DELETE [uri] with a JSON [body].
  Future<Object?> send(
    String method,
    Uri uri, {
    Object? body,
    bool authed = true,
  }) => _send(method, uri, body: body, authed: authed);

  Future<Object?> _send(
    String method,
    Uri uri, {
    Object? body,
    required bool authed,
  }) async {
    final request = http.Request(method, uri)
      ..headers['accept'] = 'application/json';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (authed) {
      final credential = credentials?.credential;
      if (credential == null) {
        throw const ApiException(401, 'Not registered');
      }
      request.headers['authorization'] = 'Bearer $credential';
    }
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _http.send(request).timeout(timeout),
      ).timeout(timeout);
    } on TimeoutException {
      throw const ApiException(null, 'Timed out');
    } on SocketException catch (e) {
      throw ApiException(null, e.message);
    } on HandshakeException catch (e) {
      throw ApiException(null, e.message);
    } on http.ClientException catch (e) {
      throw ApiException(null, e.message);
    }
    final decoded = _decode(response);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    final message = decoded is Map<String, dynamic>
        ? (decoded['statusMessage'] ?? decoded['message'])?.toString()
        : null;
    throw ApiException(
      response.statusCode,
      message ?? response.reasonPhrase ?? 'HTTP ${response.statusCode}',
      body: decoded,
      retryAfter: switch (int.tryParse(response.headers['retry-after'] ?? '')) {
        final seconds? => Duration(seconds: seconds),
        null => null,
      },
    );
  }

  Object? _decode(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }
}

/// Reads [json] as an object, or throws an [ApiException] naming [what]: a
/// response that isn't the shape the API documents is a server fault.
Map<String, dynamic> asJsonObject(Object? json, String what) {
  if (json is Map<String, dynamic>) return json;
  throw ApiException(500, 'Unexpected response for $what');
}
