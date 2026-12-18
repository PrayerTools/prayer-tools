import 'app_strings.dart';

/// [label] marked as one that has to be filled in.
String requiredLabel(String label) => '$label *';

/// Wording built from more than one translated message.
extension AppStringsExtras on AppStrings {
  /// The name field's label wherever a name may be left out.
  String get firstNameOptional => '$signupFirstName ($optionalHint)';

  /// A length of time: "45 min", "3 h 20 min", "2 h".
  String prayedTime(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return prayedMinutes(m);
    return m == 0 ? prayedHours(h) : prayedHoursMinutes(h, m);
  }

  /// Why a code was refused as one too many, with how long to wait when the
  /// server said.
  String tooManyCodes(Duration? wait) => wait == null
      ? emailCodeTooMany
      : emailCodeTooManyWait(prayedTime((wait.inSeconds / 60).ceil()));

  /// The upcoming campaign's countdown: "Starts tomorrow", "Starts in 5
  /// days". Tomorrow is a message of its own: Flutter's plurals can't tell
  /// "exactly 1" from a language's "one" form, which in Russian also covers
  /// 21.
  String startsIn(int days) => days == 1 ? startsTomorrow : startsInDays(days);

  /// When a campaign that hasn't started does, on [date], [days] from now.
  String campaignNotStarted(String date, int days) => days == 1
      ? campaignNotStartedTomorrow(date)
      : campaignNotStartedBody(date, days);

  /// The campaign page's "How it works" steps, in order.
  List<String> get landingHowSteps => [
    landingHowStep1,
    landingHowStep2,
    landingHowStep3,
    landingHowStep4,
  ];
}
