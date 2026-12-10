import 'app_strings.dart';

/// Wording built from more than one translated message.
extension AppStringsExtras on AppStrings {
  /// Time spent praying: "45 min", "3 h 20 min", "2 h".
  String prayedTime(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return prayedMinutes(m);
    return m == 0 ? prayedHours(h) : prayedHoursMinutes(h, m);
  }

  /// The campaign page's "How it works" steps, in order.
  List<String> get landingHowSteps => [
    landingHowStep1,
    landingHowStep2,
    landingHowStep3,
    landingHowStep4,
  ];
}
