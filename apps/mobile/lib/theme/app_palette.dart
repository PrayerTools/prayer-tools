import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Every colour the app draws with, for one brightness and one brand colour.
///
/// Read it with `context.palette`. Light and dark values come from
/// v3.prayer.tools; [primary] and the colours derived from it are replaced by
/// a campaign's brand colour inside a `CampaignTheme`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceElevated,
    required this.chrome,
    required this.onChrome,
    required this.primary,
    required this.onPrimary,
    required this.primaryTint,
    required this.secondary,
    required this.onSecondary,
    required this.text,
    required this.textHighlighted,
    required this.textMuted,
    required this.textDimmed,
    required this.border,
    required this.borderMuted,
    required this.success,
    required this.warning,
    required this.partial,
    required this.danger,
  });

  final Brightness brightness;

  /// The page behind everything.
  final Color background;

  /// Cards, sheets and modals.
  final Color surface;

  /// Quieter panels inside a page.
  final Color surfaceMuted;

  /// Raised or pressed panels.
  final Color surfaceElevated;

  /// The navy header and bottom bar band.
  final Color chrome;
  final Color onChrome;

  /// The brand colour: buttons, icons, selection. A campaign overrides it.
  final Color primary;
  final Color onPrimary;

  /// A wash of [primary] for highlighted panels.
  final Color primaryTint;

  /// The accent for links, selected pills and toggles. Follows [primary].
  final Color secondary;
  final Color onSecondary;

  final Color text;
  final Color textHighlighted;
  final Color textMuted;
  final Color textDimmed;

  final Color border;
  final Color borderMuted;

  final Color success;
  final Color warning;
  final Color partial;
  final Color danger;

  /// Text and icons drawn over photos and the hero overlay, in both modes.
  Color get white => AppColors.white;

  /// Shadows and image scrims, in both modes.
  Color get black => AppColors.black;

  /// The site's soft warm card shadow; none in dark mode.
  Color get cardShadow =>
      isDark ? const Color(0x00000000) : const Color(0x0F50321A);

  bool get isDark => brightness == Brightness.dark;

  static const light = AppPalette(
    brightness: Brightness.light,
    background: AppColors.cream,
    surface: AppColors.white,
    surfaceMuted: AppColors.creamMuted,
    surfaceElevated: AppColors.creamElevated,
    chrome: AppColors.navy,
    onChrome: AppColors.white,
    primary: AppColors.primaryLight,
    onPrimary: AppColors.white,
    primaryTint: AppColors.orangeTint,
    secondary: AppColors.primaryLight,
    onSecondary: AppColors.white,
    text: AppColors.navy,
    textHighlighted: AppColors.navyDeep,
    textMuted: AppColors.lightTextMuted,
    textDimmed: AppColors.lightTextDimmed,
    border: AppColors.lightBorder,
    borderMuted: AppColors.lightBorderAccented,
    success: AppColors.success,
    warning: AppColors.warning,
    partial: AppColors.partial,
    danger: AppColors.danger,
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: AppColors.darkBg,
    surface: AppColors.darkBgMuted,
    surfaceMuted: AppColors.darkBgElevated,
    surfaceElevated: AppColors.darkBgAccented,
    chrome: AppColors.navyDeep,
    onChrome: AppColors.darkTextHighlighted,
    primary: AppColors.primaryDark,
    onPrimary: AppColors.darkBg,
    primaryTint: AppColors.darkOrangeTint,
    secondary: AppColors.primaryDark,
    onSecondary: AppColors.darkBg,
    text: AppColors.darkText,
    textHighlighted: AppColors.darkTextHighlighted,
    textMuted: AppColors.darkTextMuted,
    textDimmed: AppColors.darkTextDimmed,
    border: AppColors.darkBorder,
    borderMuted: AppColors.darkBorderMuted,
    success: AppColors.successDark,
    warning: AppColors.warning,
    partial: AppColors.partial,
    danger: AppColors.dangerDark,
  );

  static AppPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// This palette with [brand] as the primary colour, adjusted until it reads
  /// against this palette's background and its cards (WCAG AA, 4.5:1): in
  /// dark mode cards are lighter than the page, so brand text on a card
  /// needs more.
  AppPalette withBrand(Color brand) {
    final primary = readableOn(readableOn(brand, background), surface);
    final on = onColorFor(primary);
    return copyWith(
      primary: primary,
      onPrimary: on,
      secondary: primary,
      onSecondary: on,
      primaryTint: Color.alphaBlend(
        primary.withValues(alpha: isDark ? 0.18 : 0.10),
        background,
      ),
    );
  }

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceElevated,
    Color? chrome,
    Color? onChrome,
    Color? primary,
    Color? onPrimary,
    Color? primaryTint,
    Color? secondary,
    Color? onSecondary,
    Color? text,
    Color? textHighlighted,
    Color? textMuted,
    Color? textDimmed,
    Color? border,
    Color? borderMuted,
    Color? success,
    Color? warning,
    Color? partial,
    Color? danger,
  }) => AppPalette(
    brightness: brightness,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    surfaceElevated: surfaceElevated ?? this.surfaceElevated,
    chrome: chrome ?? this.chrome,
    onChrome: onChrome ?? this.onChrome,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryTint: primaryTint ?? this.primaryTint,
    secondary: secondary ?? this.secondary,
    onSecondary: onSecondary ?? this.onSecondary,
    text: text ?? this.text,
    textHighlighted: textHighlighted ?? this.textHighlighted,
    textMuted: textMuted ?? this.textMuted,
    textDimmed: textDimmed ?? this.textDimmed,
    border: border ?? this.border,
    borderMuted: borderMuted ?? this.borderMuted,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    partial: partial ?? this.partial,
    danger: danger ?? this.danger,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      surfaceElevated: l(surfaceElevated, other.surfaceElevated),
      chrome: l(chrome, other.chrome),
      onChrome: l(onChrome, other.onChrome),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      primaryTint: l(primaryTint, other.primaryTint),
      secondary: l(secondary, other.secondary),
      onSecondary: l(onSecondary, other.onSecondary),
      text: l(text, other.text),
      textHighlighted: l(textHighlighted, other.textHighlighted),
      textMuted: l(textMuted, other.textMuted),
      textDimmed: l(textDimmed, other.textDimmed),
      border: l(border, other.border),
      borderMuted: l(borderMuted, other.borderMuted),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      partial: l(partial, other.partial),
      danger: l(danger, other.danger),
    );
  }
}

/// WCAG contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// [color], darkened (on a light [background]) or lightened (on a dark one)
/// in small steps until it reaches [minContrast] against [background].
Color readableOn(Color color, Color background, {double minContrast = 4.5}) {
  final darkBg = background.computeLuminance() < 0.5;
  var hsl = HSLColor.fromColor(color);
  for (var i = 0; i < 40; i++) {
    if (contrastRatio(hsl.toColor(), background) >= minContrast) break;
    final lightness = darkBg ? hsl.lightness + 0.02 : hsl.lightness - 0.02;
    hsl = hsl.withLightness(lightness.clamp(0.0, 1.0));
  }
  return hsl.toColor();
}

/// White or near-black, whichever reads better on [color].
Color onColorFor(Color color) =>
    contrastRatio(AppColors.white, color) >=
        contrastRatio(AppColors.darkBg, color)
    ? AppColors.white
    : AppColors.darkBg;

extension AppPaletteContext on BuildContext {
  /// The palette in force here — light or dark, with any campaign brand.
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
