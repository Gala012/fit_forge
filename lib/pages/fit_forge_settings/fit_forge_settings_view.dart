import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'fit_forge_settings_logic.dart';
class FitForgeSettingsView extends GetView<FitForgeSettingsLogic> {
  const FitForgeSettingsView({super.key, this.embeddedInTab = false});
  final bool embeddedInTab;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        automaticallyImplyLeading: !embeddedInTab,
        leading: embeddedInTab
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: textPrimary),
                onPressed: Get.back,
              ),
        title: const Text('Settings', style: TextStyle(color: textPrimary)),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _buildTrainingRecordsTile(),
          SizedBox(height: 12.h),
          _buildAboutSection(),
        ],
      ),
    );
  }
  Widget _buildTrainingRecordsTile() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: controller.onTrainingRecordsTap,
        borderRadius: BorderRadius.circular(12.w),
        child: Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: const Color(0xFF2A2A35)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              Icon(Icons.bar_chart, color: primaryColor, size: 22.w),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Training records',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: textSecondary, size: 22.w),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildAboutSection() {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(color: const Color(0xFF2A2A35)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Text(
              'Version',
              style: TextStyle(
                color: textPrimary,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              '1.0.0',
              style: TextStyle(color: textSecondary, fontSize: 14.sp),
            ),
          ],
        ),
      ),
    );
  }
}
