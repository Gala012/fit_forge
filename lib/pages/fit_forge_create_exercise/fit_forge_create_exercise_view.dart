import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../components/fit_forge_exercise_image.dart';
import '../../main.dart';
import 'fit_forge_create_exercise_logic.dart';
class FitForgeCreateExerciseView extends GetView<FitForgeCreateExerciseLogic> {
  const FitForgeCreateExerciseView({super.key});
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
        title: const Text(
          'Create Exercise',
          style: TextStyle(color: textPrimary),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildRequiredSection(context),
          SizedBox(height: 16.h),
          _buildDescriptionSection(),
          SizedBox(height: 24.h),
          _buildCreateButton(),
          SizedBox(height: 12.h),
          _buildDisclaimer(),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }
  Widget _buildRequiredSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(color: const Color(0xFF2A2A35)),
      ),
      child: Column(
        children: [
          _buildNameRow(),
          _buildDivider(),
          Obx(
            () => _buildArrowRow(
              context: context,
              label: 'Record Method',
              value: controller.recordTypeTitle(
                controller.selectedRecordType.value,
              ),
              onTap: () => _showRecordMethodSheet(context),
            ),
          ),
          _buildDivider(),
          Obx(
            () => _buildArrowRow(
              context: context,
              label: 'Category',
              value: controller.categoryLabel(
                controller.selectedCategory.value,
              ),
              onTap: () => _showCategorySheet(context),
            ),
          ),
          _buildDivider(),
          _buildImageRow(context),
          _buildDivider(),
          _buildSubCategoryRow(),
        ],
      ),
    );
  }
  Widget _buildNameRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Row(
        children: [
          Text(
            'Exercise Name',
            style: TextStyle(
              color: textPrimary,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: TextField(
              controller: controller.nameController,
              textAlign: TextAlign.end,
              style: TextStyle(color: textPrimary, fontSize: 14.sp),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Exercise name',
                hintStyle: TextStyle(color: textSecondary, fontSize: 14.sp),
                contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                isDense: true,
                filled: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSubCategoryRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Row(
        children: [
          Text(
            'Subcategory',
            style: TextStyle(
              color: textPrimary,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: TextField(
              controller: controller.subCategoryController,
              textAlign: TextAlign.end,
              style: TextStyle(color: textPrimary, fontSize: 14.sp),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Optional',
                hintStyle: TextStyle(color: textSecondary, fontSize: 14.sp),
                contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                isDense: true,
                filled: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildImageRow(BuildContext context) {
    return Obx(() {
      final path = controller.pickedImagePath.value;
      final hasImage = path.isNotEmpty;
      return GestureDetector(
        onTap: () => _showImageActions(context),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              Text(
                'Exercise Image',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (hasImage) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.w),
                  child: SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: ColoredBox(
                      color: exerciseImageBackdropColor,
                      child: FitForgeExerciseImage(
                        path: path,
                        fit: BoxFit.cover,
                        placeholderIconSize: 20,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
              ] else
                Text(
                  'Optional',
                  style: TextStyle(color: textSecondary, fontSize: 14.sp),
                ),
              if (!hasImage) SizedBox(width: 8.w),
              Icon(Icons.chevron_right, color: textSecondary, size: 18.w),
            ],
          ),
        ),
      );
    });
  }
  void _showRecordMethodSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cardColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.w)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 0),
                  child: Row(
                    children: [
                      SizedBox(width: 4.w),
                      Text(
                        'Record Method',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: textSecondary,
                          size: 22.w,
                        ),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                  ).copyWith(top: 8.h),
                  child: Column(
                    children: FitForgeCreateExerciseLogic.recordTypeOptions
                        .map(
                          (opt) => Container(
                            padding: EdgeInsets.only(bottom: 8.h),
                            width: double.infinity,
                            child: Material(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(12.w),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12.w),
                                onTap: () {
                                  controller.selectedRecordType.value = opt.key;
                                  Get.back();
                                },
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 14.h,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opt.title,
                                        style: TextStyle(
                                          color: textPrimary,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        opt.subtitle,
                                        style: TextStyle(
                                          color: textSecondary,
                                          fontSize: 13.sp,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  void _showCategorySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: bgColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.w)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 0),
                  child: Row(
                    children: [
                      SizedBox(width: 4.w),
                      Text(
                        'Category',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: textSecondary,
                          size: 22.w,
                        ),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Obx(() {
                    final sel = controller.selectedCategory.value;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 10.h,
                        crossAxisSpacing: 10.w,
                        childAspectRatio: 2.2,
                      ),
                      itemCount:
                          FitForgeCreateExerciseLogic.categoryOptions.length,
                      itemBuilder: (_, i) {
                        final opt =
                            FitForgeCreateExerciseLogic.categoryOptions[i];
                        final isSel = opt.key == sel;
                        return Material(
                          color: isSel
                              ? primaryColor.withValues(alpha: 0.12)
                              : surfaceColor,
                          borderRadius: BorderRadius.circular(10.w),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10.w),
                            onTap: () {
                              controller.selectedCategory.value = opt.key;
                            },
                            child: Container(
                              alignment: Alignment.center,
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10.w),
                                border: Border.all(
                                  color: isSel
                                      ? primaryColor
                                      : const Color(0xFF2A2A35),
                                  width: isSel ? 1.5 : 1,
                                ),
                              ),
                              child: Text(
                                opt.label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: 11.sp,
                                  fontWeight: isSel
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: SizedBox(
                    height: 48.h,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.w),
                        ),
                      ),
                      onPressed: () => Get.back(),
                      child: Text(
                        'Back',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  void _showImageActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.w)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: textPrimary,
                ),
                title: const Text(
                  'Choose from gallery',
                  style: TextStyle(color: textPrimary),
                ),
                onTap: () async {
                  Get.back();
                  await controller.pickExerciseImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_camera_outlined,
                  color: textPrimary,
                ),
                title: const Text(
                  'Take photo',
                  style: TextStyle(color: textPrimary),
                ),
                onTap: () async {
                  Get.back();
                  await controller.pickExerciseImage(ImageSource.camera);
                },
              ),
              if (controller.pickedImagePath.value.isNotEmpty)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: warningColor,
                  ),
                  title: const Text(
                    'Remove image',
                    style: TextStyle(color: warningColor),
                  ),
                  onTap: () {
                    controller.clearExerciseImage();
                    Get.back();
                  },
                ),
              SizedBox(height: 8.h),
            ],
          ),
        );
      },
    );
  }
  Widget _buildArrowRow({
    required BuildContext context,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: textPrimary,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: TextStyle(color: textSecondary, fontSize: 14.sp),
            ),
            SizedBox(width: 4.w),
            Icon(Icons.chevron_right, color: textSecondary, size: 18.w),
          ],
        ),
      ),
    );
  }
  Widget _buildDescriptionSection() {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(color: const Color(0xFF2A2A35)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description (Optional)',
            style: TextStyle(
              color: textSecondary,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: controller.descController,
            maxLines: 4,
            style: TextStyle(color: textPrimary, fontSize: 14.sp),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Describe how to perform this exercise...',
              hintStyle: TextStyle(color: textSecondary, fontSize: 14.sp),
              isDense: true,
              filled: false,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildCreateButton() {
    return Obx(
      () => GestureDetector(
        onTap: controller.isLoading.value ? null : controller.onCreateTap,
        child: Container(
          height: 52.h,
          decoration: BoxDecoration(
            color: controller.isLoading.value
                ? primaryColor.withValues(alpha: 0.5)
                : primaryColor,
            borderRadius: BorderRadius.circular(14.w),
          ),
          child: Center(
            child: controller.isLoading.value
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Create Exercise',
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
  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: const Color(0xFF2A2A35),
      indent: 16.w,
    );
  }
  Widget _buildDisclaimer() {
    return Text(
      'Created exercises are only visible to you unless shared via a template.',
      textAlign: TextAlign.center,
      style: TextStyle(color: textSecondary, fontSize: 12.sp, height: 1.5),
    );
  }
}
