import 'package:material_ui/material_ui.dart';

/// DOXA's type scale, set in the system font (San Francisco on iOS, Roboto on
/// Android) as v3.prayer.tools is.
///
/// No style carries a colour: text takes its colour from the theme (see
/// `AppTheme`), so it is right in light and dark mode. To colour a run of
/// text, `copyWith(color: context.palette.…)`.
class AppTypography {
  const AppTypography._();

  static const double fontScaleRatio = 1.25;
  static const double md = 17.0;
  static const double lg = md * fontScaleRatio;
  static const double xl = lg * fontScaleRatio;
  static const double xxl = xl * fontScaleRatio;
  static const double sm = md / fontScaleRatio;
  static const double xs = sm / fontScaleRatio;
  static const double xxs = xs / fontScaleRatio;

  /// Page titles. The site's headings are heavy with tight tracking.
  static const h1 = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: xxl,
    height: 1.1,
    letterSpacing: -0.8,
  );

  static const h2 = TextStyle(
    fontWeight: FontWeight.w700,
    fontSize: xl,
    height: 1.15,
    letterSpacing: -0.5,
  );

  static const titleMedium = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: lg,
    height: 1.25,
    letterSpacing: -0.2,
  );

  static const titleLarge = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: xl,
    height: 1.2,
    letterSpacing: -0.3,
  );

  static const bodyLarge = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: lg,
    height: 1.5,
  );

  static const bodyMedium = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: md,
    height: 1.5,
  );

  static const bodySmall = TextStyle(
    fontWeight: FontWeight.w400,
    fontSize: sm,
    height: 1.5,
  );

  /// The site's buttons: semibold, sentence case.
  static const button = TextStyle(fontWeight: FontWeight.w600, fontSize: md);

  static const caption = TextStyle(fontWeight: FontWeight.w400, fontSize: sm);

  /// Kept for DOXA's call sites; one face covers every language here.
  static TextStyle buttonFor(Locale locale) => button;

  static TextTheme textThemeFor(Locale locale) => const TextTheme(
    displayLarge: h1,
    displayMedium: h2,
    titleMedium: titleMedium,
    titleLarge: titleLarge,
    bodyLarge: bodyMedium,
    bodyMedium: bodySmall,
    labelLarge: button,
    labelSmall: caption,
  );
}
