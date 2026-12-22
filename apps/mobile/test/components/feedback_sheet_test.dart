import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/feedback/feedback_sheet.dart';
import 'package:mobile_prayer_tools/services/feedback_client.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _NoSender implements FeedbackSender {
  int sends = 0;

  @override
  Future<void> send(FeedbackSubmission submission) async => sends++;
}

void main() {
  testWidgets('Send marks what is missing instead of sending', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final sender = _NoSender();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppStrings.localizationsDelegates,
        supportedLocales: AppStrings.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showFeedbackSheet(context, sender: sender),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final l = lookupAppStrings(const Locale('en'));
    final send = find.text(l.feedbackSend);
    await tester.ensureVisible(send);
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();
    // The message and the name; the email is optional.
    expect(find.text(l.questionRequired), findsNWidgets(2));
    expect(find.text(l.requiredQuestions), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'It broke');
    await tester.enterText(find.byType(TextField).at(1), 'Ada');
    await tester.enterText(find.byType(TextField).at(2), 'ada');
    await tester.pump();
    expect(find.text(l.questionRequired), findsNothing);
    await tester.ensureVisible(send);
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text(l.feedbackInvalidEmail), findsWidgets);
    expect(sender.sends, 0);
  });
}
