import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'fit_forge_plan_intro_logic.dart';
class FitForgePlanIntroView extends GetView<FitForgePlanIntroLogic> {
  const FitForgePlanIntroView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          _buildContent(),
          _buildBottomBar(),
          Obx(() => controller.isVersionSheetOpen.value
              ? _buildVersionSheet()
              : const SizedBox.shrink()),
        ],
      ),
    );
  }
  Widget _buildContent() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 220.h,
          pinned: true,
          backgroundColor: cardColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: textPrimary),
            onPressed: Get.back,
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [primaryColor.withValues(alpha: 0.3), bgColor],
                ),
              ),
              child: Center(
                child: Icon(Icons.fitness_center,
                    size: 80.w,
                    color: primaryColor.withValues(alpha: 0.4)),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Obx(() {
            final p = controller.plan.value;
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (p == null) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 120.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      style: TextStyle(
                          color: textPrimary,
                          fontSize: 26.sp,
                          fontWeight: FontWeight.w800)),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      _chip(_toTitle(p.difficulty), primaryColor),
                      SizedBox(width: 8.w),
                      _chip(_goalLabel(p.goal), secondaryColor),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  if (p.introduction != null) ...[
                    Text(p.introduction!,
                        style: TextStyle(
                            color: textSecondary, fontSize: 14.sp, height: 1.6)),
                    SizedBox(height: 20.h),
                  ],
                  if (controller.versions.isNotEmpty) ...[
                    Text('Version Differences',
                        style: TextStyle(
                            color: textPrimary,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 12.h),
                    ...controller.versions.map((v) => Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(fontSize: 14.sp, height: 1.5),
                              children: [
                                TextSpan(
                                    text: '${v.versionName}: ',
                                    style: const TextStyle(
                                        color: textPrimary,
                                        fontWeight: FontWeight.w700)),
                                TextSpan(
                                    text: v.description ?? '',
                                    style:
                                        const TextStyle(color: textSecondary)),
                              ],
                            ),
                          ),
                        )),
                    SizedBox(height: 16.h),
                    _buildVersionNavIndicator(),
                  ],
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
  Widget _chip(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.w),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11.sp, fontWeight: FontWeight.w600)),
    );
  }
  Widget _buildVersionNavIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(8.w),
      ),
      child: Obx(() => Row(
            mainAxisSize: MainAxisSize.min,
            children: controller.versions
                .asMap()
                .entries
                .expand((e) => [
                      Text(e.value.versionName,
                          style: TextStyle(
                              color: e.key == 0 ? textPrimary : textSecondary,
                              fontSize: 12.sp,
                              fontWeight: e.key == 0
                                  ? FontWeight.w600
                                  : FontWeight.w400)),
                      if (e.key < controller.versions.length - 1)
                        Icon(Icons.chevron_right,
                            color: textSecondary, size: 16.w),
                    ])
                .toList(),
          )),
    );
  }
  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 32.h),
        decoration: const BoxDecoration(
          color: cardColor,
          border: Border(top: BorderSide(color: Color(0xFF2A2A35))),
        ),
        child: GestureDetector(
          onTap: controller.onGeneratePlanTap,
          child: Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(14.w),
            ),
            child: Center(
              child: Text('Generate Plan',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildVersionSheet() {
    return GestureDetector(
      onTap: () => controller.isVersionSheetOpen.value = false,
      child: Container(
        color: Colors.black.withValues(alpha: 0.6),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 12.h),
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(2.w),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text('Select Version',
                      style: TextStyle(
                          color: textPrimary,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 16.h),
                  Obx(() => Column(
                        children: controller.versions.asMap().entries.map((e) {
                          final v = e.value;
                          final selected =
                              controller.selectedVersionIndex.value == e.key;
                          return GestureDetector(
                            onTap: () => controller.onVersionSelect(e.key),
                            child: Container(
                              margin:
                                  EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: selected
                                    ? primaryColor.withValues(alpha: 0.12)
                                    : surfaceColor,
                                borderRadius: BorderRadius.circular(12.w),
                                border: Border.all(
                                  color: selected
                                      ? primaryColor
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44.w,
                                    height: 44.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2A2A35),
                                      borderRadius: BorderRadius.circular(8.w),
                                    ),
                                    child: Icon(Icons.fitness_center,
                                        color: textSecondary, size: 22.w),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(v.versionName,
                                            style: TextStyle(
                                              color: selected
                                                  ? primaryColor
                                                  : textPrimary,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                            )),
                                        Text(v.description ?? '',
                                            style: TextStyle(
                                                color: textSecondary,
                                                fontSize: 12.sp)),
                                      ],
                                    ),
                                  ),
                                  if (selected)
                                    Icon(Icons.check_circle,
                                        color: primaryColor, size: 20.w),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      )),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                    child: Text(
                      'Effectiveness: Gym > Dumbbell & Cable > Bodyweight',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: textSecondary, fontSize: 12.sp),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
                    child: GestureDetector(
                      onTap: controller.onVersionConfirm,
                      child: Container(
                        height: 52.h,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(14.w),
                        ),
                        child: Center(
                          child: Text('Confirm',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  String _toTitle(String s) => s
      .split(' ')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
  String _goalLabel(String goal) {
    switch (goal) {
      case 'muscle':
        return 'Muscle Gain';
      case 'fat_loss':
        return 'Fat Loss';
      default:
        return _toTitle(goal);
    }
  }
}
