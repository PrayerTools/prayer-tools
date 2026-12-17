import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/app_state.dart';
import 'app_log.dart';

/// How many Amens, across every campaign, before the person is asked for a
/// review. A campaign can be shorter than that, so its end asks too.
const int reviewAfterAmens = 10;

const _askedKey = 'review_asked';

/// Asks for an app store review once: at the end of a campaign or after the
/// 10th Amen, whichever comes first. The popup is Apple's or Google's own,
/// which decide whether it really shows and limit how often.
Future<void> maybeAskForReview({bool campaignEnded = false}) async {
  final prefs = SharedPreferencesAsync();
  if (await prefs.getBool(_askedKey) ?? false) return;
  if (!campaignEnded && await app.prayer.totalAmens() < reviewAfterAmens) {
    return;
  }
  try {
    final review = InAppReview.instance;
    if (!await review.isAvailable()) return;
    await prefs.setBool(_askedKey, true);
    await review.requestReview();
  } catch (e, s) {
    reportError(e, s, reason: 'review popup failed');
  }
}
