import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';

/// The page background behind the app shell: v3.prayer.tools' flat cream in
/// light mode and navy in dark mode. (DOXA drew a pattern here.)
class BackgroundImageContainer extends StatelessWidget {
  const BackgroundImageContainer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.palette.background, child: child);
}
