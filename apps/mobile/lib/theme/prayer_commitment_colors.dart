import 'package:material_ui/material_ui.dart';

import '../models/prayer_commitment.dart';
import 'app_palette.dart';

/// The colour each prayer-commitment level is drawn in.
///
/// Kept here rather than on the model so the domain stays free of painting.
extension PrayerCommitmentColor on PrayerCommitmentLevel {
  Color colorIn(AppPalette p) => switch (this) {
    PrayerCommitmentLevel.met => p.success,
    PrayerCommitmentLevel.some => p.partial,
    PrayerCommitmentLevel.none => p.danger,
  };
}
