import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/cards/campaign_list_card.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';
import 'package:mobile_prayer_tools/services/locale_controller.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';

Future<void> _pump(
  WidgetTester tester, {
  String goal = 'people',
  bool showPeopleCount = true,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: appLocales,
    home: Scaffold(
      body: CampaignListCard(
        onDetails: () {},
        campaign: Campaign.fromView({
          'site': {
            'slug': 'site',
            'name': 'Site',
            'settings': {'showPeopleCount': showPeopleCount},
            'campaign': {'slug': 'c', 'state': 'active', 'goal': goal},
          },
          'page': {
            'kind': 'landing',
            'progress': {
              'goal': goal,
              'people': 37,
              'value': goal == 'people' ? 37 : 42,
              'target': goal == 'people' ? 100 : null,
              'percent': goal == 'people' ? 37 : 42,
            },
          },
        }),
      ),
    ),
  ),
);

void main() {
  testWidgets('a people goal is worded as on the website', (tester) async {
    await _pump(tester);
    final line = find.text('37 of 100 people committed to pray');
    expect(line, findsOneWidget);
    expect(
      tester.widget<Text>(line).style?.color,
      tester.element(line).palette.secondary,
      reason: "the campaign's colour, as the card's date line",
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('a hidden people count takes its bar with it', (tester) async {
    await _pump(tester, showPeopleCount: false);
    expect(find.textContaining('37'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('another goal stays when the people count is hidden', (
    tester,
  ) async {
    await _pump(tester, goal: 'coverage', showPeopleCount: false);
    expect(find.text('42% of the time covered in prayer'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.textContaining('37'), findsNothing);
  });
}
