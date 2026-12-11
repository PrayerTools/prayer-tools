import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/misc/notice.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';

void main() {
  const p = AppPalette.light;
  final colours = {
    NoticeKind.info: p.chrome,
    NoticeKind.success: p.success,
    NoticeKind.warning: p.warning,
    NoticeKind.error: p.danger,
  };

  for (final MapEntry(key: kind, value: colour) in colours.entries) {
    testWidgets('a $kind notice is shown in its own colour', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showNotice(
                  ScaffoldMessenger.of(context),
                  'Hello',
                  kind: kind,
                  actionLabel: 'Open',
                  onAction: () {},
                ),
                child: const Text('show'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('show'));
      await tester.pump();
      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(bar.backgroundColor, colour);
      expect(find.text('Open'), findsOneWidget);
    });
  }

  test('the four kinds have four different colours', () {
    expect(colours.values.toSet(), hasLength(4));
  });
}
