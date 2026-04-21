import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../services/fit_forge_active_empty_workout_service.dart';
import '../../services/fit_forge_recoverable_workout_snapshot.dart';
import '../fit_forge_session/fit_forge_session_logic.dart';
import 'fit_forge_training_logic.dart';
class FitForgeTrainingView extends GetView<FitForgeTrainingLogic> {
  const FitForgeTrainingView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildActivePlanSessionBanner(),
                  _buildRecoverableWorkoutRow(),
                  _buildQuickStart(),
                ],
              ),
            ),
            _buildFilterTabs(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _buildPlanList();
              }),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildActivePlanSessionBanner() {
    if (!Get.isRegistered<FitForgeActiveEmptyWorkoutService>()) {
      return const SizedBox.shrink();
    }
    final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
    return Obx(() {
      final _ = svc.routeRevision.value;
      if (!svc.hasActivePlanWorkout.value ||
          !Get.isRegistered<FitForgeSessionLogic>()) {
        return const SizedBox.shrink();
      }
      final session = Get.find<FitForgeSessionLogic>();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => svc.navigateToPlanSession(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12.w),
                border: Border.all(
                  color: secondaryColor.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: secondaryColor.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_circle_fill_rounded,
                      color: secondaryColor,
                      size: 20.w,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Plan workout in progress',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Obx(
                          () => Text(
                            session.sessionName.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Obx(
                    () => Text(
                      session.timerText.value,
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(Icons.chevron_right, color: textSecondary, size: 20.w),
                ],
              ),
            ),
          ),
          SizedBox(height: 10.h),
        ],
      );
    });
  }
  String _formatRecoverableDuration(int secs) {
    final e = secs.clamp(0, 864000);
    final h = e ~/ 3600;
    final m = (e % 3600) ~/ 60;
    final s = e % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
  Widget _buildRecoverableWorkoutRow() {
    if (!Get.isRegistered<FitForgeActiveEmptyWorkoutService>()) {
      return const SizedBox.shrink();
    }
    final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
    return Obx(() {
      final rows = svc.persistedDrafts;
      final activeId = svc.activeDraftIdObs.value;
      final inMemory =
          svc.hasActiveEmptyWorkout.value || svc.hasActivePlanWorkout.value;
      final visibleRows = rows.where((row) {
        if (!inMemory || activeId == null) return true;
        return row.id != activeId;
      }).toList();
      if (visibleRows.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Unfinished workouts',
            style: TextStyle(
              color: textSecondary,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: 8.h),
          ...visibleRows.map((row) {
            final snap = row.snapshot;
            final kindLabel = snap.kind == RecoverableWorkoutKind.plan
                ? 'Plan workout'
                : 'Empty workout';
            return Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Dismissible(
                key: ValueKey<String>('draft_${row.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.only(right: 20.w),
                  decoration: BoxDecoration(
                    color: warningColor.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(12.w),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                    size: 26.w,
                  ),
                ),
                onDismissed: (_) =>
                    controller.onRecoverableDraftDismissed(row.id),
                child: GestureDetector(
                  onTap: () => controller.onRecoverableDraftTap(row.id),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12.w),
                      border: Border.all(
                        color: secondaryColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32.w,
                          height: 32.w,
                          decoration: BoxDecoration(
                            color: secondaryColor.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.history_rounded,
                            color: secondaryColor,
                            size: 20.w,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tap to resume',
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                snap.displayTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                '$kindLabel · ${_formatRecoverableDuration(snap.elapsedSeconds)}',
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.chevron_right,
                          color: textSecondary,
                          size: 20.w,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      );
    });
  }
  Widget _buildQuickStart() {
    return GestureDetector(
      onTap: controller.onEmptySessionTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
        ),
        child: Row(
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add, color: primaryColor, size: 18.w),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'New Empty Workout',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: textSecondary, size: 20.w),
          ],
        ),
      ),
    );
  }
  Widget _buildFilterTabs() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Row(
        children: [
          Expanded(child: _buildGoalTabs()),
          SizedBox(width: 12.w),
          _buildGenderToggle(),
        ],
      ),
    );
  }
  Widget _buildGoalTabs() {
    return Obx(
      () => Row(
        children: [
          _goalChip('Muscle Gain', 0),
          SizedBox(width: 8.w),
          _goalChip('Fat Loss', 1),
        ],
      ),
    );
  }
  Widget _goalChip(String label, int index) {
    final selected = controller.selectedGoal.value == index;
    return GestureDetector(
      onTap: () => controller.onGoalTap(index),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: selected ? primaryColor : surfaceColor,
          borderRadius: BorderRadius.circular(20.w),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : textSecondary,
            fontSize: 13.sp,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
  Widget _buildGenderToggle() {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(20.w),
        ),
        child: Row(children: [_genderChip('M', 0), _genderChip('F', 1)]),
      ),
    );
  }
  Widget _genderChip(String label, int index) {
    final selected = controller.selectedGender.value == index;
    return GestureDetector(
      onTap: () => controller.onGenderTap(index),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20.w),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : textSecondary,
            fontSize: 13.sp,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
  Widget _buildPlanList() {
    final grouped = controller.groupedPlans;
    if (grouped.isEmpty) {
      return Center(
        child: Text(
          'No plans available',
          style: TextStyle(color: textSecondary, fontSize: 14.sp),
        ),
      );
    }
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      children: [
        ...grouped.entries.map(
          (entry) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 8.h),
              _buildSectionHeader(entry.key),
              SizedBox(height: 8.h),
              _buildPlanGrid(entry.value),
              SizedBox(height: 8.h),
            ],
          ),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        color: textSecondary,
        fontSize: 13.sp,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    );
  }
  Widget _buildPlanGrid(List<TrainingPlan> plans) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        childAspectRatio: 1.4,
      ),
      itemCount: plans.length,
      itemBuilder: (_, i) => _buildPlanCard(plans[i]),
    );
  }
  Widget _buildPlanCard(TrainingPlan plan) {
    return GestureDetector(
      onTap: () => controller.onPlanCardTap(plan.id!),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.w),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [surfaceColor, const Color(0xFF1E1E2A)],
                ),
              ),
            ),
            Positioned(
              right: -20.w,
              top: -20.w,
              child: Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (plan.isBuiltIn == 1)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: secondaryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4.w),
                      ),
                      child: Text(
                        'BUILT-IN',
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    plan.name,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (plan.description != null)
                    Text(
                      plan.description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: textSecondary, fontSize: 10.sp),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
