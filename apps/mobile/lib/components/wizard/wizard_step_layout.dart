import 'package:material_ui/material_ui.dart';

import '../../layouts/fill_viewport_scroll_view.dart';
import '../../layouts/page_scaffold.dart';
import '../../theme/app_spacing.dart';

/// The frame of a wizard step: its [content] at the top and its [actions]
/// pinned to the bottom of the screen, scrolling together when they don't fit.
///
/// [actions] gets the width available, for a [ButtonBarWrap] to decide whether
/// its buttons fit side by side.
class WizardStepLayout extends StatelessWidget {
  const WizardStepLayout({
    super.key,
    required this.content,
    required this.actions,
  });

  final List<Widget> content;
  final Widget Function(double maxWidth) actions;

  @override
  Widget build(BuildContext context) {
    return PageContainer(
      child: FillViewportScrollView(
        builder: (context, maxWidth) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...content,
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
            actions(maxWidth),
          ],
        ),
      ),
    );
  }
}
