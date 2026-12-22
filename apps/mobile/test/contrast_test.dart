// Text and icons put on a colour must stay readable whatever the campaign's
// brand colour, in light and dark mode: WCAG AA, 4.5:1 for text (Flutter's
// textContrastGuideline, 3:1 for large text) and 3:1 for icons that are the
// only label of a control. Add a component here when it puts text or an icon
// on a coloured background.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/buttons/action_button.dart';
import 'package:mobile_prayer_tools/components/cards/reminder_card.dart';
import 'package:mobile_prayer_tools/components/misc/warning_banner.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';
import 'package:mobile_prayer_tools/theme/campaign_theme.dart';

/// Brand colours from across the range champions pick: dark, mid, pale.
const _brands = <String, Color?>{
  'app orange': null,
  'red': Color(0xFFB91C1C),
  'green': Color(0xFF2F6F5E),
  'dark blue': Color(0xFF1E3A8A),
  'navy': Color(0xFF0B1F3A),
  'teal': Color(0xFF14B8A6),
  'pale yellow': Color(0xFFFDE68A),
  'pink': Color(0xFFF9A8D4),
};

Widget _harness(Widget child, {required bool dark, Color? brand}) =>
    MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: AppStrings.localizationsDelegates,
      supportedLocales: AppStrings.supportedLocales,
      home: Scaffold(
        body: CampaignTheme(
          brand: brand,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );

/// The colour an [Icon] is drawn in, and the fill of the [Material] it sits on.
(Color, Color) _iconAndFill(WidgetTester tester, Finder icon) {
  final element = tester.element(icon);
  final color = tester.widget<Icon>(icon).color ?? IconTheme.of(element).color!;
  final fill = tester
      .widgetList<Material>(
        find.ancestor(of: icon, matching: find.byType(Material)),
      )
      .map((m) => m.color)
      .firstWhere((c) => c != null && c.a > 0)!;
  return (color, fill);
}

void main() {
  for (final dark in [false, true]) {
    for (final entry in _brands.entries) {
      final mode = dark ? 'dark' : 'light';
      testWidgets('text on colours meets WCAG AA ($mode, ${entry.key})', (
        tester,
      ) async {
        final guide = tester.ensureSemantics();
        await tester.pumpWidget(
          _harness(
            Column(
              spacing: 12,
              children: [
                for (final c in ActionButtonColor.values) ...[
                  ActionButton(
                    label: 'Pray ${c.name}',
                    color: c,
                    onPressed: () {},
                  ),
                  ActionButton(
                    label: 'Outlined ${c.name}',
                    color: c,
                    isOutlined: true,
                    onPressed: () {},
                  ),
                ],
                const ReminderCard(
                  campaignName: 'Pray for France',
                  time: '08:00',
                  daysSummary: 'Every day',
                  paused: false,
                ),
                WarningBanner(
                  icon: Icons.notifications_off,
                  message: 'Notifications are switched off',
                  actionLabel: 'Turn on',
                  onAction: () {},
                ),
              ],
            ),
            dark: dark,
            brand: entry.value,
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        guide.dispose();
      });

      testWidgets('the pause and play icons read on their button '
          '($mode, ${entry.key})', (tester) async {
        await tester.pumpWidget(
          _harness(
            Column(
              children: [
                for (final paused in [false, true])
                  ReminderCard(
                    time: '08:00',
                    daysSummary: 'Every day',
                    paused: paused,
                    brand: entry.value,
                    onPausedChanged: (_) {},
                  ),
              ],
            ),
            dark: dark,
          ),
        );
        for (final icon in [Icons.pause_rounded, Icons.play_arrow_rounded]) {
          final (color, fill) = _iconAndFill(tester, find.byIcon(icon));
          expect(
            contrastRatio(color, fill),
            greaterThanOrEqualTo(3.0),
            reason: '$icon is $color on $fill',
          );
        }
      });
    }
  }
}
