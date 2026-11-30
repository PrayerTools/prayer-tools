import 'package:mobile_prayer_tools/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../misc/app_icon.dart';

class BottomNavItemData {
  const BottomNavItemData({
    required this.icon,
    required this.label,
    AppIconName? selectedIcon,
    this.showBadge = false,
  }) : selectedIcon = selectedIcon ?? icon;

  final AppIconName icon;
  final AppIconName selectedIcon;
  final String label;

  /// When true, a small "needs attention" dot is overlaid on the icon.
  final bool showBadge;
}

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<BottomNavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final selectedColor = p.onChrome;
    final unselectedColor = p.onChrome.withValues(alpha: 0.6);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: onTap,
        items: [
          for (var i = 0; i < items.length; i++)
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: items[i].showBadge,
                backgroundColor: context.palette.warning,
                child: AppIcon(
                  i == currentIndex ? items[i].selectedIcon : items[i].icon,
                  color: i == currentIndex ? selectedColor : unselectedColor,
                ),
              ),
              label: items[i].label,
            ),
        ],
        backgroundColor: p.chrome,
        selectedItemColor: selectedColor,
        unselectedItemColor: unselectedColor,
        selectedLabelStyle: AppTypography.caption.copyWith(
          fontSize: AppTypography.xs,
        ),
        unselectedLabelStyle: AppTypography.caption.copyWith(
          fontSize: AppTypography.xs,
        ),
      ),
    );
  }
}
