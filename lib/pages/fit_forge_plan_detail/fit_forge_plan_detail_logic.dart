import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../main.dart';
import '../../services/fit_forge_active_empty_workout_service.dart';
import '../../utils/index.dart';
import '../fit_forge_session/fit_forge_session_logic.dart';
class FitForgePlanDetailLogic extends GetxController {
  final _db = Get.find<FitForgeDatabase>();
  final planDays = <PlanDay>[].obs;
  final selectedDayIndex = 0.obs;
  final isLoading = true.obs;
  final completedSessions = 0.obs;
  final userPlan = Rxn<UserPlan>();
  final planStartPreview = Rxn<DateTime>();
  final exerciseCounts = <int, int>{}.obs;
  final selectedDayExercises = <Map<String, dynamic>>[].obs;
  final isLoadingExercises = false.obs;
  late int planId;
  late int versionId;
  late String planName;
  late String versionName;
  bool get isNewPlan => userPlan.value == null;
  DateTime get planAnchor {
    if (userPlan.value != null) {
      return _parseDate(userPlan.value!.startDate);
    }
    return planStartPreview.value ?? _today();
  }
  int get todayDayIndex {
    if (userPlan.value == null || planDays.isEmpty) return 0;
    return _calcTodayIndex(userPlan.value!.startDate, planDays.length);
  }
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    planId = args['planId'] as int? ?? 0;
    versionId = args['versionId'] as int? ?? 0;
    planName = args['planName'] as String? ?? 'Training Plan';
    versionName = args['versionName'] as String? ?? '';
    _loadDays();
  }
  Future<void> _loadDays() async {
    isLoading.value = true;
    try {
      final days = await _db.getPlanDays(versionId);
      planDays.assignAll(days);
      final existing = await _db.getUserPlanForVersion(versionId);
      userPlan.value = existing;
      if (existing != null) {
        selectedDayIndex.value =
            _calcTodayIndex(existing.startDate, days.length);
        planStartPreview.value = null;
      } else {
        planStartPreview.value ??= _today();
        selectedDayIndex.value = 0;
      }
      final counts = <int, int>{};
      for (final day in days) {
        if (day.isRestDay == 0 && day.id != null) {
          final exs = await _db.getPlanDayExercisesWithDetails(day.id!);
          counts[day.id!] = exs.length;
        }
      }
      exerciseCounts.assignAll(counts);
      final sessions = await _db.getTrainingSessions();
      completedSessions.value =
          sessions.where((s) => s.planId == planId).length;
      await _loadSelectedDayExercises();
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> _loadSelectedDayExercises() async {
    final day = selectedDay;
    if (day?.id == null || day!.isRestDay == 1) {
      selectedDayExercises.clear();
      return;
    }
    isLoadingExercises.value = true;
    try {
      final rows = await _db.getPlanDayExercisesWithDetails(day.id!);
      selectedDayExercises.assignAll(rows);
    } finally {
      isLoadingExercises.value = false;
    }
  }
  int _calcTodayIndex(String startDate, int totalDays) {
    if (totalDays == 0) return 0;
    final start = _parseDate(startDate);
    final today = _today();
    final elapsed = today.difference(start).inDays;
    return elapsed.clamp(0, totalDays - 1);
  }
  DateTime _parseDate(String s) {
    final d = DateTime.tryParse(s);
    if (d == null) return _today();
    return DateTime(d.year, d.month, d.day);
  }
  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
  DateTime dayDate(int index) => planAnchor.add(Duration(days: index));
  void onDayTap(int index) {
    selectedDayIndex.value = index;
    _loadSelectedDayExercises();
  }
  PlanDay? get selectedDay =>
      planDays.isNotEmpty && selectedDayIndex.value < planDays.length
          ? planDays[selectedDayIndex.value]
          : null;
  int exerciseCount(int? dayId) =>
      dayId != null ? (exerciseCounts[dayId] ?? 0) : 0;
  Future<void> pickPlanStartDate() async {
    final ctx = Get.context;
    if (ctx == null) return;
    final initial = planAnchor;
    final picked = await showDatePicker(
      context: ctx,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    final normalized = DateTime(picked.year, picked.month, picked.day);
    if (userPlan.value != null) {
      final up = userPlan.value!;
      final updated = UserPlan(
        id: up.id,
        planId: up.planId,
        versionId: up.versionId,
        startDate: _fmtDate(normalized),
        endDate: up.endDate,
        completedSessions: up.completedSessions,
        currentDayIndex: up.currentDayIndex,
      );
      await _db.updateUserPlan(updated);
      userPlan.value = updated;
      selectedDayIndex.value =
          _calcTodayIndex(updated.startDate, planDays.length);
      successToast('Plan start date updated');
    } else {
      planStartPreview.value = normalized;
      successToast('First day moved to ${_fmtDisplay(normalized)}');
    }
    await _loadSelectedDayExercises();
  }
  String _fmtDisplay(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
  Future<void> startPlan() async {
    if (planDays.isEmpty) return;
    final startStr = _fmtDate(planAnchor);
    final up = UserPlan(
      planId: planId,
      versionId: versionId,
      startDate: startStr,
    );
    final id = await _db.insertUserPlan(up);
    userPlan.value = UserPlan(
      id: id,
      planId: planId,
      versionId: versionId,
      startDate: startStr,
    );
    planStartPreview.value = null;
    selectedDayIndex.value = _calcTodayIndex(startStr, planDays.length);
    await _loadSelectedDayExercises();
    final day = selectedDay;
    if (day != null && day.isRestDay == 0) {
      await _goToSession(day);
    } else {
      successToast('Plan started! Today is a rest day in this plan.');
    }
  }
  void onWorkoutCardTap() {
    final day = selectedDay;
    if (day == null || day.isRestDay == 1) return;
    _goToSession(day);
  }
  void onExercisePreviewTap(int exerciseId) {
    Get.toNamed('/exercise_detail',
        arguments: {'exerciseId': exerciseId})?.then((r) {
      if (r == true) _loadSelectedDayExercises();
    });
  }
  Future<void> _goToSession(PlanDay day) async {
    if (day.id == null) return;
    final rows = await _db.getPlanDayExercisesWithDetails(day.id!);
    if (rows.isEmpty) {
      errorToast('No exercises for this day');
      return;
    }
    final dayId = day.id!;
    final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
    if (Get.isRegistered<FitForgeSessionLogic>()) {
      final s = Get.find<FitForgeSessionLogic>();
      if (s.planId == planId && s.dayId == dayId) {
        svc.navigateToPlanSession();
        return;
      }
    }
    final hasEmpty = svc.hasActiveEmptyWorkout.value;
    final hasPlan = svc.hasActivePlanWorkout.value &&
        Get.isRegistered<FitForgeSessionLogic>();
    if (hasEmpty || hasPlan) {
      final choice = await Get.dialog<_WorkoutConflictChoice>(
        AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Workout in progress',
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            _planStartConflictBody(hasEmpty, hasPlan),
            style: const TextStyle(color: textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Get.back(result: _WorkoutConflictChoice.cancel),
              child: const Text(
                'Cancel',
                style: TextStyle(color: textSecondary),
              ),
            ),
            TextButton(
              onPressed: () =>
                  Get.back(result: _WorkoutConflictChoice.continuePrevious),
              child: const Text(
                'Continue previous',
                style: TextStyle(color: primaryColor),
              ),
            ),
            TextButton(
              onPressed: () =>
                  Get.back(result: _WorkoutConflictChoice.startNew),
              child: const Text(
                'Start new',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
      if (choice == null || choice == _WorkoutConflictChoice.cancel) {
        return;
      }
      if (choice == _WorkoutConflictChoice.continuePrevious) {
        if (hasEmpty) {
          svc.navigateToEmptySession();
        } else {
          svc.navigateToPlanSession();
        }
        return;
      }
      await svc.stashRecoverableBeforeDiscard();
      svc.discardAllActiveWorkouts();
    }
    final draftId = svc.generateDraftId();
    Get.toNamed('/session', arguments: {
      'dayId': dayId,
      'planId': planId,
      'sessionName': day.dayName,
      'exercises': rows,
      'draftId': draftId,
    });
  }
  String _planStartConflictBody(bool hasEmpty, bool hasPlan) {
    if (hasEmpty && !hasPlan) {
      return 'You have an empty workout in progress. Continue it, or start this plan session? Your empty workout will be discarded if you start new.';
    }
    if (hasPlan && Get.isRegistered<FitForgeSessionLogic>()) {
      final name = Get.find<FitForgeSessionLogic>().sessionName.value;
      return 'You have "$name" in progress from your training plan. Continue it, or start this session instead?';
    }
    return 'You have a workout in progress. Continue it or start this session?';
  }
  void onPostponeTap() {
    successToast("Today's training postponed to tomorrow");
  }
  String weekDayLabel(int index) {
    final date = dayDate(index);
    if (date == _today()) return 'Today';
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return labels[(date.weekday - 1) % 7];
  }
  String dateLabel(int index) => dayDate(index).day.toString();
  String monthLabel(int index) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[dayDate(index).month - 1];
  }
  String scheduleSubtitle() {
    final total = planDays.length;
    final train = planDays.where((d) => d.isRestDay == 0).length;
    final start = _fmtDisplay(planAnchor);
    if (isNewPlan) {
      return '$total days · $train sessions · Starts $start';
    }
    return '$total days · $train sessions · Anchor $start';
  }
  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
enum _WorkoutConflictChoice { cancel, continuePrevious, startNew }
