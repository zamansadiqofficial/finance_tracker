import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_pages.dart';
import '../app/theme/app_colors.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final currentIndex = switch (Get.currentRoute) {
      AppRoutes.transactions => 1,
      AppRoutes.insights => 2,
      _ => 0,
    };
    const destinations = [
      (label: 'Home', icon: Icons.home_outlined, route: AppRoutes.dashboard),
      (
        label: 'Activity',
        icon: Icons.receipt_long_outlined,
        route: AppRoutes.transactions,
      ),
      (
        label: 'Insights',
        icon: Icons.bar_chart_rounded,
        route: AppRoutes.insights,
      ),
    ];
    return NavigationBar(
      selectedIndex: currentIndex,
      backgroundColor: AppColors.white,
      indicatorColor: AppColors.mint,
      height: 70,
      onDestinationSelected: (index) {
        if (index != currentIndex) Get.offNamed(destinations[index].route);
      },
      destinations: [
        for (final destination in destinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            label: destination.label,
          ),
      ],
    );
  }
}
