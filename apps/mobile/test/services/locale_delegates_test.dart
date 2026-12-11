import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/services/locale_controller.dart';

void main() {
  // Material's and Cupertino's text must load in every app language, or
  // switching to one fails with "No MaterialLocalizations found".
  for (final locale in appLocales) {
    testWidgets('Material and Cupertino text load in $locale', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: appLocales,
          locale: locale,
          home: Builder(
            builder: (context) {
              MaterialLocalizations.of(context);
              CupertinoLocalizations.of(context);
              return const Scaffold(body: BackButton());
            },
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
