import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/prayer_content/praying_as_group.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';

void main() {
  testWidgets('Send says what is wrong with the count instead of sending', (
    tester,
  ) async {
    final sent = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppStrings.localizationsDelegates,
        supportedLocales: AppStrings.supportedLocales,
        home: Scaffold(
          body: Center(child: PrayingAsGroup(onSend: (n) async => sent.add(n))),
        ),
      ),
    );
    final l = lookupAppStrings(const Locale('en'));
    await tester.tap(find.text(l.groupQuestion));
    await tester.pump();

    await tester.enterText(find.byType(TextField), '1');
    await tester.pump();
    await tester.tap(find.text(l.groupSubmit));
    await tester.pumpAndSettle();
    expect(sent, isEmpty);
    expect(find.text(l.groupCountRange(2, 10000)), findsOneWidget);

    await tester.enterText(find.byType(TextField), '12');
    await tester.pump();
    expect(find.text(l.groupCountRange(2, 10000)), findsNothing);
    await tester.tap(find.text(l.groupSubmit));
    await tester.pumpAndSettle();
    expect(sent, [12]);
    expect(find.text(l.groupThanks), findsOneWidget);
  });
}
