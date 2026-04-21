import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../db_fit_forge/data.dart';
import '../main.dart';
import '../pages/fit_forge_empty_session/fit_forge_empty_session_logic.dart';
import '../pages/fit_forge_session/fit_forge_session_logic.dart';
import 'fit_forge_recoverable_workout_snapshot.dart';
class FitForgeWorkoutDraftRow {
  final String id;
  final RecoverableWorkoutSnapshot snapshot;
  final int updatedAtMs;
  FitForgeWorkoutDraftRow({
    required this.id,
    required this.snapshot,
    required this.updatedAtMs,
  });
}
class FitForgeActiveEmptyWorkoutService extends GetxService
    with WidgetsBindingObserver {
  FitForgeDatabase get _db => Get.find<FitForgeDatabase>();
  final _rand = Random();
  final hasActiveEmptyWorkout = false.obs;
  final hasActivePlanWorkout = false.obs;
  final activeDraftIdObs = Rxn<String>();
  final persistedDrafts = <FitForgeWorkoutDraftRow>[].obs;
  final routeRevision = 0.obs;
  Timer? _persistTimer;
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _persistTimer =
        Timer.periodic(const Duration(seconds: 25), (_) => persistActiveDraftNow());
 }
  @override
  void onReady() {
    super.onReady();
    refreshDraftsFromDb();
  }
  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _persistTimer?.cancel();
    super.onClose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      persistActiveDraftNow();
    }
  }
  void _deferOverlayMutation(VoidCallback fn) {
    WidgetsBinding.instance.addPostFrameCallback((_) => fn());
  }
  void _bumpRouteRevisionSync() {
    routeRevision.value++;
  }
  void notifyRouteChanged() {
    _deferOverlayMutation(_bumpRouteRevisionSync);
  }
  String generateDraftId() =>
      'd_${DateTime.now().millisecondsSinceEpoch}_${_rand.nextInt(1 << 20)}';
  void syncActiveDraftId(String id) {
    if (id.isEmpty) return;
    _deferOverlayMutation(() {
      activeDraftIdObs.value = id;
    });
  }
  void assignNewDraftIdForEmptySession() {
    ensureSessionLogicRegistered();
    final id = generateDraftId();
    sessionLogic.draftId = id;
    _deferOverlayMutation(() {
      activeDraftIdObs.value = id;
    });
  }
  RecoverableWorkoutSnapshot _snapshotFromEmpty(FitForgeEmptySessionLogic logic) {
    final exercises = <RecoverableExerciseSnapshot>[];
    for (final card in logic.exerciseCards) {
      exercises.add(RecoverableExerciseSnapshot(
        exercise: copyExerciseForRecovery(card.exercise),
        isExpanded: card.isExpanded.value,
        weightFeeling: card.weightFeeling,
        note: card.note,
        sets: card.sets
            .map(
              (row) => RecoverableSetSnapshot(
                kg: row.kg,
                reps: row.reps,
                isDone: row.isDone.value,
              ),
            )
            .toList(),
      ));
    }
    return RecoverableWorkoutSnapshot(
      kind: RecoverableWorkoutKind.empty,
      displayTitle: logic.sessionName.value,
      elapsedSeconds: logic.elapsedSeconds.value,
      resumeTimerRunning: logic.isSessionTimerRunning.value,
      exercises: exercises,
    );
  }
  RecoverableWorkoutSnapshot _snapshotFromPlan(FitForgeSessionLogic logic) {
    final exercises = <RecoverableExerciseSnapshot>[];
    for (final card in logic.exerciseCards) {
      exercises.add(RecoverableExerciseSnapshot(
        exercise: copyExerciseForRecovery(card.exercise),
        isExpanded: card.isExpanded.value,
        weightFeeling: card.weightFeeling,
        note: card.note,
        sets: card.sets
            .map(
              (row) => RecoverableSetSnapshot(
                kg: row.kg,
                reps: row.reps,
                isDone: row.isDone.value,
              ),
            )
            .toList(),
      ));
    }
    return RecoverableWorkoutSnapshot(
      kind: RecoverableWorkoutKind.plan,
      displayTitle: logic.sessionName.value,
      elapsedSeconds: logic.elapsedSeconds.value,
      resumeTimerRunning: logic.isSessionTimerRunning.value,
      exercises: exercises,
      planId: logic.planId,
      dayId: logic.dayId,
    );
  }
  RecoverableWorkoutSnapshot? captureActiveWorkoutSnapshot() {
    if (hasActiveEmptyWorkout.value &&
        Get.isRegistered<FitForgeEmptySessionLogic>()) {
      return _snapshotFromEmpty(Get.find<FitForgeEmptySessionLogic>());
    }
    if (hasActivePlanWorkout.value &&
        Get.isRegistered<FitForgeSessionLogic>()) {
      return _snapshotFromPlan(Get.find<FitForgeSessionLogic>());
    }
    return null;
  }
  String _readDraftIdFromActiveLogic() {
    if (hasActiveEmptyWorkout.value &&
        Get.isRegistered<FitForgeEmptySessionLogic>()) {
      return Get.find<FitForgeEmptySessionLogic>().draftId;
    }
    if (hasActivePlanWorkout.value &&
        Get.isRegistered<FitForgeSessionLogic>()) {
      return Get.find<FitForgeSessionLogic>().draftId;
    }
    return '';
  }
  Future<void> persistActiveDraftNow() async {
    final snap = captureActiveWorkoutSnapshot();
    var id = activeDraftIdObs.value ?? _readDraftIdFromActiveLogic();
    if (snap == null || id.isEmpty) return;
    try {
      await _db.upsertWorkoutDraft(
        id,
        jsonEncode(snap.toJson()),
        DateTime.now().millisecondsSinceEpoch,
      );
      await refreshDraftsFromDb();
    } catch (_) {}
  }
  Future<void> refreshDraftsFromDb() async {
    try {
      final rows = await _db.getAllWorkoutDrafts();
      final list = <FitForgeWorkoutDraftRow>[];
      for (final r in rows) {
        final id = r['id'] as String?;
        final payload = r['payload'] as String?;
        final updated = (r['updated_at'] as int?) ?? 0;
        if (id == null || payload == null) continue;
        try {
          final snap = RecoverableWorkoutSnapshot.fromJson(
            Map<String, dynamic>.from(jsonDecode(payload) as Map),
          );
          list.add(FitForgeWorkoutDraftRow(
            id: id,
            snapshot: snap,
            updatedAtMs: updated,
          ));
        } catch (_) {}
      }
      persistedDrafts.assignAll(list);
    } catch (_) {}
  }
  Future<void> stashRecoverableBeforeDiscard() async {
    final snap = captureActiveWorkoutSnapshot();
    if (snap == null) return;
    var id = _readDraftIdFromActiveLogic();
    if (id.isEmpty) {
      id = generateDraftId();
      if (hasActiveEmptyWorkout.value &&
          Get.isRegistered<FitForgeEmptySessionLogic>()) {
        Get.find<FitForgeEmptySessionLogic>().draftId = id;
      } else if (hasActivePlanWorkout.value &&
          Get.isRegistered<FitForgeSessionLogic>()) {
        Get.find<FitForgeSessionLogic>().draftId = id;
      }
      activeDraftIdObs.value = id;
    }
    try {
      await _db.upsertWorkoutDraft(
        id,
        jsonEncode(snap.toJson()),
        DateTime.now().millisecondsSinceEpoch,
      );
      await refreshDraftsFromDb();
    } catch (_) {}
  }
  Future<RecoverableWorkoutSnapshot?> _loadSnapshotForDraftId(
      String draftId) async {
    final row = await _db.getWorkoutDraftById(draftId);
    if (row == null) return null;
    final payload = row['payload'] as String?;
    if (payload == null) return null;
    try {
      return RecoverableWorkoutSnapshot.fromJson(
        Map<String, dynamic>.from(jsonDecode(payload) as Map),
      );
    } catch (_) {
      return null;
    }
  }
  void _applySnapshotAsActive(RecoverableWorkoutSnapshot snap, String draftId) {
    if (snap.kind == RecoverableWorkoutKind.empty) {
      ensureSessionLogicRegistered();
      sessionLogic.draftId = draftId;
      sessionLogic.restoreFromRecoverableSnapshot(snap);
      markActive();
      popUntilTab();
      Get.toNamed('/empty_session');
    } else {
      ensurePlanSessionLogicRegistered();
      final logic = Get.find<FitForgeSessionLogic>();
      logic.draftId = draftId;
      logic.restoreFromRecoverableSnapshot(snap);
      markPlanSessionActive();
      popUntilTab();
      Get.toNamed('/session');
    }
    _deferOverlayMutation(() {
      activeDraftIdObs.value = draftId;
    });
  }
  Future<void> tryRestoreDraft(BuildContext context, String draftId) async {
    if (draftId.isEmpty) return;
    final isSameInMemory = activeDraftIdObs.value == draftId &&
        (hasActiveEmptyWorkout.value || hasActivePlanWorkout.value);
    if (isSameInMemory) {
      if (hasActiveEmptyWorkout.value) {
        navigateToEmptySession();
      } else {
        navigateToPlanSession();
      }
      return;
    }
    final toRestore = await _loadSnapshotForDraftId(draftId);
    if (!context.mounted) return;
    if (toRestore == null) {
      await refreshDraftsFromDb();
      return;
    }
    final hasConflict =
        hasActiveEmptyWorkout.value || hasActivePlanWorkout.value;
    if (hasConflict) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Switch workout?',
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Your current session will be saved here. You can resume it later.',
            style: TextStyle(color: textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Continue',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
      if (!context.mounted) return;
      if (ok != true) return;
      await persistActiveDraftNow();
      if (!context.mounted) return;
      discardAllActiveWorkouts();
      _applySnapshotAsActive(toRestore, draftId);
      await refreshDraftsFromDb();
      return;
    }
    discardAllActiveWorkouts();
    _applySnapshotAsActive(toRestore, draftId);
    await refreshDraftsFromDb();
  }
  void ensureSessionLogicRegistered() {
    if (!Get.isRegistered<FitForgeEmptySessionLogic>()) {
      Get.put(FitForgeEmptySessionLogic(), permanent: true);
    }
  }
  void ensurePlanSessionLogicRegistered() {
    if (!Get.isRegistered<FitForgeSessionLogic>()) {
      Get.put(FitForgeSessionLogic(), permanent: true);
    }
  }
  FitForgeEmptySessionLogic get sessionLogic =>
      Get.find<FitForgeEmptySessionLogic>();
  void _clearEmptyWorkoutInternal() {
    hasActiveEmptyWorkout.value = false;
    if (Get.isRegistered<FitForgeEmptySessionLogic>()) {
      Get.delete<FitForgeEmptySessionLogic>(force: true);
    }
  }
  void _clearPlanWorkoutInternal() {
    hasActivePlanWorkout.value = false;
    if (Get.isRegistered<FitForgeSessionLogic>()) {
      Get.delete<FitForgeSessionLogic>(force: true);
    }
  }
  void markActive() {
    _clearPlanWorkoutInternal();
    hasActiveEmptyWorkout.value = true;
    notifyRouteChanged();
  }
  void markPlanSessionActive() {
    _deferOverlayMutation(() {
      _clearEmptyWorkoutInternal();
      hasActivePlanWorkout.value = true;
      _bumpRouteRevisionSync();
    });
  }
  void onPlanSessionSavedOrDiscarded() {
    _clearPlanWorkoutInternal();
    activeDraftIdObs.value = null;
    notifyRouteChanged();
  }
  void onSessionSavedOrDiscarded() {
    _clearEmptyWorkoutInternal();
    activeDraftIdObs.value = null;
    notifyRouteChanged();
  }
  Future<void> onDraftConsumed(String draftId) async {
    if (draftId.isEmpty) return;
    if (activeDraftIdObs.value == draftId) {
      activeDraftIdObs.value = null;
    }
    try {
      await _db.deleteWorkoutDraft(draftId);
      await refreshDraftsFromDb();
    } catch (_) {}
  }
  Future<void> deletePersistedDraft(String draftId) async {
    if (draftId.isEmpty) return;
    final wasActive = activeDraftIdObs.value == draftId &&
        (hasActiveEmptyWorkout.value || hasActivePlanWorkout.value);
    if (wasActive) {
      discardAllActiveWorkouts();
      popUntilTab();
    } else if (activeDraftIdObs.value == draftId) {
      activeDraftIdObs.value = null;
    }
    try {
      await _db.deleteWorkoutDraft(draftId);
      await refreshDraftsFromDb();
    } catch (_) {}
  }
  void discardAllActiveWorkouts() {
    _clearPlanWorkoutInternal();
    _clearEmptyWorkoutInternal();
    activeDraftIdObs.value = null;
    notifyRouteChanged();
  }
  void disposePlanSessionForNewWorkout() {
    _clearPlanWorkoutInternal();
    activeDraftIdObs.value = null;
    notifyRouteChanged();
  }
  void popUntilTab() {
    var guard = 0;
    while (guard < 40) {
      if (Get.currentRoute == '/tab') return;
      final ctx = Get.context;
      if (ctx == null || !Navigator.canPop(ctx)) return;
      Get.back();
      guard++;
    }
  }
  void navigateToEmptySession() {
    if (Get.currentRoute == '/empty_session') return;
    var guard = 0;
    while (guard < 40) {
      if (Get.currentRoute == '/empty_session') return;
      if (Get.currentRoute == '/tab') break;
      final ctx = Get.context;
      if (ctx == null || !Navigator.canPop(ctx)) break;
      Get.back();
      guard++;
    }
    if (Get.currentRoute != '/empty_session') {
      Get.toNamed('/empty_session');
    }
  }
  void navigateToPlanSession() {
    if (Get.currentRoute == '/session') return;
    var guard = 0;
    while (guard < 40) {
      if (Get.currentRoute == '/session') return;
      if (Get.currentRoute == '/tab') break;
      final ctx = Get.context;
      if (ctx == null || !Navigator.canPop(ctx)) break;
      Get.back();
      guard++;
    }
    if (Get.currentRoute != '/session') {
      Get.toNamed('/session');
    }
  }
}
