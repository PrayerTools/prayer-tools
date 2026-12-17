import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/services/locale_controller.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/strings/composed_strings.dart';

void main() {
  test('every language formats its counted and filled-in messages', () {
    for (final locale in AppStrings.supportedLocales) {
      final l = lookupAppStrings(locale);
      for (final n in [0, 1, 2, 5, 21, 1500]) {
        for (final text in [
          l.nCampaigns(n),
          l.progressPeople(n, '$n'),
          l.prayingWithYou(n),
          l.prayersCount(n),
          l.removeCampaignPrayerTimes(n),
          l.nSelected(n),
          if (n > 0) l.startsIn(n),
          l.minutesLabel(n),
          l.signedUpSince(n, '6 Dec'),
          if (n > 0) l.campaignNotStarted('6 Dec', n),
          l.prayedTime(n),
        ]) {
          expect(text, isNotEmpty, reason: '$locale');
          expect(text, isNot(contains('{')), reason: '$locale: $text');
        }
      }
      for (final text in [
        l.emailCodeTooManyWait('42'),
        l.emailResendCodeIn('42'),
      ]) {
        expect(text, contains('42'), reason: '$locale');
      }
      expect(l.signUpToPray('Paris'), contains('Paris'), reason: '$locale');
      expect(l.monthlyOnDay(15), isNotEmpty);
      expect(
        l.monthlyOnWeekday('Sunday'),
        contains('Sunday'),
        reason: '$locale',
      );
    }
  });

  test('"tomorrow" stays its own wording where a language has one', () {
    final ru = lookupAppStrings(const Locale('ru'));
    expect(ru.startsIn(1), ru.startsTomorrow);
    expect(ru.startsIn(21), isNot(ru.startsTomorrow));
  });

  test('the language setting picks the app text, falling back to English', () {
    expect(uiLocaleFor('fr'), const Locale('fr'));
    expect(uiLocaleFor('zh-hans'), const Locale('zh'));
    expect(
      uiLocaleFor('zh-hant'),
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    );
    // Content-only languages (prayers in Swahili) keep English app text.
    expect(uiLocaleFor('sw'), const Locale('en'));
    expect(AppStrings.supportedLocales, hasLength(26));
  });

  test('the language setting offers every language the app is in', () {
    expect({
      for (final language in appLanguages) uiLocaleFor(language.code),
    }, AppStrings.supportedLocales.toSet());
  });
}
