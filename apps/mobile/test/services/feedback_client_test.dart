import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_prayer_tools/services/feedback_client.dart';

void main() {
  const problem = FeedbackSubmission(
    kind: FeedbackKind.problem,
    message: 'The calendar is blank',
    name: 'Sam',
    email: 'sam@example.com',
    screen: '/pray',
    context: {'platform': 'ios'},
  );

  group('FeedbackSubmission.toJson', () {
    test('a problem is a bug with a problem description', () {
      final json = problem.toJson();
      expect(json['project_id'], FeedbackConfig.projectId);
      expect(json['feedback_sub_type'], 'bug');
      expect(json['problem_description'], 'The calendar is blank');
      expect(json.containsKey('suggested_fix'), isFalse);
      expect(json['submitter_name'], 'Sam');
      expect(json['submitter_email'], 'sam@example.com');
      expect(json['page_path'], '/pray');
      expect(json['client_context'], {'platform': 'ios'});
    });

    test('an idea goes in suggested_fix; a blank email is left out', () {
      final json = const FeedbackSubmission(
        kind: FeedbackKind.idea,
        message: 'Dark mode for the calendar',
        name: 'Sam',
        email: '',
      ).toJson();
      expect(json['feedback_sub_type'], 'idea');
      expect(json['suggested_fix'], 'Dark mode for the calendar');
      expect(json.containsKey('problem_description'), isFalse);
      expect(json.containsKey('submitter_email'), isFalse);
      expect(json.containsKey('page_path'), isFalse);
    });
  });

  group('FeedbackClient.send', () {
    test('posts JSON to the board', () async {
      late http.Request sent;
      final client = FeedbackClient(
        httpClient: MockClient((req) async {
          sent = req;
          return http.Response('{"id":"x","status":"new"}', 200);
        }),
      );
      await client.send(problem);
      expect(sent.method, 'POST');
      expect(sent.url, Uri.https(FeedbackConfig.host, '/api/v1/feedback'));
      expect(sent.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(sent.body)['submitter_name'], 'Sam');
    });

    test('a screenshot goes as a multipart form', () async {
      late http.Request sent;
      final client = FeedbackClient(
        httpClient: MockClient((req) async {
          sent = req;
          return http.Response('{}', 200);
        }),
      );
      await client.send(
        FeedbackSubmission(
          kind: FeedbackKind.problem,
          message: 'Blank',
          name: 'Sam',
          screenshot: Uint8List.fromList([1, 2, 3]),
        ),
      );
      expect(sent.headers['Content-Type'], startsWith('multipart/form-data'));
      final body = latin1.decode(sent.bodyBytes);
      expect(body, contains('name="payload"'));
      expect(body, contains('"problem_description":"Blank"'));
      expect(body, contains('name="screenshot"; filename="screenshot.png"'));
      expect(body, contains('content-type: image/png'));
    });

    Future<FeedbackException> failure(http.Response res) async {
      final client = FeedbackClient(httpClient: MockClient((_) async => res));
      try {
        await client.send(problem);
      } on FeedbackException catch (e) {
        return e;
      }
      fail('expected a FeedbackException');
    }

    test('maps statuses to failures', () async {
      final rejected = await failure(
        http.Response('{"statusMessage":"Invalid email address"}', 400),
      );
      expect(rejected.failure, FeedbackFailure.rejected);
      expect(rejected.message, 'Invalid email address');
      expect(
        (await failure(http.Response('', 429))).failure,
        FeedbackFailure.tooMany,
      );
      expect(
        (await failure(http.Response('oops', 502))).failure,
        FeedbackFailure.server,
      );
    });

    test('a connection failure is a network failure', () async {
      final client = FeedbackClient(
        httpClient: MockClient((_) async => throw http.ClientException('down')),
      );
      expect(
        () => client.send(problem),
        throwsA(
          isA<FeedbackException>().having(
            (e) => e.failure,
            'failure',
            FeedbackFailure.network,
          ),
        ),
      );
    });
  });
}
