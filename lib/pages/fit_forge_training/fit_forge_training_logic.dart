import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../main.dart';
import '../../services/fit_forge_active_empty_workout_service.dart';
import '../fit_forge_session/fit_forge_session_logic.dart';
class FitForgeTrainingLogic extends GetxController {
  final _db = Get.find<FitForgeDatabase>();
  final selectedGoal = 0.obs;
  final selectedGender = 0.obs;
  final isLoading = false.obs;
  final plans = <TrainingPlan>[].obs;
  static const _goals = ['muscle', 'fat_loss'];
  static const _genderKeys = ['male', 'female'];
  @override
  void onInit() {
    super.onInit();
    _loadPlans();
    if (Get.isRegistered<FitForgeActiveEmptyWorkoutService>()) {
      unawaited(Get.find<FitForgeActiveEmptyWorkoutService>().refreshDraftsFromDb());
    }
  }
  Future<void> _loadPlans() async {
    isLoading.value = true;
    try {
      final goal = _goals[selectedGoal.value];
      final gender = _genderKeys[selectedGender.value];
      final all =
          await _db.getTrainingPlansByGoalAndGender(goal, gender);
      plans.assignAll(all);
    } finally {
      isLoading.value = false;
    }
  }
  void onGoalTap(int index) {
    selectedGoal.value = index;
    _loadPlans();
  }
  void onGenderTap(int index) {
    selectedGender.value = index;
    _loadPlans();
  }
  void onPlanCardTap(int planId) {
    Get.toNamed('/plan_intro', arguments: {'planId': planId});
  }
  Future<void> onEmptySessionTap() async {
    final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
    final ctx = Get.context;
    if (ctx == null) return;
    if (svc.hasActivePlanWorkout.value &&
        Get.isRegistered<FitForgeSessionLogic>()) {
      final planName =
          Get.find<FitForgeSessionLogic>().sessionName.value;
      showDialog<void>(
        context: ctx,
        builder: (_) => AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Workout in progress',
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'You have "$planName" in progress from your training plan. Continue it or start a new empty workout?',
            style: const TextStyle(color: textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back<void>(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Get.back<void>();
                svc.navigateToPlanSession();
              },
              child: const Text(
                'Continue plan',
                style: TextStyle(color: primaryColor),
              ),
            ),
            TextButton(
              onPressed: () async {
                Get.back<void>();
                await svc.stashRecoverableBeforeDiscard();
                svc.discardAllActiveWorkouts();
                svc.ensureSessionLogicRegistered();
                svc.sessionLogic.resetToFreshWorkout();
                svc.assignNewDraftIdForEmptySession();
                svc.markActive();
                svc.popUntilTab();
                await svc.persistActiveDraftNow();
                Get.toNamed('/empty_session');
              },
              child: const Text(
                'Start empty',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }
    if (svc.hasActiveEmptyWorkout.value) {
      showDialog<void>(
        context: ctx,
        builder: (_) => AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Workout in progress',
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'You already have an empty workout in progress. Continue it or start a new one?',
            style: TextStyle(color: textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back<void>(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Get.back<void>();
                svc.navigateToEmptySession();
              },
              child: const Text(
                'Continue',
                style: TextStyle(color: primaryColor),
              ),
            ),
            TextButton(
              onPressed: () async {
                Get.back<void>();
                await svc.stashRecoverableBeforeDiscard();
                svc.discardAllActiveWorkouts();
                svc.ensureSessionLogicRegistered();
                svc.sessionLogic.resetToFreshWorkout();
                svc.assignNewDraftIdForEmptySession();
                svc.markActive();
                svc.popUntilTab();
                await svc.persistActiveDraftNow();
                Get.toNamed('/empty_session');
              },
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
      return;
    }
    svc.ensureSessionLogicRegistered();
    svc.sessionLogic.resetToFreshWorkout();
    svc.assignNewDraftIdForEmptySession();
    svc.markActive();
    await svc.persistActiveDraftNow();
    Get.toNamed('/empty_session');
  }
  Map<String, List<TrainingPlan>> get groupedPlans {
    final grouped = <String, List<TrainingPlan>>{};
    for (final p in plans) {
      grouped.putIfAbsent(_toTitle(p.difficulty), () => []).add(p);
    }
    return grouped;
  }
  String _toTitle(String s) => s
      .split(' ')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
  Future<void> onRecoverableDraftTap(String draftId) async {
    final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
    final ctx = Get.context;
    if (ctx == null) return;
    await svc.tryRestoreDraft(ctx, draftId);
  }
  Future<void> onRecoverableDraftDismissed(String draftId) async {
    final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
    await svc.deletePersistedDraft(draftId);
  }
}
