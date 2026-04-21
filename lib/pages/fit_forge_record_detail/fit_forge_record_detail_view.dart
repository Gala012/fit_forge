import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/fit_forge_exercise_image.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../main.dart';
import 'fit_forge_record_detail_logic.dart';
class FitForgeRecordDetailView extends GetView<FitForgeRecordDetailLogic> {
  const FitForgeRecordDetailView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textPrimary),
          onPressed: Get.back,
        ),
        title: const Text('Training Record'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: primaryColor),
          );
        }
        if (controller.session.value == null) {
          return _buildEmpty();
        }
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          children: [
            _buildOverview(),
            SizedBox(height: 12.h),
            _buildStatsRow(),
            SizedBox(height: 20.h),
            _buildExercisesSection(),
          ],
        );
      }),
    );
  }
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.fitness_center,
            color: textSecondary.withValues(alpha: 0.3),
            size: 48.w,
          ),
          SizedBox(height: 12.h),
          Text(
            'No record found',
            style: TextStyle(color: textSecondary, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
  Widget _buildOverview() {
    final s = controller.session.value!;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.sessionName.isEmpty ? 'Unnamed Workout' : s.sessionName,
            style: TextStyle(
              color: textPrimary,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              _infoChip(
                Icons.calendar_today_outlined,
                controller.formattedDate,
              ),
              SizedBox(width: 8.w),
              _infoChip(Icons.access_time_outlined, controller.formattedTime),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              _infoChip(Icons.timer_outlined, controller.formattedDuration),
              SizedBox(width: 8.w),
              _infoChip(
                Icons.local_fire_department_outlined,
                '${s.caloriesBurned} kcal',
                color: s.caloriesBurned > 0 ? const Color(0xFFFF6B35) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _infoChip(IconData icon, String label, {Color? color}) {
    final c = color ?? textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: c, size: 13.w),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(color: c, fontSize: 13.sp),
        ),
      ],
    );
  }
  Widget _buildStatsRow() {
    final exerciseCount = controller.exerciseItems.length;
    final totalSets = controller.totalSets;
    final volume = controller.totalVolume;
    final volumeStr = volume >= 1000
        ? '${(volume / 1000).toStringAsFixed(1)}k'
        : volume.toStringAsFixed(0);
    return Row(
      children: [
        _statCard(Icons.fitness_center, exerciseCount.toString(), 'Exercises'),
        SizedBox(width: 10.w),
        _statCard(Icons.repeat, totalSets.toString(), 'Sets'),
        SizedBox(width: 10.w),
        _statCard(Icons.monitor_weight_outlined, '${volumeStr}kg', 'Volume'),
      ],
    );
  }
  Widget _statCard(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Icon(icon, color: primaryColor, size: 18.w),
            SizedBox(height: 6.h),
            Text(
              value,
              style: TextStyle(
                color: textPrimary,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(color: textSecondary, fontSize: 11.sp),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildExercisesSection() {
    return Obx(() {
      final items = controller.exerciseItems;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exercises',
            style: TextStyle(
              color: textPrimary,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 10.h),
          if (items.isEmpty)
            _buildNoExercises()
          else
            ...items.map(
              (item) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _buildExerciseCard(item),
              ),
            ),
        ],
      );
    });
  }
  Widget _buildNoExercises() {
    return Container(
      padding: EdgeInsets.all(36.w),
      decoration: _cardDecoration(),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.fitness_center,
              color: textSecondary.withValues(alpha: 0.3),
              size: 36.w,
            ),
            SizedBox(height: 8.h),
            Text(
              'No exercises recorded',
              style: TextStyle(color: textSecondary, fontSize: 13.sp),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildExerciseCard(RecordExerciseItem item) {
    final ex = item.exercise;
    final se = item.sessionExercise;
    final completed = item.completedSets;
    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Row(
              children: [
                FitForgeExerciseSquareThumb(
                  size: 44.w,
                  borderRadius: 8.w,
                  imageUrl: ex.imageUrl,
                  placeholderIconSize: 20.w,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ex.name,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Row(
                        children: [
                          _badge(ex.category, const Color(0xFF2A2A40)),
                          if (ex.equipmentType.isNotEmpty) ...[
                            SizedBox(width: 6.w),
                            _badge(ex.equipmentType, const Color(0xFF1E2E1E)),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20.w),
                  ),
                  child: Text(
                    '${completed.length} sets',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (se.weightFeeling != null || se.exerciseNote != null)
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 10.h),
              child: Wrap(
                spacing: 8.w,
                runSpacing: 4.h,
                children: [
                  if (se.weightFeeling != null) _feelingTag(se.weightFeeling!),
                  if (se.exerciseNote != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.notes, color: textSecondary, size: 12.w),
                        SizedBox(width: 4.w),
                        Text(
                          se.exerciseNote!,
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          if (completed.isNotEmpty) _buildSetsTable(completed, ex.recordType),
        ],
      ),
    );
  }
  Widget _buildSetsTable(List<ExerciseSet> sets, String recordType) {
    final isDuration = recordType == 'duration';
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor.withValues(alpha: 0.5),
        border: Border(top: BorderSide(color: const Color(0xFF2A2A35))),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            child: Row(
              children: [
                SizedBox(width: 32.w, child: _tableHeader('Set')),
                Expanded(
                  child: _tableHeader(isDuration ? 'Duration' : 'Weight'),
                ),
                Expanded(child: _tableHeader(isDuration ? '-' : 'Reps')),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFF2A2A35)),
          ...sets.asMap().entries.map((entry) {
            final idx = entry.key;
            final set = entry.value;
            final isLast = idx == sets.length - 1;
            return _buildSetRow(idx + 1, set, isDuration, isLast);
          }),
          if (sets.isNotEmpty) _buildTableSummary(sets, isDuration),
        ],
      ),
    );
  }
  Widget _buildSetRow(
    int number,
    ExerciseSet set,
    bool isDuration,
    bool isLast,
  ) {
    String col2, col3;
    if (isDuration) {
      final secs = set.durationSeconds ?? 0;
      col2 = secs >= 60 ? '${secs ~/ 60}m ${secs % 60}s' : '${secs}s';
      col3 = '-';
    } else {
      col2 = set.weight != null
          ? '${set.weight!.toStringAsFixed(set.weight! % 1 == 0 ? 0 : 1)}kg'
          : '-';
      col3 = set.reps?.toString() ?? '-';
    }
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
          child: Row(
            children: [
              SizedBox(
                width: 32.w,
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  col2,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  col3,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1, color: Color(0xFF2A2A35)),
      ],
    );
  }
  Widget _buildTableSummary(List<ExerciseSet> sets, bool isDuration) {
    if (isDuration) return const SizedBox.shrink();
    final volume = sets.fold(
      0.0,
      (sum, s) => sum + (s.weight ?? 0) * (s.reps ?? 0),
    );
    final maxW = sets
        .map((s) => s.weight ?? 0.0)
        .reduce((a, b) => a > b ? a : b);
    if (volume == 0) return const SizedBox.shrink();
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFF2A2A35))),
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      child: Row(
        children: [
          Text(
            'Volume ',
            style: TextStyle(color: textSecondary, fontSize: 12.sp),
          ),
          Text(
            '${volume.toStringAsFixed(0)}kg',
            style: TextStyle(
              color: textPrimary,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 16.w),
          Text(
            'Best ',
            style: TextStyle(color: textSecondary, fontSize: 12.sp),
          ),
          Text(
            '${maxW.toStringAsFixed(maxW % 1 == 0 ? 0 : 1)}kg',
            style: TextStyle(
              color: textPrimary,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  Widget _tableHeader(String text) {
    return Text(
      text,
      style: TextStyle(
        color: textSecondary,
        fontSize: 11.sp,
        fontWeight: FontWeight.w500,
      ),
    );
  }
  Widget _badge(String label, Color bg) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4.w),
      ),
      child: Text(
        label,
        style: TextStyle(color: textSecondary, fontSize: 10.sp),
      ),
    );
  }
  Widget _feelingTag(String feeling) {
    Color color;
    IconData icon;
    switch (feeling.toLowerCase()) {
      case 'easy':
        color = const Color(0xFF00B894);
        icon = Icons.sentiment_very_satisfied_outlined;
        break;
      case 'hard':
        color = const Color(0xFFFF7675);
        icon = Icons.sentiment_very_dissatisfied_outlined;
        break;
      default:
        color = const Color(0xFFFDCB6E);
        icon = Icons.sentiment_neutral_outlined;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 13.w),
        SizedBox(width: 3.w),
        Text(
          feeling,
          style: TextStyle(color: color, fontSize: 12.sp),
        ),
      ],
    );
  }
  BoxDecoration _cardDecoration() => BoxDecoration(
    color: cardColor,
    borderRadius: BorderRadius.circular(12.w),
    border: Border.all(color: const Color(0xFF2A2A35)),
  );
}
