import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/fit_forge_rest_countdown_dialog.dart';
import '../../components/text_field.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../main.dart';
import '../../utils/index.dart';
import '../../services/fit_forge_active_empty_workout_service.dart';
import '../../services/fit_forge_recoverable_workout_snapshot.dart';
import 'fit_forge_rest_countdown_capable.dart';
double? _sqlRealToDouble(Object? v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}
class SetRowData {
  final kgController = TextEditingController();
  final repsController = TextEditingController();
  final isDone = false.obs;
  SetRowData({String kg = '', String reps = ''}) {
    kgController.text = kg;
    repsController.text = reps;
  }
  void dispose() {
    kgController.dispose();
    repsController.dispose();
  }
  String get kg => kgController.text;
  String get reps => repsController.text;
}
class SessionExerciseCard {
  Exercise exercise;
  final sets = <SetRowData>[].obs;
  final isExpanded = true.obs;
  String? weightFeeling;
  String? note;
  SessionExerciseCard({
    required this.exercise,
    int defaultSets = 3,
    bool initiallyExpanded = true,
    int? defaultRepsPerSet,
    double? defaultWeightPerSet,
  }) {
    isExpanded.value = initiallyExpanded;
    for (int i = 0; i < defaultSets; i++) {
      sets.add(SetRowData(
        reps: defaultRepsPerSet != null ? defaultRepsPerSet.toString() : '',
        kg: defaultWeightPerSet != null
            ? defaultWeightPerSet.toStringAsFixed(1)
            : '',
      ));
    }
  }
  SessionExerciseCard.restore({
    required this.exercise,
    required bool initiallyExpanded,
    this.weightFeeling,
    this.note,
    required List<RecoverableSetSnapshot> restoredSets,
  }) {
    isExpanded.value = initiallyExpanded;
    for (final r in restoredSets) {
      final row = SetRowData(kg: r.kg, reps: r.reps);
      row.isDone.value = r.isDone;
      sets.add(row);
    }
  }
  void dispose() {
    for (final s in sets) {
      s.dispose();
    }
  }
}
class FitForgeSessionLogic extends GetxController
    implements FitForgeRestCountdownCapable {
  final _db = Get.find<FitForgeDatabase>();
  final sessionName = 'Workout'.obs;
  final timerText = '00:00:00'.obs;
  final exerciseCards = <SessionExerciseCard>[].obs;
  String draftId = '';
  @override
  final isResting = false.obs;
  final isRestDialogOpen = false.obs;
  @override
  final restSecondsLeft = 60.obs;
  @override
  final restTargetSeconds = 60.obs;
  final int restTotalSeconds = 60;
  int? _pendingRestExerciseIndex;
  int? _pendingRestSetIndex;
  Timer? _sessionTimer;
  Timer? _restTimer;
  final elapsedSeconds = 0.obs;
  final isSessionTimerRunning = false.obs;
  late int planId;
  late int dayId;
  void _updateTimerTextFromElapsed() {
    final e = elapsedSeconds.value;
    final h = e ~/ 3600;
    final m = (e % 3600) ~/ 60;
    final s = e % 60;
    timerText.value =
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
  void _tickSessionTimer() {
    elapsedSeconds.value++;
    _updateTimerTextFromElapsed();
  }
  void _pauseSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
    isSessionTimerRunning.value = false;
  }
  void _resumeSessionTimer() {
    if (isSessionTimerRunning.value) return;
    _sessionTimer?.cancel();
    _sessionTimer =
        Timer.periodic(const Duration(seconds: 1), (_) => _tickSessionTimer());
    isSessionTimerRunning.value = true;
  }
  void toggleSessionTimer() {
    if (isSessionTimerRunning.value) {
      _pauseSessionTimer();
    } else {
      _resumeSessionTimer();
    }
  }
  void resetSessionTimer() {
    _pauseSessionTimer();
    elapsedSeconds.value = 0;
    _updateTimerTextFromElapsed();
  }
  void applySessionElapsedSeconds(int total) {
    elapsedSeconds.value = total.clamp(0, 864000);
    _updateTimerTextFromElapsed();
  }
  void restoreFromRecoverableSnapshot(RecoverableWorkoutSnapshot s) {
    if (s.kind != RecoverableWorkoutKind.plan) return;
    final pid = s.planId;
    final did = s.dayId;
    if (pid == null || did == null) return;
    _sessionTimer?.cancel();
    _sessionTimer = null;
    _restTimer?.cancel();
    _restTimer = null;
    isResting.value = false;
    isRestDialogOpen.value = false;
    _pendingRestExerciseIndex = null;
    _pendingRestSetIndex = null;
    for (final card in exerciseCards) {
      card.dispose();
    }
    exerciseCards.clear();
    planId = pid;
    dayId = did;
    sessionName.value = s.displayTitle;
    elapsedSeconds.value = s.elapsedSeconds.clamp(0, 864000);
    _updateTimerTextFromElapsed();
    for (final ex in s.exercises) {
      exerciseCards.add(SessionExerciseCard.restore(
        exercise: ex.exercise,
        initiallyExpanded: ex.isExpanded,
        weightFeeling: ex.weightFeeling,
        note: ex.note,
        restoredSets: ex.sets,
      ));
    }
    if (s.resumeTimerRunning) {
      _resumeSessionTimer();
    } else {
      isSessionTimerRunning.value = false;
    }
    exerciseCards.refresh();
  }
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    planId = args['planId'] as int? ?? 0;
    dayId = args['dayId'] as int? ?? 0;
    sessionName.value = args['sessionName'] as String? ?? 'Workout';
    final exercisesData = args['exercises'] as List<dynamic>? ?? [];
    _buildExerciseCards(exercisesData);
    _updateTimerTextFromElapsed();
    draftId = args['draftId'] as String? ?? '';
    if (Get.isRegistered<FitForgeActiveEmptyWorkoutService>()) {
      final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
      if (draftId.isNotEmpty) {
        svc.syncActiveDraftId(draftId);
      }
      svc.markPlanSessionActive();
    }
  }
  void _buildExerciseCards(List<dynamic> data) {
    exerciseCards.clear();
    for (final row in data) {
      final map = row as Map<String, dynamic>;
      final exercise = Exercise(
        id: map['exercise_id'] as int?,
        name: map['name'] as String? ?? '',
        category: map['category'] as String? ?? '',
        equipmentType: map['equipment_type'] as String? ?? '',
        recordType: map['record_type'] as String? ?? 'weight_reps',
        primaryMuscles: map['primary_muscles'] as String?,
        keyPoints: map['key_points'] as String?,
        imageUrl: map['image_url'] as String?,
      );
      final defaultSets = map['default_sets'] as int? ?? 3;
      final defaultReps = map['default_reps'] as int?;
      final defaultWeight = _sqlRealToDouble(map['default_weight']);
      exerciseCards.add(SessionExerciseCard(
        exercise: exercise,
        defaultSets: defaultSets,
        initiallyExpanded: false,
        defaultRepsPerSet: defaultReps,
        defaultWeightPerSet: defaultWeight,
      ));
    }
  }
  void onEditSessionDuration(BuildContext context) {
    final e = elapsedSeconds.value;
    var hourStr = (e ~/ 3600).toString();
    var minStr = ((e % 3600) ~/ 60).toString();
    var secStr = (e % 60).toString();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Edit duration',
            style: TextStyle(color: textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Hours',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        MyTextField(
                          value: hourStr,
                          onChange: (v) => setSt(() => hourStr = v),
                          keyboardType: TextInputType.number,
                          isInteger: true,
                          textAlign: TextAlign.center,
                          hintText: '0',
                          textStyle: const TextStyle(
                            color: textPrimary,
                            fontSize: 14,
                          ),
                          bgColor: surfaceColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Minutes',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        MyTextField(
                          value: minStr,
                          onChange: (v) => setSt(() => minStr = v),
                          keyboardType: TextInputType.number,
                          isInteger: true,
                          textAlign: TextAlign.center,
                          hintText: '0',
                          textStyle: const TextStyle(
                            color: textPrimary,
                            fontSize: 14,
                          ),
                          bgColor: surfaceColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Seconds',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        MyTextField(
                          value: secStr,
                          onChange: (v) => setSt(() => secStr = v),
                          keyboardType: TextInputType.number,
                          isInteger: true,
                          textAlign: TextAlign.center,
                          hintText: '0',
                          textStyle: const TextStyle(
                            color: textPrimary,
                            fontSize: 14,
                          ),
                          bgColor: surfaceColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                final h = int.tryParse(hourStr.trim()) ?? 0;
                final m = int.tryParse(minStr.trim()) ?? 0;
                final s = int.tryParse(secStr.trim()) ?? 0;
                if (h < 0 || m < 0 || s < 0 || m > 59 || s > 59) {
                  errorToast('Invalid time');
                  return;
                }
                applySessionElapsedSeconds(h * 3600 + m * 60 + s);
                Get.back();
              },
              child: const Text(
                'Save',
                style: TextStyle(color: primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
  void prepareRestCountdown(int exerciseIndex, int setIndex) {
    _resumeSessionTimer();
    _pendingRestExerciseIndex = exerciseIndex;
    _pendingRestSetIndex = setIndex;
    _startRestTimer();
  }
  void setRestDialogOpen(bool open) {
    isRestDialogOpen.value = open;
  }
  void presentRestCountdownDialogIfActive(BuildContext context) {
    final ei = _pendingRestExerciseIndex;
    final si = _pendingRestSetIndex;
    if (ei == null ||
        si == null ||
        !isResting.value ||
        ei < 0 ||
        ei >= exerciseCards.length) {
      return;
    }
    setRestDialogOpen(true);
    final card = exerciseCards[ei];
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => FitForgeRestCountdownDialog(
        logic: this,
        exerciseTitle: _exerciseDisplayTitle(card.exercise.name),
        currentSet: si + 1,
        totalSets: card.sets.length,
      ),
    ).whenComplete(() => setRestDialogOpen(false));
  }
  String _exerciseDisplayTitle(String s) => s
      .split(' ')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
  @override
  void markPendingSetDone() {
    final ei = _pendingRestExerciseIndex;
    final si = _pendingRestSetIndex;
    if (ei == null || si == null) return;
    exerciseCards[ei].sets[si].isDone.value = true;
    onSkipRest();
  }
  void onUnmarkSetDone(int exerciseIndex, int setIndex) {
    exerciseCards[exerciseIndex].sets[setIndex].isDone.value = false;
    _pendingRestExerciseIndex = null;
    _pendingRestSetIndex = null;
    onSkipRest();
  }
  @override
  void adjustRestSeconds(int delta) {
    if (!isResting.value) return;
    if (delta < 0) {
      restSecondsLeft.value =
          (restSecondsLeft.value + delta).clamp(1, 9999);
    } else {
      restSecondsLeft.value += delta;
      restTargetSeconds.value += delta;
    }
  }
  void _startRestTimer() {
    _restTimer?.cancel();
    isResting.value = true;
    restTargetSeconds.value = restTotalSeconds;
    restSecondsLeft.value = restTargetSeconds.value;
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (restSecondsLeft.value <= 1) {
        t.cancel();
        _restTimer = null;
        final ei = _pendingRestExerciseIndex;
        final si = _pendingRestSetIndex;
        if (ei != null &&
            si != null &&
            ei < exerciseCards.length &&
            si < exerciseCards[ei].sets.length) {
          exerciseCards[ei].sets[si].isDone.value = true;
        }
        onSkipRest();
      } else {
        restSecondsLeft.value--;
      }
    });
  }
  void onSkipRest() {
    _restTimer?.cancel();
    _restTimer = null;
    isResting.value = false;
    _pendingRestExerciseIndex = null;
    _pendingRestSetIndex = null;
  }
  void onAddSet(int exerciseIndex) {
    exerciseCards[exerciseIndex].sets.add(SetRowData());
  }
  void onDeleteSet(int exerciseIndex, int setIndex) {
    final card = exerciseCards[exerciseIndex];
    if (card.sets.length <= 1) return;
    card.sets[setIndex].dispose();
    card.sets.removeAt(setIndex);
  }
  void onAddExerciseTap() {
    Get.toNamed(
      '/exercises',
      arguments: {'selectionMode': true},
    )?.then((result) {
      if (result is Exercise) {
        exerciseCards.add(SessionExerciseCard(
          exercise: result,
          initiallyExpanded: false,
        ));
      }
    });
  }
  void onEditSessionName(BuildContext context) {
    final ctrl = TextEditingController(text: sessionName.value);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('Edit Name',
            style: TextStyle(color: textPrimary)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: textPrimary),
          decoration: const InputDecoration(
            hintText: 'Workout name',
            hintStyle: TextStyle(color: textSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel',
                style: TextStyle(color: textSecondary)),
          ),
          TextButton(
            onPressed: () {
              sessionName.value = ctrl.text.trim().isEmpty
                  ? sessionName.value
                  : ctrl.text.trim();
              Get.back();
              ctrl.dispose();
            },
            child: const Text('Save',
                style: TextStyle(color: primaryColor)),
          ),
        ],
      ),
    );
  }
  void openExerciseDetail(int exerciseId) {
    Get.toNamed(
      '/exercise_detail',
      arguments: {'exerciseId': exerciseId},
    )?.then((r) {
      if (r == true) reloadExerciseMetadataFromDb();
    });
  }
  Future<void> reloadExerciseMetadataFromDb() async {
    for (final card in exerciseCards) {
      final id = card.exercise.id;
      if (id == null) continue;
      final ex = await _db.getExerciseById(id);
      if (ex != null) {
        card.exercise = ex;
      }
    }
    exerciseCards.refresh();
  }
  void onEndWorkoutTap(BuildContext context) {
    final wasRunning = isSessionTimerRunning.value;
    if (wasRunning) {
      _pauseSessionTimer();
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('End Workout',
            style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700)),
        content: Text(
          'Save this workout? (${timerText.value} elapsed)',
          style: const TextStyle(color: textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              if (wasRunning) {
                _resumeSessionTimer();
              }
            },
            child: const Text('Continue',
                style: TextStyle(color: textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _saveAndFinish();
            },
            child: const Text('Save & End',
                style: TextStyle(
                    color: primaryColor, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
  Future<void> _saveAndFinish() async {
    try {
      final sessionId = await _db.insertTrainingSession(TrainingSession(
        sessionName: sessionName.value,
        createdAt: DateTime.now().toIso8601String(),
        durationSeconds: elapsedSeconds.value,
        planId: planId > 0 ? planId : null,
        dayId: dayId > 0 ? dayId : null,
      ));
      if (sessionId <= 0) {
        errorToast('Failed to save workout');
        return;
      }
      for (int i = 0; i < exerciseCards.length; i++) {
        final card = exerciseCards[i];
        if (card.exercise.id == null) continue;
        final seId = await _db.insertSessionExercise(SessionExercise(
          sessionId: sessionId,
          exerciseId: card.exercise.id!,
          orderIndex: i,
          weightFeeling: card.weightFeeling,
          exerciseNote: card.note,
        ));
        if (seId <= 0) continue;
        for (int j = 0; j < card.sets.length; j++) {
          final set = card.sets[j];
          final weight = double.tryParse(set.kg);
          final reps = int.tryParse(set.reps);
          await _db.insertExerciseSet(ExerciseSet(
            sessionExerciseId: seId,
            setNumber: j + 1,
            weight: weight,
            reps: reps,
            isCompleted: set.isDone.value ? 1 : 0,
          ));
        }
      }
      successToast('Workout saved!');
      final consumedDraft = draftId;
      if (Get.isRegistered<FitForgeActiveEmptyWorkoutService>()) {
        final svc = Get.find<FitForgeActiveEmptyWorkoutService>();
        await svc.onDraftConsumed(consumedDraft);
        svc.onPlanSessionSavedOrDiscarded();
      }
      Get.offNamedUntil(
        '/record_detail',
        (route) => route.settings.name == '/tab',
        arguments: {'sessionId': sessionId},
      );
    } catch (e) {
      errorToast('Error saving workout: $e');
    }
  }
  @override
  void onClose() {
    _sessionTimer?.cancel();
    _restTimer?.cancel();
    for (final card in exerciseCards) {
      card.dispose();
    }
    super.onClose();
  }
}
