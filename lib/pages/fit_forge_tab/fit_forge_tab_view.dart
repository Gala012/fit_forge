import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../fit_forge_training/fit_forge_training_view.dart';
import '../fit_forge_exercises/fit_forge_exercises_view.dart';
import '../fit_forge_calendar/fit_forge_calendar_view.dart';
import '../fit_forge_settings/fit_forge_settings_view.dart';
import 'fit_forge_tab_logic.dart';
class FitForgeTabView extends GetView<FitForgeTabLogic> {
  const FitForgeTabView({super.key});
  @override
  Widget build(BuildContext context) {
    final pages = [
      const FitForgeTrainingView(),
      const FitForgeExercisesView(),
      const FitForgeCalendarView(),
      const FitForgeSettingsView(embeddedInTab: true),
    ];
    return Obx(
      () => Scaffold(
        backgroundColor: bgColor,
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }
  Widget _buildBottomNav() {
    final items = [
      _NavItem(icon: Icons.fitness_center, label: 'Training'),
      _NavItem(icon: Icons.directions_run, label: 'Exercises'),
      _NavItem(icon: Icons.calendar_month, label: 'Calendar'),
      _NavItem(icon: Icons.settings, label: 'Settings'),
    ];
    return Obx(
      () => Container(
        decoration: const BoxDecoration(
          color: cardColor,
          border: Border(top: BorderSide(color: Color(0xFF2A2A35), width: 1)),
        ),
        child: SafeArea(
          bottom: false,
          child: Container(
            height: 72.h,
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: List.generate(items.length, (i) {
                final selected = controller.currentIndex.value == i;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => controller.onTabTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          items[i].icon,
                          size: 22.w,
                          color: selected ? primaryColor : textSecondary,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          items[i].label,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: selected ? primaryColor : textSecondary,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
