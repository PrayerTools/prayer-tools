import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/buttons/action_button.dart';
import 'package:mobile_prayer_tools/components/cards/elevated_card.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';
import 'package:mobile_prayer_tools/theme/campaign_theme.dart';

/// Renders [child] in the app's light or dark theme, optionally under a
/// campaign brand colour.
Widget _harness(Widget child, {required bool dark, Color? brand}) {
  return MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(
      body: CampaignTheme(
        brand: brand,
        child: Center(child: child),
      ),
    ),
  );
}

const _brands = <String, Color?>{
  'orange': null,
  'red': Color(0xFFB91C1C),
  'green': Color(0xFF2F6F5E),
  'dark blue': Color(0xFF1E3A8A),
};

void main() {
  group('palette', () {
    test('light and dark backgrounds are the site\'s', () {
      expect(AppPalette.light.background, const Color(0xFFFFFAF5));
      expect(AppPalette.dark.background, const Color(0xFF141C26));
    });

    for (final dark in [false, true]) {
      for (final entry in _brands.entries) {
        final brand = entry.value;
        if (brand == null) continue;
        test(
          '${entry.key} brand reads on the ${dark ? 'dark' : 'light'} background',
          () {
            final base = dark ? AppPalette.dark : AppPalette.light;
            final p = base.withBrand(brand);
            expect(contrastRatio(p.primary, p.background), greaterThan(4.4));
            expect(contrastRatio(p.onPrimary, p.primary), greaterThan(3.0));
          },
        );
      }
    }
  });

  for (final dark in [false, true]) {
    for (final entry in _brands.entries) {
      testWidgets(
        'components render (${dark ? 'dark' : 'light'}, ${entry.key})',
        (tester) async {
          await tester.pumpWidget(
            _harness(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ActionButton(label: 'Pray', onPressed: () {}),
                  const ElevatedAppCard(child: Text('Card')),
                ],
              ),
              dark: dark,
              brand: entry.value,
            ),
          );
          expect(find.text('Pray'), findsOneWidget);
          expect(find.text('Card'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // The button is filled with the brand colour in force.
          final context = tester.element(find.text('Card'));
          final p = context.palette;
          expect(p.isDark, dark);
          if (entry.value != null) {
            final base = dark ? AppPalette.dark : AppPalette.light;
            expect(p.primary, base.withBrand(entry.value!).primary);
          }
        },
      );
    }
  }
}
