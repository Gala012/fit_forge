import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../main.dart';
import '../pages/fit_forge_empty_session/fit_forge_empty_session_logic.dart';
import '../pages/fit_forge_session/fit_forge_session_logic.dart';
import '../services/fit_forge_active_empty_workout_service.dart';
class FitForgeActiveEmptyWorkoutOverlay extends StatefulWidget {
  const FitForgeActiveEmptyWorkoutOverlay({super.key});
  @override
  State<FitForgeActiveEmptyWorkoutOverlay> createState() =>
      _FitForgeActiveEmptyWorkoutOverlayState();
}
class _FitForgeActiveEmptyWorkoutOverlayState
    extends State<FitForgeActiveEmptyWorkoutOverlay> {
  double _bottomBias = 0;
  static const _radius = 16.0;
  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<FitForgeActiveEmptyWorkoutService>()) {
      return const SizedBox.shrink();
    }
    final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final viewH = MediaQuery.sizeOf(context).height;
    final chipH = 102.h;
    final baseBottom = bottomPad + 88.h;
    final minBottom = bottomPad + 8.h;
    var maxBottom = viewH - topPad - chipH - 8.h;
    if (maxBottom < minBottom) maxBottom = minBottom;
    return Obx(() {
      final _ = svc.routeRevision.value;
      final showEmpty = svc.hasActiveEmptyWorkout.value;
      final showPlan = svc.hasActivePlanWorkout.value;
      if (!showEmpty && !showPlan) {
        return const SizedBox.shrink();
      }
      if (Get.currentRoute == '/empty_session' ||
          Get.currentRoute == '/session') {
        return const SizedBox.shrink();
      }
      final hasPlanLogic =
          showPlan && Get.isRegistered<FitForgeSessionLogic>();
      final hasEmptyLogic =
          showEmpty && Get.isRegistered<FitForgeEmptySessionLogic>();
      if (!hasPlanLogic && !hasEmptyLogic) {
        return const SizedBox.shrink();
      }
      final bottom =
          (baseBottom + _bottomBias).clamp(minBottom, maxBottom).toDouble();
      return Positioned(
        right: 0,
        bottom: bottom,
        child: Material(
          color: Colors.transparent,
          elevation: 0,
          child: GestureDetector(
            onVerticalDragUpdate: (details) {
              setState(() {
                final next = (baseBottom +
                        _bottomBias -
                        details.delta.dy)
                    .clamp(minBottom, maxBottom)
                    .toDouble();
                _bottomBias = next - baseBottom;
              });
            },
            onTap: () {
              if (hasPlanLogic) {
                svc.navigateToPlanSession();
              } else {
                svc.navigateToEmptySession();
              }
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(_radius.r),
                  bottomLeft: Radius.circular(_radius.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: secondaryColor.withValues(alpha: 0.12),
                    blurRadius: 18,
                    spreadRadius: 0,
                    offset: const Offset(-6, 4),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.38),
                    blurRadius: 22,
                    spreadRadius: -2,
                    offset: const Offset(-4, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(_radius.r),
                  bottomLeft: Radius.circular(_radius.r),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 4.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              secondaryColor,
                              secondaryColor.withValues(alpha: 0.45),
                              primaryColor.withValues(alpha: 0.9),
                            ],
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                            colors: [
                              Color.lerp(cardColor, surfaceColor, 0.22)!,
                              cardColor,
                            ],
                          ),
                          border: Border(
                            top: BorderSide(
                              color: Colors.white.withValues(alpha: 0.06),
                            ),
                            bottom: BorderSide(
                              color: Colors.white.withValues(alpha: 0.06),
                            ),
                            left: BorderSide.none,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(12.w, 12.h, 14.w, 12.h),
                          child: IntrinsicWidth(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(7.w),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              secondaryColor
                                                  .withValues(alpha: 0.22),
                                              secondaryColor
                                                  .withValues(alpha: 0.08),
                                            ],
                                          ),
                                          border: Border.all(
                                            color: secondaryColor
                                                .withValues(alpha: 0.35),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: secondaryColor
                                                  .withValues(alpha: 0.12),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.fitness_center_rounded,
                                          color: secondaryColor,
                                          size: 18.w,
                                        ),
                                      ),
                                      SizedBox(width: 10.w),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Training',
                                            style: TextStyle(
                                              color: textPrimary,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.3,
                                              height: 1.1,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            'In progress',
                                            style: TextStyle(
                                              color: textSecondary,
                                              fontSize: 9.sp,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Container(
                                  alignment: Alignment.centerRight,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: surfaceColor.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(10.w),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.05),
                                    ),
                                  ),
                                  child: hasPlanLogic
                                      ? Obx(
                                          () => Text(
                                            Get.find<FitForgeSessionLogic>()
                                                .timerText
                                                .value,
                                            style: TextStyle(
                                              color: secondaryColor,
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.8,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        )
                                      : Obx(
                                          () => Text(
                                            Get.find<FitForgeEmptySessionLogic>()
                                                .timerText
                                                .value,
                                            style: TextStyle(
                                              color: secondaryColor,
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.8,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
