import 'enum_preference.dart';

/// How Home lays out the campaigns a person follows.
enum HomeLayout {
  /// One large card in focus, the others peeking in at the sides.
  carousel,

  /// Two columns of small tiles, for seeing many campaigns at once.
  grid,
}

/// The layout last chosen on Home, kept on this phone.
final EnumPreference<HomeLayout> homeLayout = EnumPreference(
  'home_layout',
  HomeLayout.values,
  HomeLayout.carousel,
);
