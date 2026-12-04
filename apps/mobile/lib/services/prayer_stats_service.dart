import 'package:flutter/foundation.dart';

import '../data/repositories.dart';

/// The most recently fetched "praying now" count, or null before the first
/// successful fetch. Drives the banner on the Pray screen.
///
/// A controller rather than per-widget state because the Pray tab is kept
/// alive, so refreshing is driven by the session lifecycle, not by mounting.
final ValueNotifier<int?> prayingNowController = ValueNotifier<int?>(null);

const Duration _prayingNowRefreshGap = Duration(minutes: 2);
DateTime? _lastPrayingNowRefresh;

/// Refetches the count and publishes it to [prayingNowController], at most
/// once every [_prayingNowRefreshGap]. A failed fetch keeps the last value.
Future<void> refreshPrayingNow() async {
  final now = DateTime.now();
  final last = _lastPrayingNowRefresh;
  if (last != null && now.difference(last) < _prayingNowRefreshGap) return;
  _lastPrayingNowRefresh = now;
  final count = await prayerContentRepository.prayingNow();
  if (count == null) return;
  prayingNowController.value = count;
}
