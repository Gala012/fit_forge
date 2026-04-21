import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../main.dart';
import '../pages/fit_forge_session/fit_forge_rest_countdown_capable.dart';
class FitForgeRestCountdownDialog extends StatefulWidget {
  const FitForgeRestCountdownDialog({
    super.key,
    required this.logic,
    required this.exerciseTitle,
    required this.currentSet,
    required this.totalSets,
  });
  final FitForgeRestCountdownCapable logic;
  final String exerciseTitle;
  final int currentSet;
  final int totalSets;
  @override
  State<FitForgeRestCountdownDialog> createState() =>
      _FitForgeRestCountdownDialogState();
}
class _FitForgeRestCountdownDialogState extends State<FitForgeRestCountdownDialog> {
  Worker? _restingWorker;
  @override
  void initState() {
    super.initState();
    _restingWorker = ever<bool>(widget.logic.isResting, (resting) {
      if (!resting && mounted) {
        Navigator.of(context).maybePop();
      }
    });
  }
  @override
  void dispose() {
    _restingWorker?.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Container(
        padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 18.h),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16.w),
          border: Border.all(color: const Color(0xFF2A2A35)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Rest',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: textSecondary, size: 22.w),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Obx(() {
              final left = widget.logic.restSecondsLeft.value;
              final target = widget.logic.restTargetSeconds.value;
              final progress =
                  target > 0 ? (left / target).clamp(0.0, 1.0) : 0.0;
              return Column(
                children: [
                  SizedBox(
                    width: 132.w,
                    height: 132.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 132.w,
                          height: 132.w,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 7.w,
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
                                fontSize: 36.sp,
                                fontWeight: FontWeight.w800,
                                height: 1.0,
                              ),
                            ),
                            Text(
                              'of ${target}s',
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => widget.logic.adjustRestSeconds(-10),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: textPrimary,
                            side: BorderSide(color: textSecondary.withValues(alpha: 0.4)),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.w),
                            ),
                          ),
                          child: Text(
                            '-10s',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => widget.logic.adjustRestSeconds(10),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: textPrimary,
                            side: BorderSide(color: textSecondary.withValues(alpha: 0.4)),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.w),
                            ),
                          ),
                          child: Text(
                            '+10s',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            widget.logic.markPendingSetDone();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: secondaryColor,
                            foregroundColor: Colors.black,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.w),
                            ),
                          ),
                          child: Text(
                            'Complete',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    '${widget.exerciseTitle}  ·  Set ${widget.currentSet} / ${widget.totalSets}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
