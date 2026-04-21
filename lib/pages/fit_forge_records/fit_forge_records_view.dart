import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../main.dart';
import '../../services/fit_forge_active_empty_workout_service.dart';
import 'fit_forge_records_logic.dart';
class FitForgeRecordsView extends GetView<FitForgeRecordsLogic> {
  const FitForgeRecordsView({super.key});
  @override
  Widget build(BuildContext context) {
    controller.syncFromRouteArguments();
    final workoutSvc = Get.find<FitForgeActiveEmptyWorkoutService>();
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        title: Obx(
          () => Text(
            controller.trainingOnlyMode.value ? 'Training Records' : 'Records',
            style: const TextStyle(color: textPrimary),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: primaryColor),
          );
        }
        return RefreshIndicator(
          color: primaryColor,
          onRefresh: controller.reloadLists,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: _buildSectionTitle('In progress'),
                ),
              ),
              Obx(() {
                final drafts = workoutSvc.persistedDrafts;
                if (drafts.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'No unfinished workouts.',
                        style: TextStyle(color: textSecondary, fontSize: 13.sp),
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final row = drafts[i];
                    return Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                      child: _buildDraftCard(context, row),
                    );
                  }, childCount: drafts.length),
                );
              }),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 8.h),
                  child: _buildSectionTitle('Completed'),
                ),
              ),
              Obx(() {
                final list = controller.completedSessions;
                if (list.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'No completed sessions yet.',
                        style: TextStyle(color: textSecondary, fontSize: 13.sp),
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final session = list[i];
                    return Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                      child: _buildCompletedCard(session),
                    );
                  }, childCount: list.length),
                );
              }),
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
            ],
          ),
        );
      }),
    );
  }
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: textPrimary,
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
      ),
    );
  }
  Widget _buildCompletedCard(TrainingSession session) {
    final t = session.colorTag?.trim();
    final tagLabel = (t != null && t.isNotEmpty) ? t : '—';
    return GestureDetector(
      onTap: () => controller.onCompletedTap(session),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    session.sessionName,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(20.w),
                  ),
                  child: Text(
                    tagLabel,
                    style: TextStyle(color: textSecondary, fontSize: 12.sp),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Text(
              controller.formatSessionSubtitle(session),
              style: TextStyle(color: textSecondary, fontSize: 12.sp),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildDraftCard(BuildContext context, FitForgeWorkoutDraftRow row) {
    return GestureDetector(
      onTap: () => controller.onDraftTap(context, row.id),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.snapshot.displayTitle,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(20.w),
                  ),
                  child: Text(
                    'Resume',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Text(
              controller.formatDraftSubtitle(row),
              style: TextStyle(color: textSecondary, fontSize: 12.sp),
            ),
          ],
        ),
      ),
    );
  }
}
