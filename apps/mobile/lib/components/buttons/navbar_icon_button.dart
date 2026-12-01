import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';

class NavbarIconButton extends StatelessWidget {
  const NavbarIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: IconTheme.merge(
        data: IconThemeData(color: context.palette.text),
        child: icon,
      ),
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}
