import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/fit_forge_exercise_image.dart';
import '../../main.dart';
import 'fit_forge_exercise_detail_logic.dart';
class FitForgeExerciseDetailView extends GetView<FitForgeExerciseDetailLogic> {
  const FitForgeExerciseDetailView({super.key});
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        controller.popWithResult();
      },
      child: Scaffold(
        backgroundColor: bgColor,
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Scaffold(
              backgroundColor: bgColor,
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final ex = controller.exercise.value;
          final name = ex != null ? _toTitle(ex.name) : 'Exercise';
          return NestedScrollView(
            headerSliverBuilder: (_, __) => [
              SliverAppBar(
                backgroundColor: cardColor,
                pinned: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: textPrimary),
                  onPressed: controller.popWithResult,
                ),
                title: Text(
                  name,
                  style: const TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      Icons.more_vert,
                      color: textSecondary,
                      size: 20.w,
                    ),
                    onPressed: () => controller.onRenameTap(context),
                  ),
                ],
              ),
            ],
            body: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMediaArea(),
                _buildTags(),
                _buildNoteSection(context),
                _buildKeyPoints(),
                _buildMuscleInfo(),
                SizedBox(height: 32.h),
              ],
            ),
          );
        }),
      ),
    );
  }
  Widget _buildMediaArea() {
    return Obx(() {
      final ex = controller.exercise.value;
      final path = ex?.imageUrl;
      return Container(
        height: 220.h,
        color: exerciseImageBackdropColor,
        child: path != null && path.isNotEmpty
            ? Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: exerciseImageBackdropColor),
                  FitForgeExerciseImage(
                    path: path,
                    fit: BoxFit.contain,
                    placeholderIconSize: 80.w,
                  ),
                ],
              )
            : Center(
                child: Icon(
                  Icons.fitness_center,
                  size: 80.w,
                  color: exerciseImagePlaceholderIconColor,
                ),
              ),
      );
    });
  }
  Widget _buildTags() {
    final ex = controller.exercise.value;
    final diff = ex?.difficulty ?? 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 0),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 6.h,
        children: [
          if (diff > 0) _metaItem('Difficulty $diff', emphasized: true),
          if (ex != null) _metaItem(_toTitle(ex.equipmentType)),
          if (ex != null) _metaItem(_toTitle(ex.category)),
        ],
      ),
    );
  }
  Widget _metaItem(String text, {bool emphasized = false}) {
    final dotColor = emphasized
        ? primaryColor
        : textSecondary.withValues(alpha: 0.45);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1.h),
          child: Container(
            width: 4.w,
            height: 4.w,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          text,
          style: TextStyle(
            color: textSecondary,
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
      ],
    );
  }
  Widget _buildNoteSection(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.onEditNoteTap(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Exercise Notes',
              style: TextStyle(
                color: textPrimary,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Obx(() {
              final note = controller.exercise.value?.userNote ?? '';
              return Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(8.w),
                ),
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, color: textSecondary, size: 16.w),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        note.isEmpty ? 'Tap to add personal notes...' : note,
                        style: TextStyle(
                          color: note.isEmpty ? textSecondary : textPrimary,
                          fontSize: 13.sp,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
  Widget _buildKeyPoints() {
    return Obx(() {
      final points = controller.keyPoints;
      if (points.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Key Points',
              style: TextStyle(
                color: textPrimary,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 10.h),
            ...points.asMap().entries.map(
              (e) => _buildBullet('${e.key + 1}. ${e.value}', textSecondary),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildMuscleInfo() {
    return Obx(() {
      final ex = controller.exercise.value;
      if (ex == null) return const SizedBox.shrink();
      final secondary = controller.secondaryMuscles;
      return Padding(
        padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Muscles',
              style: TextStyle(
                color: textPrimary,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 12.h),
            _muscleRow(
              'Primary',
              _toTitle(ex.primaryMuscles ?? ''),
              primaryColor,
            ),
            if (secondary.isNotEmpty)
              _muscleRow(
                'Secondary',
                secondary.map(_toTitle).join(', '),
                textSecondary,
              ),
          ],
        ),
      );
    });
  }
  Widget _muscleRow(String label, String muscles, Color dotColor) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 5.h),
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                muscles,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildBullet(String text, Color dotColor) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Container(
              width: 6.w,
              height: 6.w,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textSecondary,
                fontSize: 13.sp,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
  String _toTitle(String s) {
    return s
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
