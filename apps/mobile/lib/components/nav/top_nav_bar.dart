import 'package:material_ui/material_ui.dart';

import '../../build_env.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import '../misc/app_icon.dart';
import '../misc/splash_transition.dart';
import 'back_triangle_button.dart';
import 'nav_bar_title.dart';

class TopNavBar extends StatelessWidget implements PreferredSizeWidget {
  /// Needs a [context] so the bar can be as tall as its wrapped title — see
  /// [NavBarTitle.preferredSizeFor].
  factory TopNavBar({
    Key? key,
    required BuildContext context,
    String? title,
    VoidCallback? onSettings,
    VoidCallback? onFeedback,
    VoidCallback? onBack,
    VoidCallback? onDebug,
    VoidCallback? onGallery,
    Widget? trailing,
    bool settingsBadge = false,
  }) => TopNavBar._(
    key: key,
    title: title,
    onSettings: onSettings,
    onFeedback: onFeedback,
    settingsBadge: settingsBadge,
    onBack: onBack,
    onDebug: onDebug,
    onGallery: onGallery,
    trailing: trailing,
    preferredSize: NavBarTitle.preferredSizeFor(
      context,
      title: title,
      hasLeading: _hasLeading(onBack: onBack, onDebug: onDebug),
      actionCount: _actionCount(
        onSettings: onSettings,
        onFeedback: onFeedback,
        trailing: trailing,
      ),
    ),
  );

  const TopNavBar._({
    super.key,
    required this.title,
    required this.onSettings,
    required this.onFeedback,
    required this.settingsBadge,
    required this.onBack,
    required this.onDebug,
    required this.onGallery,
    required this.trailing,
    required this.preferredSize,
  });

  final String? title;
  final VoidCallback? onSettings;

  /// Opens the feedback sheet. Its button sits just before the settings cog.
  final VoidCallback? onFeedback;

  /// Dots the settings cog when something inside it needs attention —
  /// reminders that can't fire as set. The Reminders tab carried this dot
  /// before Reminders moved into Settings.
  final bool settingsBadge;
  final VoidCallback? onBack;
  final VoidCallback? onDebug;

  /// Opens the component gallery. Shown beside Debug, in debug builds only.
  final VoidCallback? onGallery;

  /// An extra action ahead of the settings cog — the Pray tab's campaign
  /// avatar. Null everywhere else, so no other screen pays for the slot.
  final Widget? trailing;

  @override
  final Size preferredSize;

  /// Kept in step with the [leading] built below. Debug sits in the leading
  /// slot (the corner opposite settings), so it counts the same as a back
  /// button for the title's sizing.
  static bool _hasLeading({VoidCallback? onBack, VoidCallback? onDebug}) =>
      onBack != null || (showDevTools && onDebug != null);

  /// Kept in step with the [actions] built below.
  static int _actionCount({
    VoidCallback? onSettings,
    VoidCallback? onFeedback,
    Widget? trailing,
  }) =>
      (trailing != null ? 1 : 0) +
      (onFeedback != null ? 1 : 0) +
      (onSettings != null ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    return AppBar(
      // Must match preferredSize, or the Scaffold and the AppBar disagree on
      // how tall the bar is and the title clips.
      toolbarHeight: preferredSize.height,
      // The bar draws nothing different when content scrolls under it (the
      // theme's scrolledUnderElevation is 0), but by default it still listens
      // to every scroll below it and rebuilds — title and all — each time the
      // content leaves or reaches its top, over and over in an iOS bounce.
      notificationPredicate: (_) => false,
      leading: _buildLeading(context),
      // Room for both dev buttons side by side.
      leadingWidth: onBack == null && showDevTools && onGallery != null
          ? 96
          : null,
      centerTitle: true,
      title: title != null
          ? NavBarTitle(
              title!,
              color: context.palette.onChrome,
              width: NavBarTitle.widthFor(
                context,
                hasLeading: _hasLeading(onBack: onBack, onDebug: onDebug),
                actionCount: _actionCount(
                  onSettings: onSettings,
                  onFeedback: onFeedback,
                  trailing: trailing,
                ),
              ),
            )
          // Where the launch splash shrinks into.
          : SplashTarget(
              child: Image.asset(
                // The site's logo has dark lettering; the bar is navy in both
                // modes, so it always takes the light-lettered version.
                'assets/images/prayer-tools-logo-dark.png',
                height: AppTypography.xl,
                fit: BoxFit.contain,
                semanticLabel: l10n.appName,
              ),
            ),
      actions: [
        ?trailing,
        if (onFeedback != null)
          IconButton(
            icon: AppIcon(AppIconName.chat, color: context.palette.onChrome),
            tooltip: l10n.feedback,
            onPressed: onFeedback,
          ),
        if (onSettings != null)
          IconButton(
            icon: Badge(
              isLabelVisible: settingsBadge,
              backgroundColor: context.palette.warning,
              child: AppIcon(AppIconName.gear, color: context.palette.onChrome),
            ),
            tooltip: l10n.settings,
            onPressed: onSettings,
          ),
      ],
      backgroundColor: context.palette.chrome,
    );
  }

  /// A back button when there is one to show, otherwise the dev-only Debug
  /// button — parked in the corner opposite settings so the actions side is
  /// left to the screen's own controls. showDevTools is a compile-time constant,
  /// so the tree-shaker drops it entirely from production builds.
  Widget? _buildLeading(BuildContext context) {
    if (onBack != null) {
      return BackTriangleButton(
        color: context.palette.onChrome,
        onPressed: onBack,
      );
    }
    if (showDevTools && (onDebug != null || onGallery != null)) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onDebug != null)
            IconButton(
              icon: Icon(
                Icons.bug_report_outlined,
                color: context.palette.onChrome,
              ),
              tooltip: 'Debug',
              onPressed: onDebug,
            ),
          if (onGallery != null)
            IconButton(
              icon: Icon(
                Icons.palette_outlined,
                color: context.palette.onChrome,
              ),
              tooltip: 'Gallery',
              onPressed: onGallery,
            ),
        ],
      );
    }
    return null;
  }
}
