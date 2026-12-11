import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../feedback/feedback_sheet.dart';
import '../misc/app_icon.dart';
import 'back_triangle_button.dart';
import 'nav_bar_title.dart';

class DetailsNavBar extends StatelessWidget implements PreferredSizeWidget {
  /// Needs a [context] so the bar can be as tall as its wrapped title — see
  /// [NavBarTitle.preferredSizeFor].
  factory DetailsNavBar({
    Key? key,
    required BuildContext context,
    String title = 'Prayer.Tools',
    VoidCallback? onBack,
    bool showFeedback = true,
  }) => DetailsNavBar._(
    key: key,
    title: title,
    onBack: onBack,
    showFeedback: showFeedback,
    preferredSize: NavBarTitle.preferredSizeFor(
      context,
      title: title,
      hasLeading: onBack != null,
      actionCount: showFeedback ? 1 : 0,
    ),
  );

  const DetailsNavBar._({
    super.key,
    required this.title,
    required this.onBack,
    required this.showFeedback,
    required this.preferredSize,
  });

  final String title;
  final VoidCallback? onBack;

  /// Shows the feedback button on the right, as the main app bar does, so
  /// feedback can be sent from any screen. It opens the sheet itself, with the
  /// route the person is on.
  final bool showFeedback;

  @override
  final Size preferredSize;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      // Must match preferredSize, or the Scaffold and the AppBar disagree on
      // how tall the bar is and the title clips.
      toolbarHeight: preferredSize.height,
      // The bar draws nothing different when content scrolls under it (the
      // theme's scrolledUnderElevation is 0), but by default it still listens
      // to every scroll below it and rebuilds — title and all — each time the
      // content leaves or reaches its top, over and over in an iOS bounce.
      notificationPredicate: (_) => false,
      leading: onBack != null
          ? BackTriangleButton(color: context.palette.text, onPressed: onBack)
          : null,
      centerTitle: true,
      title: NavBarTitle(
        title,
        color: context.palette.text,
        width: NavBarTitle.widthFor(
          context,
          hasLeading: onBack != null,
          actionCount: showFeedback ? 1 : 0,
        ),
      ),
      actions: [
        if (showFeedback)
          IconButton(
            icon: AppIcon(AppIconName.chat, color: context.palette.text),
            tooltip: AppStrings.of(context).feedback,
            onPressed: () => showFeedbackSheet(
              context,
              screen: GoRouter.maybeOf(context)?.state.uri.path,
            ),
          ),
      ],
      backgroundColor: context.palette.surface,
    );
  }
}
