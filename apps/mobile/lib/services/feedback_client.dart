import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;

/// Where the app's feedback goes: the "Prayer.Tools Mobile app" project on
/// the go-apps Feedback board, through the same public endpoint the
/// `<feedback-web-component>` widget posts to (`POST /api/v1/feedback`).
/// `--dart-define=PT_FEEDBACK_HOST=…` / `PT_FEEDBACK_PROJECT=…` point a build
/// at another board.
class FeedbackConfig {
  const FeedbackConfig._();

  static const String host = String.fromEnvironment(
    'PT_FEEDBACK_HOST',
    defaultValue: 'apps.gospelambition.org',
  );

  static const String projectId = String.fromEnvironment(
    'PT_FEEDBACK_PROJECT',
    defaultValue: '73f39528-499e-4500-8390-a097398d2411',
  );
}

/// The two kinds of feedback the board takes.
enum FeedbackKind {
  problem('bug'),
  idea('idea');

  const FeedbackKind(this.apiValue);

  /// The board's `feedback_sub_type`.
  final String apiValue;
}

/// What the person wrote, and who they are.
class FeedbackSubmission {
  const FeedbackSubmission({
    required this.kind,
    required this.message,
    required this.name,
    this.email,
    this.screen,
    this.context = const {},
    this.screenshot,
  });

  final FeedbackKind kind;
  final String message;
  final String name;

  /// Where the team's reply goes. Optional.
  final String? email;

  /// The app screen the person was on, such as `/pray`.
  final String? screen;

  /// App version, platform and the like, for whoever triages it.
  final Map<String, Object?> context;

  /// A PNG of the screen the person was on, when they chose to send one.
  final Uint8List? screenshot;

  Map<String, Object?> toJson() => {
    'project_id': FeedbackConfig.projectId,
    'feedback_sub_type': kind.apiValue,
    // A problem's text is its description, an idea's is the idea itself.
    if (kind == FeedbackKind.problem)
      'problem_description': message
    else
      'suggested_fix': message,
    'submitter_name': name,
    if (email case final e? when e.isNotEmpty) 'submitter_email': e,
    'page_path': ?screen,
    'locale': Platform.localeName,
    'client_context': context,
  };
}

/// Why a submission failed.
enum FeedbackFailure {
  /// The board wasn't reached; trying again may work.
  network,

  /// The board refused what was sent, such as an email it can't use.
  rejected,

  /// Too many sends from this phone in a short time.
  tooMany,

  /// The board failed.
  server,
}

class FeedbackException implements Exception {
  const FeedbackException(this.failure, [this.message]);

  final FeedbackFailure failure;
  final String? message;

  @override
  String toString() => 'FeedbackException($failure, $message)';
}

/// Where feedback is sent. The sheet depends on this, so tests can swap in a
/// fake.
abstract interface class FeedbackSender {
  /// Sends [submission]; throws a [FeedbackException] when it isn't taken.
  Future<void> send(FeedbackSubmission submission);
}

/// Sends feedback to the board. No account is needed: the board takes a name
/// and, optionally, an email address.
class FeedbackClient implements FeedbackSender {
  FeedbackClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
  }) : _http = httpClient ?? http.Client();

  final http.Client _http;
  final Duration timeout;

  Uri get _endpoint => Uri.https(FeedbackConfig.host, '/api/v1/feedback');

  @override
  Future<void> send(FeedbackSubmission submission) async {
    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _http.send(_request(submission)).timeout(timeout),
      ).timeout(timeout);
    } on TimeoutException {
      throw const FeedbackException(FeedbackFailure.network);
    } on http.ClientException catch (e) {
      throw FeedbackException(FeedbackFailure.network, e.message);
    } on Exception catch (e) {
      // SocketException, HandshakeException and the like.
      throw FeedbackException(FeedbackFailure.network, '$e');
    }
    final code = res.statusCode;
    if (code >= 200 && code < 300) return;
    final message = _errorMessage(res.body);
    throw FeedbackException(switch (code) {
      429 => FeedbackFailure.tooMany,
      >= 500 => FeedbackFailure.server,
      _ => FeedbackFailure.rejected,
    }, message);
  }

  /// JSON on its own; with a screenshot, the board's multipart form: the
  /// JSON as a `payload` field and the picture as a `screenshot` file.
  http.BaseRequest _request(FeedbackSubmission submission) {
    final payload = jsonEncode(submission.toJson());
    final screenshot = submission.screenshot;
    if (screenshot == null) {
      return http.Request('POST', _endpoint)
        ..headers['Content-Type'] = 'application/json'
        ..headers['Accept'] = 'application/json'
        ..body = payload;
    }
    return http.MultipartRequest('POST', _endpoint)
      ..headers['Accept'] = 'application/json'
      ..fields['payload'] = payload
      ..files.add(
        http.MultipartFile.fromBytes(
          'screenshot',
          screenshot,
          filename: 'screenshot.png',
          contentType: MediaType('image', 'png'),
        ),
      );
  }

  static String? _errorMessage(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map) {
        return (json['statusMessage'] ?? json['message'])?.toString();
      }
    } on FormatException {
      // Not JSON.
    }
    return null;
  }
}
