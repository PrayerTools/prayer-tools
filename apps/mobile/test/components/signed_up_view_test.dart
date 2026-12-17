import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/signup/signed_up_sheet.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/services/reminders_notifications.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

PrayerTime _time(
  String id, {
  String time = '07:00',
  List<String>? dates,
  bool remind = true,
}) => PrayerTime(
  id: id,
  campaignKey: 'demo~demo',
  kind: dates == null ? 'recurring' : 'dates',
  frequency: dates == null ? 'daily' : null,
  dates: dates ?? const [],
  time: time,
  timezone: 'America/New_York',
  durationMin: 15,
  remind: remind,
);

Future<void> _show(
  WidgetTester tester,
  List<PrayerTime> times, {
  VoidCallback? onDone,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: AppStrings.localizationsDelegates,
    supportedLocales: AppStrings.supportedLocales,
    home: Scaffold(
      body: SignedUpView(
        campaignName: 'Demo',
        times: times,
        onDone: onDone ?? () {},
      ),
    ),
  ),
);

void main() {
  setUpAll(tz_data.initializeTimeZones);
  tearDown(() => notificationsBlocked.value = false);

  final label = find.text('Add to calendar');
  final icon = find.byTooltip('Add to calendar');
  final hint = find.textContaining('open it in Prayer times');

  testWidgets('one time has one labelled calendar button', (tester) async {
    var done = false;
    await _show(tester, [_time('a')], onDone: () => done = true);
    expect(find.text("You're signed up"), findsOneWidget);
    expect(label, findsOneWidget);
    expect(icon, findsNothing);
    expect(hint, findsNothing);
    await tester.tap(find.text('Done'));
    expect(done, isTrue);
  });

  testWidgets('several times have a calendar button each', (tester) async {
    await _show(tester, [_time('a'), _time('b', time: '19:00')]);
    expect(icon, findsNWidgets(2));
    expect(label, findsNothing);
  });

  testWidgets('several chosen dates point to Prayer times', (tester) async {
    await _show(tester, [
      _time(
        'a',
        dates: ['2027-01-02T12:00:00.000Z', '2027-01-03T12:00:00.000Z'],
      ),
    ]);
    expect(label, findsNothing);
    expect(icon, findsNothing);
    expect(hint, findsOneWidget);
  });

  testWidgets('a single chosen date can be added', (tester) async {
    await _show(tester, [
      _time('a', dates: ['2027-01-02T12:00:00.000Z']),
    ]);
    expect(label, findsOneWidget);
    expect(hint, findsNothing);
  });

  testWidgets('says when the reminders asked for are blocked', (tester) async {
    notificationsBlocked.value = true;
    final warning = find.textContaining('Notifications are turned off');
    await _show(tester, [_time('a')]);
    expect(warning, findsOneWidget);
    await _show(tester, [_time('a', remind: false)]);
    expect(warning, findsNothing);
  });
}
