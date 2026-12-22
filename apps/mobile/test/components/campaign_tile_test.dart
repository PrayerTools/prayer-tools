import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/cards/campaign_card_state.dart';
import 'package:mobile_prayer_tools/components/cards/campaign_tile.dart';
import 'package:mobile_prayer_tools/components/misc/campaign_image.dart';
import 'package:mobile_prayer_tools/services/locale_controller.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';

Widget _row(List<Widget> tiles, {double textScale = 1}) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: appLocales,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          width: 360,
          // As Home's grid lays a row out: each row as tall as its tallest
          // tile.
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [for (final t in tiles) Expanded(child: t)],
            ),
          ),
        ),
      ),
    ),
  ),
);

CampaignTile _tile(
  String name, {
  String? closed,
  String? starts,
  bool prayed = false,
  VoidCallback? onPray,
  VoidCallback? onDetails,
  VoidCallback? onRemove,
}) => CampaignTile(
  look: CampaignLook(name: name, brandColor: const Color(0xFF2F6F5E)),
  imageSize: 150,
  prayedToday: prayed,
  state: CampaignCardState(
    closedLabel: closed,
    startsLabel: starts,
    onPray: onPray,
    onDetails: onDetails ?? () {},
    onShare: () {},
    onRemove: onRemove,
  ),
);

void main() {
  testWidgets('a row of tiles lays out at a large font size', (tester) async {
    await tester.pumpWidget(
      _row([
        _tile(
          'Pray for the unreached peoples of the Arabian Peninsula',
          prayed: true,
        ),
        _tile('Ramadan', closed: 'Ended'),
      ], textScale: 2),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Ended'), findsOneWidget);
  });

  testWidgets('tapping a tile prays, or opens details when it cannot', (
    tester,
  ) async {
    final taps = <String>[];
    await tester.pumpWidget(
      _row([
        _tile('Open', onPray: () => taps.add('pray open')),
        _tile(
          'Later',
          starts: 'Starts in 5 days',
          onPray: () => taps.add('pray later'),
          onDetails: () => taps.add('details later'),
        ),
      ]),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.tap(find.text('Later'));
    expect(taps, ['pray open', 'details later']);
  });

  testWidgets('the menu offers Remove only on a closed campaign', (
    tester,
  ) async {
    var removed = false;
    await tester.pumpWidget(
      _row([
        _tile('Ramadan', closed: 'Ended', onRemove: () => removed = true),
        _tile('Open', onPray: () {}, onRemove: () {}),
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_horiz).last);
    await tester.pumpAndSettle();
    expect(find.text('Remove'), findsNothing);
    expect(find.text('Pray'), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_horiz).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(removed, isTrue);
  });
}
