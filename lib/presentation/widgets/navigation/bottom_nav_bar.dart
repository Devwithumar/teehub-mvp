import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';

enum MainTab { home, browse, compare, saved, profile }

class TeeHubBottomNavBar extends StatelessWidget {
  final MainTab currentTab;
  final ValueChanged<MainTab> onTabSelected;

  const TeeHubBottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  int get _currentIndex => MainTab.values.indexOf(currentTab);

  void _onItemTapped(int index) {
    onTabSelected(MainTab.values[index]);
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: _onItemTapped,
      type: BottomNavigationBarType.fixed,
      backgroundColor: MidnightDriveColors.deepNavy,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: PremiumMinimalistColors.slateGray,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.directions_car_outlined),
          activeIcon: Icon(Icons.directions_car),
          label: 'Browse',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.compare_arrows_outlined),
          activeIcon: Icon(Icons.compare_arrows),
          label: 'Compare',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border),
          activeIcon: Icon(Icons.favorite),
          label: 'Saved',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}

