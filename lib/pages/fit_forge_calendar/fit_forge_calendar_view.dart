import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../main.dart';
import 'fit_forge_calendar_logic.dart';
class FitForgeCalendarView extends GetView<FitForgeCalendarLogic> {
  const FitForgeCalendarView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          children: [
            _buildHeader(),
            SizedBox(height: 16.h),
            _buildCalendar(),
            SizedBox(height: 20.h),
            _buildProgressSummary(),
            SizedBox(height: 16.h),
            _buildSelectedDaySessions(),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: controller.onPreviousMonth,
                      child: Icon(
                        Icons.chevron_left,
                        color: textSecondary,
                        size: 22.w,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      controller.monthTitle,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    GestureDetector(
                      onTap: controller.onNextMonth,
                      child: Icon(
                        Icons.chevron_right,
                        color: textSecondary,
                        size: 22.w,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${controller.currentMonth.value.year}',
                  style: TextStyle(color: textSecondary, fontSize: 13.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildCalendar() {
    return Obx(() {
      final days = controller.daysInMonth;
      final firstWeekday = controller.firstWeekdayOfMonth;
      const weekLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return Column(
        children: [
          Row(
            children: weekLabels
                .map(
                  (d) => Expanded(
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: textSecondary, fontSize: 12.sp),
                    ),
                  ),
                )
                .toList(),
          ),
          SizedBox(height: 12.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
              mainAxisSpacing: 4.h,
            ),
            itemCount: firstWeekday + days + _trailingDays(firstWeekday, days),
            itemBuilder: (_, i) {
              if (i < firstWeekday) {
                final prevMonthDays = DateTime(
                  controller.currentMonth.value.year,
                  controller.currentMonth.value.month,
                  0,
                ).day;
                final day = prevMonthDays - (firstWeekday - 1 - i);
                return _buildDayCell(day, isOtherMonth: true);
              }
              final dayNum = i - firstWeekday + 1;
              if (dayNum > days) {
                return _buildDayCell(dayNum - days, isOtherMonth: true);
              }
              final isMarked = controller.markedTrainingDays.contains(dayNum);
              final isToday = controller.isToday(dayNum);
              return _buildDayCell(
                dayNum,
                isMarked: isMarked,
                isToday: isToday,
                isSelected: controller.selectedDay.value == dayNum,
                onTap: () => controller.onDaySelected(dayNum),
              );
            },
          ),
        ],
      );
    });
  }
  int _trailingDays(int firstWeekday, int daysInMonth) {
    final total = firstWeekday + daysInMonth;
    final remainder = total % 7;
    return remainder == 0 ? 0 : 7 - remainder;
  }
  Widget _buildDayCell(
    int day, {
    bool isOtherMonth = false,
    bool isMarked = false,
    bool isToday = false,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28.w,
          height: 28.w,
          decoration: isSelected && !isOtherMonth
              ? BoxDecoration(color: primaryColor, shape: BoxShape.circle)
              : null,
          alignment: Alignment.center,
          child: Text(
            '$day',
            style: TextStyle(
              color: isOtherMonth
                  ? textSecondary.withValues(alpha: 0.3)
                  : isSelected
                      ? Colors.black
                      : isToday
                          ? primaryColor
                          : textPrimary,
              fontSize: 13.sp,
              fontWeight: (isToday || isSelected || isMarked)
                  ? FontWeight.w700
                  : FontWeight.w400,
            ),
          ),
        ),
        SizedBox(height: 2.h),
        if (isMarked && !isOtherMonth)
          Container(
            width: 5.w,
            height: 5.w,
            decoration: BoxDecoration(
              color: isSelected ? Colors.black : primaryColor,
              shape: BoxShape.circle,
            ),
          )
        else
          SizedBox(height: 5.h),
      ],
    );
    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.w),
          child: SizedBox.expand(
            child: Center(child: content),
          ),
        ),
      );
    }
    return Center(child: content);
  }
  Widget _buildProgressSummary() {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildStatItem(
                'This Week',
                '${controller.thisWeekCount.value}',
                'Sessions',
              ),
            ),
            Container(width: 1, height: 40.h, color: const Color(0xFF2A2A35)),
            Expanded(
              child: _buildStatItem(
                'Streak',
                '${controller.streakDays.value}',
                'Days',
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildStatItem(String title, String value, String unit) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(color: textSecondary, fontSize: 12.sp),
        ),
        SizedBox(height: 4.h),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: ' $unit',
                style: TextStyle(color: textSecondary, fontSize: 12.sp),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildSelectedDaySessions() {
    return Obx(() {
      final day = controller.selectedDay.value;
      if (day < 1) return const SizedBox.shrink();
      final month = controller.currentMonth.value;
      final sessions = controller.selectedDaySessions.toList();
      const monthNames = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      final dateLabel = '${monthNames[month.month - 1]} $day, ${month.year}';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateLabel,
            style: TextStyle(
              color: textPrimary,
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8.h),
          if (sessions.isEmpty)
            Text(
              'No workouts on this day.',
              style: TextStyle(color: textSecondary, fontSize: 13.sp),
            )
          else
            ...sessions.map((s) => _buildSessionCard(s)),
        ],
      );
    });
  }
  Widget _buildSessionCard(TrainingSession session) {
    final dt = DateTime.tryParse(session.createdAt);
    final timeLabel = dt != null
        ? '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}'
        : '';
    final mins = session.durationSeconds ~/ 60;
    final secs = session.durationSeconds % 60;
    final durationLabel = mins > 0
        ? '${mins}m ${secs}s'
        : '${session.durationSeconds}s';
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(10.w),
        border: Border.all(color: const Color(0xFF2A2A35)),
      ),
      child: Row(
        children: [
          Icon(Icons.fitness_center, color: primaryColor, size: 18.w),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.sessionName,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '$timeLabel · $durationLabel',
                  style: TextStyle(color: textSecondary, fontSize: 11.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
