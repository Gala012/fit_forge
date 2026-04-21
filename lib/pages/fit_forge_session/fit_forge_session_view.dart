import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/fit_forge_exercise_image.dart';
import '../../components/fit_forge_rest_countdown_dialog.dart';
import '../../main.dart';
import '../../services/fit_forge_active_empty_workout_service.dart';
import 'fit_forge_session_logic.dart';
class FitForgeSessionView extends GetView<FitForgeSessionLogic> {
  const FitForgeSessionView({super.key});
  void _notifyGlobalOverlayRouteChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<FitForgeActiveEmptyWorkoutService>()) {
        Get.find<FitForgeActiveEmptyWorkoutService>().notifyRouteChanged();
      }
    });
  }
  void _onMinimizePressed() {
    Get.back<void>();
    _notifyGlobalOverlayRouteChanged();
  }
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _notifyGlobalOverlayRouteChanged();
        }
      },
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: _buildAppBar(context),
        body: Stack(
          children: [
            Obx(
              () => controller.exerciseCards.isEmpty
                  ? _buildEmptyState()
                  : _buildExerciseList(context),
            ),
            Obx(
              () =>
                  controller.isResting.value &&
                      !controller.isRestDialogOpen.value
                  ? _buildRestTimer(context)
                  : const SizedBox.shrink(),
            ),
            _buildBottomToolbar(context),
          ],
        ),
      ),
    );
  }
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: cardColor,
      automaticallyImplyLeading: false,
      titleSpacing: 12.w,
      title: Row(
        children: [
          GestureDetector(
            onTap: () => controller.onEditSessionName(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => Text(
                    controller.sessionName.value,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(Icons.edit, color: textSecondary, size: 14.w),
              ],
            ),
          ),
          const Spacer(),
          Obx(
            () => Text(
              controller.timerText.value,
              style: TextStyle(
                color: textPrimary,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => controller.onEndWorkoutTap(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: secondaryColor,
                borderRadius: BorderRadius.circular(20.w),
              ),
              child: Text(
                'End',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildEmptyState() {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 108.h),
      children: [
        GestureDetector(
          onTap: controller.onAddExerciseTap,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 20.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.w),
              border: Border.all(
                color: primaryColor.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.add_circle_outline, color: primaryColor, size: 32.w),
                SizedBox(height: 8.h),
                Text(
                  'Add Exercise',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20.h),
        Center(
          child: Text(
            'Exhale when exerting, inhale when returning',
            style: TextStyle(color: textSecondary, fontSize: 13.sp),
          ),
        ),
      ],
    );
  }
  Widget _buildExerciseList(BuildContext context) {
    return Obx(
      () => ListView(
        padding: EdgeInsets.only(top: 8.h, bottom: 108.h),
        children: [
          ...controller.exerciseCards.asMap().entries.map(
            (e) => _buildExerciseCard(context, e.key, e.value),
          ),
          GestureDetector(
            onTap: controller.onAddExerciseTap,
            child: Container(
              margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              padding: EdgeInsets.symmetric(vertical: 14.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.w),
                border: Border.all(
                  color: primaryColor.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  '+ Add Exercise',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildExerciseCard(
    BuildContext context,
    int exerciseIndex,
    SessionExerciseCard card,
  ) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12.w),
        border: Border.all(color: const Color(0xFF2A2A35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(card),
          Obx(
            () => card.isExpanded.value
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSetHeaderRow(),
                      Obx(
                        () => Column(
                          children: card.sets
                              .asMap()
                              .entries
                              .map(
                                (e) => _buildSetRow(
                                  context,
                                  exerciseIndex,
                                  e.key,
                                  e.value,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      _buildAddSetButton(exerciseIndex),
                      SizedBox(height: 8.h),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
  Widget _buildCardHeader(SessionExerciseCard card) {
    return Obx(
      () => GestureDetector(
        onTap: () => card.isExpanded.toggle(),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 8.h),
          child: Row(
            children: [
              FitForgeExerciseSquareThumb(
                size: 44.w,
                borderRadius: 8.w,
                imageUrl: card.exercise.imageUrl,
                placeholderIconSize: 22.w,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        final id = card.exercise.id;
                        if (id != null) {
                          controller.openExerciseDetail(id);
                        }
                      },
                      child: Text(
                        _toTitle(card.exercise.name),
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Obx(() {
                      final done = card.sets
                          .where((s) => s.isDone.value)
                          .length;
                      return Text(
                        '$done / ${card.sets.length} sets',
                        style: TextStyle(color: textSecondary, fontSize: 12.sp),
                      );
                    }),
                  ],
                ),
              ),
              Icon(
                card.isExpanded.value ? Icons.expand_less : Icons.expand_more,
                color: textSecondary,
                size: 22.w,
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildSetHeaderRow() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 4.h),
      child: Row(
        children: [
          SizedBox(
            width: 28.w,
            child: Text(
              'Set',
              style: TextStyle(
                color: textSecondary,
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            width: 60.w,
            child: Text(
              'kg',
              style: TextStyle(color: textSecondary, fontSize: 11.sp),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            width: 60.w,
            child: Text(
              'Reps',
              style: TextStyle(color: textSecondary, fontSize: 11.sp),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSetRow(
    BuildContext context,
    int exerciseIdx,
    int setIdx,
    SetRowData set,
  ) {
    return Obx(() {
      final isDone = set.isDone.value;
      return Padding(
        padding: EdgeInsets.fromLTRB(12.w, 3.h, 4.w, 3.h),
        child: Row(
          children: [
            SizedBox(
              width: 28.w,
              child: Text(
                '${setIdx + 1}',
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(width: 12.w),
            _buildInputBox(set.kgController, isDone, 60.w),
            SizedBox(width: 12.w),
            _buildInputBox(set.repsController, isDone, 60.w, isInteger: true),
            SizedBox(width: 12.w),
            GestureDetector(
              onTap: () => _onSetCheckTap(context, exerciseIdx, setIdx),
              child: Container(
                width: 36.w,
                height: 36.h,
                decoration: BoxDecoration(
                  color: isDone ? secondaryColor : surfaceColor,
                  borderRadius: BorderRadius.circular(8.w),
                ),
                child: Icon(
                  Icons.check,
                  color: isDone ? Colors.black : textSecondary,
                  size: 18.w,
                ),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _showSetMenu(context, exerciseIdx, setIdx),
              child: Icon(Icons.more_vert, color: textSecondary, size: 16.w),
            ),
          ],
        ),
      );
    });
  }
  Widget _buildInputBox(
    TextEditingController ctrl,
    bool isDone,
    double width, {
    bool isInteger = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.w),
      child: SizedBox(
        width: width,
        height: 34.h,
        child: ColoredBox(
          color: isDone ? primaryColor : surfaceColor,
          child: TextField(
            controller: ctrl,
            expands: true,
            maxLines: null,
            minLines: null,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            keyboardType: TextInputType.numberWithOptions(decimal: !isInteger),
            cursorColor: isDone ? Colors.white : secondaryColor,
            inputFormatters: [
              FilteringTextInputFormatter.deny(RegExp(r'[\n\r]')),
              if (isInteger) FilteringTextInputFormatter.digitsOnly,
              if (!isInteger)
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            style: TextStyle(
              color: isDone ? Colors.white : textPrimary,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              height: 1.0,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
              hintText: '--',
              hintStyle: TextStyle(color: textSecondary, fontSize: 14.sp),
            ),
          ),
        ),
      ),
    );
  }
  void _showSetMenu(BuildContext context, int exerciseIdx, int setIdx) {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(
              Icons.delete_outline,
              color: primaryColor,
              size: 20.w,
            ),
            title: Text(
              'Delete Set',
              style: TextStyle(color: primaryColor, fontSize: 14.sp),
            ),
            onTap: () {
              controller.onDeleteSet(exerciseIdx, setIdx);
              Get.back();
            },
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }
  Widget _buildAddSetButton(int exerciseIndex) {
    return GestureDetector(
      onTap: () => controller.onAddSet(exerciseIndex),
      child: Container(
        margin: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 0),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(8.w),
        ),
        child: Center(
          child: Text(
            '+ Add Set',
            style: TextStyle(color: textSecondary, fontSize: 13.sp),
          ),
        ),
      ),
    );
  }
  Widget _buildRestTimer(BuildContext context) {
    return Positioned(
      right: 16.w,
      bottom: 88.h,
      child: GestureDetector(
        onTap: () => controller.presentRestCountdownDialogIfActive(context),
        child: Obx(() {
          final left = controller.restSecondsLeft.value;
          final target = controller.restTargetSeconds.value;
          final progress = target > 0 ? (left / target).clamp(0.0, 1.0) : 0.0;
          return SizedBox(
            width: 72.w,
            height: 72.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 72.w,
                  height: 72.w,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 3.5.w,
                    color: secondaryColor,
                    backgroundColor: surfaceColor,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$left',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'of ${target}s',
                      style: TextStyle(color: textSecondary, fontSize: 10.sp),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
  void _onSetCheckTap(BuildContext context, int exerciseIdx, int setIdx) {
    final set = controller.exerciseCards[exerciseIdx].sets[setIdx];
    if (set.isDone.value) {
      controller.onUnmarkSetDone(exerciseIdx, setIdx);
      return;
    }
    _showRestCountdownDialog(context, exerciseIdx, setIdx);
  }
  void _showRestCountdownDialog(
    BuildContext context,
    int exerciseIdx,
    int setIdx,
  ) {
    controller.prepareRestCountdown(exerciseIdx, setIdx);
    controller.setRestDialogOpen(true);
    final card = controller.exerciseCards[exerciseIdx];
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => FitForgeRestCountdownDialog(
        logic: controller,
        exerciseTitle: _toTitle(card.exercise.name),
        currentSet: setIdx + 1,
        totalSets: card.sets.length,
      ),
    ).whenComplete(() => controller.setRestDialogOpen(false));
  }
  Widget _buildBottomToolbar(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h).copyWith(bottom: 18.h),
        decoration: BoxDecoration(
          color: cardColor,
          border: const Border(top: BorderSide(color: Color(0xFF2A2A35))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: Obx(() {
                    final running = controller.isSessionTimerRunning.value;
                    final elapsed = controller.elapsedSeconds.value;
                    final IconData icon;
                    final String label;
                    if (running) {
                      icon = Icons.pause_rounded;
                      label = 'Pause';
                    } else if (elapsed > 0) {
                      icon = Icons.play_arrow_rounded;
                      label = 'Resume';
                    } else {
                      icon = Icons.play_arrow_rounded;
                      label = 'Start';
                    }
                    return FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _toolbarItem(
                        icon,
                        label,
                        controller.toggleSessionTimer,
                        iconColor: primaryColor,
                        labelColor: primaryColor,
                      ),
                    );
                  }),
                ),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _toolbarItem(
                      Icons.restart_alt_rounded,
                      'Reset',
                      controller.resetSessionTimer,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _toolbarItem(
                      Icons.schedule_rounded,
                      'Edit time',
                      () => controller.onEditSessionDuration(context),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _toolbarItem(
                      Icons.add_circle_outline_rounded,
                      'Add Exercise',
                      controller.onAddExerciseTap,
                      iconColor: primaryColor,
                      labelColor: primaryColor,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _toolbarItem(
                      Icons.expand_more_rounded,
                      'Minimize',
                      _onMinimizePressed,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _toolbarItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? iconColor,
    Color? labelColor,
  }) {
    final ic = iconColor ?? textSecondary;
    final lc = labelColor ?? textSecondary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.w),
        splashColor: primaryColor.withValues(alpha: 0.12),
        highlightColor: primaryColor.withValues(alpha: 0.06),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: ic, size: 24.w),
              SizedBox(height: 4.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: lc,
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  String _toTitle(String s) => s
      .split(' ')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}
