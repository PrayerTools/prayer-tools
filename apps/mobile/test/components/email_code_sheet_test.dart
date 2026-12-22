import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/account/email_sign_in_sheet.dart';
import 'package:mobile_prayer_tools/data/api/api_client.dart';
import 'package:mobile_prayer_tools/services/code_cooldown.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';

void main() {
  late DateTime now;
  late CodeCooldown cooldown;
  late int sends;
  ApiException? refusal;
  Completer<void>? confirming;

  setUp(() {
    now = DateTime(2027);
    cooldown = CodeCooldown(now: () => now);
    sends = 0;
    refusal = null;
    confirming = null;
  });

  /// Opens the sheet with the address known, so the code is sent at once.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppStrings.localizationsDelegates,
        supportedLocales: AppStrings.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showEmailCodeSheet(
                context,
                builder: (_) => EmailCodeSheet(
                  title: 'Sign up',
                  email: 'ada@example.com',
                  cooldown: cooldown,
                  send: (email) async {
                    if (refusal case final e?) throw e;
                    sends++;
                    cooldown.sent(email);
                  },
                  confirm: (_, _, _) async => confirming?.future,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tick(WidgetTester tester, int seconds) async {
    now = now.add(Duration(seconds: seconds));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('after the first resend, the button counts down', (tester) async {
    await open(tester);
    expect(sends, 1);
    await tester.tap(find.text('Send a new code'));
    await tester.pump();
    expect(sends, 2);
    await tester.tap(find.text('Send a new code in 0:30'));
    await tick(tester, 12);
    expect(find.text('Send a new code in 0:18'), findsOneWidget);
    expect(sends, 2);
    await tick(tester, 18);
    await tester.tap(find.text('Send a new code'));
    await tester.pump();
    expect(sends, 3);
  });

  testWidgets('opened again while waiting, it asks for the code already sent', (
    tester,
  ) async {
    cooldown
      ..sent('ada@example.com')
      ..sent('ada@example.com');
    await open(tester);
    expect(sends, 0);
    expect(find.byKey(const ValueKey('code')), findsOneWidget);
    expect(find.text('Send a new code in 0:30'), findsOneWidget);
  });

  testWidgets('too many codes says how long to wait', (tester) async {
    refusal = const ApiException(
      429,
      'too_many_codes',
      retryAfter: Duration(minutes: 41, seconds: 5),
    );
    await open(tester);
    expect(find.text('Too many tries. Try again in 42 min.'), findsOneWidget);
  });

  testWidgets('Continue without the whole code marks the field', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('That code is wrong'), findsWidgets);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(find.textContaining('That code is wrong'), findsNothing);
  });

  testWidgets('only Cancel closes it', (tester) async {
    await open(tester);
    final sheet = find.byType(EmailCodeSheet);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    await tester.fling(find.text('Sign up'), const Offset(0, 500), 2000);
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
  });

  testWidgets('a code accepted just after Cancel closes nothing more', (
    tester,
  ) async {
    confirming = Completer();
    await open(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pump(const Duration(milliseconds: 50));
    confirming!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(EmailCodeSheet), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
