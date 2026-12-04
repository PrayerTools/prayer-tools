import 'package:material_ui/material_ui.dart';

/// Raw colour values, taken from v3.prayer.tools' CSS.
///
/// Only `lib/theme/` reads these. Everything else reads colours through
/// `context.palette` (see [AppPalette]) so dark mode and campaign brand
/// colours apply everywhere.
class AppColors {
  const AppColors._();

  // Brand.
  static const brandOrange = Color(0xFFF58220);
  static const primaryLight = Color(0xFFC45100); // --pt-primary-light
  static const primaryDark = Color(0xFFD68146); // --pt-primary-dark
  static const navy = Color(0xFF202833); // header band, light-mode text
  static const navyDeep = Color(0xFF0D1620); // hero overlay

  // Light mode.
  static const cream = Color(0xFFFFFAF5); // page background
  static const white = Color(0xFFFFFFFF);
  static const creamMuted = Color(0xFFF7F0E8);
  static const creamElevated = Color(0xFFF1E8DF);
  static const orangeTint = Color(0xFFFFF0E3);
  static const lightBorder = Color(0xFFEEE5DC); // .feature-card border
  static const lightBorderAccented = Color(0xFFE8DED5);
  static const lightTextMuted = Color(0xFF57534E);
  static const lightTextDimmed = Color(0xFF79716B);

  // Dark mode (the `.dark` block).
  static const darkBg = Color(0xFF141C26);
  static const darkBgMuted = Color(0xFF202C3A);
  static const darkBgElevated = Color(0xFF263545);
  static const darkBgAccented = Color(0xFF34465A);
  static const darkText = Color(0xFFE2E8F0);
  static const darkTextHighlighted = Color(0xFFF8FAFC);
  static const darkTextMuted = Color(0xFFB8C5D4);
  static const darkTextDimmed = Color(0xFFA3B3C6);
  static const darkBorder = Color(0xFF405269);
  static const darkBorderMuted = Color(0xFF304155);
  static const darkOrangeTint = Color(0xFF3A2A1E);

  // Status.
  static const success = Color(0xFF2F6F5E);
  static const successDark = Color(0xFF6FB89F);
  static const warning = Color(0xFFF5A623);
  static const partial = Color(0xFFEACF73);
  static const danger = Color(0xFFC2410C);
  static const dangerDark = Color(0xFFF0997A);
  static const black = Color(0xFF000000);
}
