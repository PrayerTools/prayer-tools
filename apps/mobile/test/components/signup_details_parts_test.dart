import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/account/signed_in_pill.dart';
import 'package:mobile_prayer_tools/components/signup/schedule_summary.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_theme.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

Future<void> _show(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: AppStrings.localizationsDelegates,
    supportedLocales: AppStrings.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

PrayerTime _dates(List<String> dates) => PrayerTime(
  id: 'a',
  campaignKey: 'demo',
  kind: 'dates',
  frequency: null,
  dates: dates,
  time: '07:00',
  timezone: 'America/New_York',
  durationMin: 15,
);

void main() {
  setUpAll(tz_data.initializeTimeZones);

  testWidgets('a daily time reads as one line, with its length', (
    tester,
  ) async {
    await _show(
      tester,
      const ScheduleSummary(
        times: [
          PrayerTime(
            id: 'a',
            campaignKey: 'demo',
            time: '07:00',
            timezone: 'America/New_York',
            durationMin: 15,
          ),
        ],
      ),
    );
    expect(find.text('Your prayer schedule'), findsOneWidget);
    expect(find.textContaining('7:00 AM · 15'), findsOneWidget);
    expect(find.textContaining('America/New York'), findsOneWidget);
  });

  testWidgets('chosen dates are listed in order, in their time zone', (
    tester,
  ) async {
    await _show(
      tester,
      ScheduleSummary(
        times: [
          _dates(['2027-01-03T12:00:00.000Z', '2027-01-02T12:15:00.000Z']),
        ],
      ),
    );
    final first = find.textContaining('Jan 2, 2027 · 7:15 AM');
    final second = find.textContaining('Jan 3, 2027 · 7:00 AM');
    expect(tester.getTopLeft(first).dy, lessThan(tester.getTopLeft(second).dy));
  });

  testWidgets('a hundred dates scroll inside the panel', (tester) async {
    final start = DateTime.utc(2027);
    await _show(
      tester,
      ScheduleSummary(
        times: [
          _dates([
            for (var i = 0; i < 100; i++)
              start.add(Duration(hours: i)).toIso8601String(),
          ]),
        ],
      ),
    );
    expect(tester.getSize(find.byType(ScheduleSummary)).height, lessThan(320));
  });

  testWidgets('a long address wraps in the pill', (tester) async {
    await _show(
      tester,
      SizedBox(
        width: 240,
        child: SignedInPill(email: '${'long' * 20}@example.com'),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Signed in as'), findsOneWidget);
  });
}
