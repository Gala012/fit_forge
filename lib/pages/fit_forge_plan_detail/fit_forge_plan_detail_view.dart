import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../main.dart';
import 'fit_forge_plan_detail_logic.dart';
class FitForgePlanDetailView extends GetView<FitForgePlanDetailLogic> {
  const FitForgePlanDetailView({super.key});
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isNew = controller.isNewPlan;
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: cardColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: textPrimary),
            onPressed: Get.back,
          ),
          title: Text(
            '${controller.planName} · ${controller.versionName}',
            style: const TextStyle(color: textPrimary),
          ),
        ),
        bottomNavigationBar: isNew ? _buildStartButton() : null,
        body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : _buildPlanBody(),
      );
    });
  }
  Widget _buildPlanBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildScheduleSection(),
        Expanded(child: _buildWorkoutSectionScroll()),
      ],
    );
  }
  Widget _buildScheduleSection() {
    return Container(
      color: cardColor,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Schedule',
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Obx(
                      () => Text(
                        controller.scheduleSubtitle(),
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 12.sp,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: controller.pickPlanStartDate,
                icon: Icon(
                  Icons.edit_calendar,
                  color: primaryColor,
                  size: 18.w,
                ),
                label: Text(
                  controller.isNewPlan ? 'Set start' : 'Shift start',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          _buildDateStrip(),
        ],
      ),
    );
  }
  Widget _buildDateStrip() {
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(controller.planDays.length, (i) {
            final day = controller.planDays[i];
            final isSelected = controller.selectedDayIndex.value == i;
            final isTrain = day.isRestDay == 0;
            final isTodayChip = controller.dayDate(i) == _todayNormalized();
            return GestureDetector(
              onTap: () => controller.onDayTap(i),
              child: Container(
                width: 52.w,
                margin: EdgeInsets.only(right: 8.w),
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: isSelected ? primaryColor : surfaceColor,
                  borderRadius: BorderRadius.circular(10.w),
                  border: Border.all(
                    color: isTodayChip && !isSelected
                        ? primaryColor.withValues(alpha: 0.5)
                        : const Color(0xFF2A2A35),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      controller.weekDayLabel(i),
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: isSelected ? Colors.white : textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      controller.dateLabel(i),
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: isSelected ? Colors.white : textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      isTrain ? 'Train' : 'Rest',
                      style: TextStyle(
                        fontSize: 9.sp,
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.9)
                            : isTrain
                            ? secondaryColor
                            : textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
  DateTime _todayNormalized() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }
  Widget _buildWorkoutSectionScroll() {
    return Obx(() {
      final day = controller.selectedDay;
      if (day == null) {
        return const Center(child: SizedBox.shrink());
      }
      return ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          _buildWorkoutSectionHeader(day),
          SizedBox(height: 12.h),
          if (day.isRestDay == 1)
            _buildRestDayCard()
          else ...[
            _buildStartWorkoutRow(day),
            SizedBox(height: 14.h),
            Text(
              'Exercises',
              style: TextStyle(
                color: textSecondary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            SizedBox(height: 8.h),
            if (controller.isLoadingExercises.value)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h),
                child: const Center(child: CircularProgressIndicator()),
              )
            else if (controller.selectedDayExercises.isEmpty)
              Text(
                'No exercises for this day',
                style: TextStyle(color: textSecondary, fontSize: 14.sp),
              )
            else
              ...controller.selectedDayExercises.map(_buildExercisePreviewRow),
          ],
          if (!controller.isNewPlan) ...[
            SizedBox(height: 20.h),
            _buildStatsCard(),
          ],
        ],
      );
    });
  }
  Widget _buildWorkoutSectionHeader(PlanDay day) {
    return Obx(() {
      final idx = controller.selectedDayIndex.value;
      final total = controller.planDays.length;
      final dateLine =
          '${controller.monthLabel(idx)} ${controller.dateLabel(idx)}, ${controller.dayDate(idx).year}';
      final isToday = idx == controller.todayDayIndex;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Workout',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8.w),
              if (isToday && !controller.isNewPlan)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10.w),
                  ),
                  child: Text(
                    'Today',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const Spacer(),
              if (day.isRestDay == 0)
                GestureDetector(
                  onTap: controller.onPostponeTap,
                  child: Text(
                    'Postpone',
                    style: TextStyle(color: textSecondary, fontSize: 13.sp),
                  ),
                ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            day.isRestDay == 1
                ? 'Day ${idx + 1} of $total · $dateLine'
                : 'Day ${idx + 1} of $total · $dateLine · ${day.dayName}',
            style: TextStyle(color: textSecondary, fontSize: 12.sp),
          ),
        ],
      );
    });
  }
  Widget _buildStartWorkoutRow(PlanDay day) {
    final count = controller.exerciseCount(day.id);
    return GestureDetector(
      onTap: controller.onWorkoutCardTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              const Color(0xFF1E1E2A),
              primaryColor.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.dayName,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '$count exercises · Tap to start training',
                    style: TextStyle(color: textSecondary, fontSize: 13.sp),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: Text(
                'Start',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildExercisePreviewRow(Map<String, dynamic> row) {
    final name = row['name'] as String? ?? '';
    final sets = row['default_sets'] as int? ?? 3;
    final reps = row['default_reps'] as int?;
    final exerciseId = row['exercise_id'] as int? ?? 0;
    final meta = reps != null ? '$sets × $reps' : '$sets sets';
    return GestureDetector(
      onTap: exerciseId > 0
          ? () => controller.onExercisePreviewTap(exerciseId)
          : null,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(10.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              meta,
              style: TextStyle(color: textSecondary, fontSize: 12.sp),
            ),
            SizedBox(width: 4.w),
            Icon(Icons.chevron_right, color: textSecondary, size: 18.w),
          ],
        ),
      ),
    );
  }
  Widget _buildRestDayCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(color: const Color(0xFF2A2A35)),
      ),
      child: Row(
        children: [
          Icon(Icons.self_improvement, color: secondaryColor, size: 32.w),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'Rest Day — recover and grow!',
              style: TextStyle(color: textPrimary, fontSize: 15.sp),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildStartButton() {
    return Container(
      color: bgColor,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 28.h),
      child: GestureDetector(
        onTap: controller.startPlan,
        child: Container(
          height: 52.h,
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(14.w),
          ),
          child: Center(
            child: Text(
              'Start Plan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildStatsCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(color: const Color(0xFF2A2A35)),
      ),
      child: Row(
        children: [
          Icon(Icons.emoji_events, color: goldColor, size: 24.w),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              'Plan completed: ${controller.completedSessions.value} sessions',
              style: TextStyle(color: textSecondary, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }
}
