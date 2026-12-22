import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_log.dart';

/// How many Amens, across every campaign, before the person is asked for a
/// review. A campaign can be shorter than that, so its end asks too.
const int reviewAfterAmens = 3;

const _askedKey = 'review_asked';

/// Asks for an app store review once: at the end of a campaign or once the
/// person has said [reviewAfterAmens] [amens], whichever comes first. The
/// popup is Apple's or Google's own, which decide whether it really shows
/// and limit how often. Returns whether it asked.
Future<bool> maybeAskForReview({
  int amens = 0,
  bool campaignEnded = false,
}) async {
  if (!campaignEnded && amens < reviewAfterAmens) return false;
  if (await reviewAsked()) return false;
  try {
    return await askForReview();
  } catch (e, s) {
    reportError(e, s, reason: 'review popup failed');
    return false;
  }
}

/// Whether this phone has asked for its one review.
Future<bool> reviewAsked() async =>
    await SharedPreferencesAsync().getBool(_askedKey) ?? false;

/// Forgets that this phone asked, so [maybeAskForReview] can ask again (the
/// Debug screen).
Future<void> clearReviewAsked() => SharedPreferencesAsync().remove(_askedKey);

/// Asks now, whatever was asked before, and records it. Returns false when
/// the phone has no review popup, and throws when asking fails.
Future<bool> askForReview() async {
  final review = InAppReview.instance;
  if (!await review.isAvailable()) return false;
  await review.requestReview();
  await SharedPreferencesAsync().setBool(_askedKey, true);
  return true;
}
