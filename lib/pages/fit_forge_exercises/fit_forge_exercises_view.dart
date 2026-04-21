import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/fit_forge_exercise_image.dart';
import '../../main.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import 'fit_forge_exercises_logic.dart';
class FitForgeExercisesView extends GetView<FitForgeExercisesLogic> {
  const FitForgeExercisesView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: Row(
                children: [
                  _buildCategoryList(),
                  Expanded(child: _buildExerciseList()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSearchBar() {
    return Container(
      color: cardColor,
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: textSecondary, size: 18.w),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: TextField(
                      onChanged: controller.onSearchChanged,
                      style: TextStyle(color: textPrimary, fontSize: 14.sp),
                      decoration: InputDecoration(
                        hintText: 'Search exercises',
                        hintStyle: TextStyle(
                          color: textSecondary,
                          fontSize: 14.sp,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: controller.onCreateExerciseTap,
            child: Container(
              width: 40.h,
              height: 40.h,
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: Icon(Icons.add, color: Colors.white, size: 20.w),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildCategoryList() {
    return Container(
      width: 72.w,
      color: cardColor,
      child: Obx(() {
        final selectedCat = controller.selectedCategory.value;
        final cats = controller.categories.toList();
        return ListView.builder(
          itemCount: cats.length,
          itemBuilder: (_, i) {
            final cat = cats[i];
            final selected = selectedCat == cat;
            return GestureDetector(
              onTap: () => controller.onCategoryTap(cat),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 6.w),
                decoration: BoxDecoration(
                  color: selected
                      ? primaryColor.withValues(alpha: 0.1)
                      : Colors.transparent,
                  border: selected
                      ? Border(left: BorderSide(color: primaryColor, width: 3))
                      : null,
                ),
                child: Text(
                  _displayCategory(cat),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? primaryColor : textSecondary,
                    fontSize: 11.sp,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
  Widget _buildExerciseList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      final grouped = controller.groupedExercises;
      if (grouped.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, color: textSecondary, size: 48.w),
              SizedBox(height: 12.h),
              Text(
                'No exercises found',
                style: TextStyle(color: textSecondary, fontSize: 14.sp),
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: controller.onCreateExerciseTap,
                child: Text(
                  '+ Create one',
                  style: TextStyle(color: primaryColor, fontSize: 13.sp),
                ),
              ),
            ],
          ),
        );
      }
      final equipmentList = grouped.keys.toList();
      return ListView.builder(
        padding: EdgeInsets.only(top: 8.h, bottom: 16.h),
        itemCount: equipmentList.length,
        itemBuilder: (_, i) {
          final equipment = equipmentList[i];
          final exercises = grouped[equipment]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
                child: Text(
                  _displayEquipment(equipment),
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 8.h,
                  childAspectRatio: 0.95,
                ),
                itemCount: exercises.length,
                itemBuilder: (_, j) => _buildExerciseCard(exercises[j]),
              ),
              SizedBox(height: 8.h),
            ],
          );
        },
      );
    });
  }
  Widget _buildExerciseCard(Exercise exercise) {
    return GestureDetector(
      onTap: () => controller.onExerciseTap(exercise),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(10.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: exerciseImageBackdropColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(10.w),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildExerciseThumb(exercise),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
              child: Text(
                _toTitleCase(exercise.name),
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildExerciseThumb(Exercise exercise) {
    final path = exercise.imageUrl;
    if (path != null && path.isNotEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: exerciseImageBackdropColor),
          FitForgeExerciseImage(
            path: path,
            fit: BoxFit.cover,
            placeholderIconSize: 36.w,
          ),
        ],
      );
    }
    return Center(
      child: Icon(
        Icons.fitness_center,
        color: exerciseImagePlaceholderIconColor,
        size: 36.w,
      ),
    );
  }
  String _displayCategory(String cat) {
    const map = {
      'chest': 'Chest',
      'back': 'Back',
      'upper legs': 'Legs',
      'lower legs': 'Calves',
      'shoulders': 'Shoulders',
      'upper arms': 'Arms',
      'lower arms': 'Forearms',
      'waist': 'Abs',
      'neck': 'Neck',
      'cardio': 'Cardio',
      'glutes': 'Glutes',
      'biceps': 'Biceps',
      'triceps': 'Triceps',
      'traps': 'Traps',
      'core': 'Core',
      'stretching': 'Stretching',
      'release': 'Release',
      'activation': 'Activation',
      'machine': 'Machine',
      'general': 'Other',
    };
    return map[cat] ??
        cat
            .split(' ')
            .map(
              (w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}',
            )
            .join(' ');
  }
  String _displayEquipment(String eq) {
    const map = {
      'barbell': 'Barbell',
      'dumbbell': 'Dumbbell',
      'cable': 'Cable',
      'leverage machine': 'Machine',
      'body weight': 'Bodyweight',
      'band': 'Resistance Band',
      'ez barbell': 'EZ Bar',
      'kettlebell': 'Kettlebell',
      'smith machine': 'Smith Machine',
    };
    return map[eq] ??
        eq
            .split(' ')
            .map(
              (w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}',
            )
            .join(' ');
  }
  String _toTitleCase(String s) {
    return s
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
