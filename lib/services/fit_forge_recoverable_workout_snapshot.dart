import '../db_fit_forge/db_fit_forge_entity.dart';
enum RecoverableWorkoutKind { empty, plan }
RecoverableWorkoutKind recoverableKindFromString(String raw) {
  for (final k in RecoverableWorkoutKind.values) {
    if (k.name == raw) return k;
  }
  return RecoverableWorkoutKind.empty;
}
Exercise copyExerciseForRecovery(Exercise e) => Exercise(
      id: e.id,
      name: e.name,
      category: e.category,
      subCategory: e.subCategory,
      equipmentType: e.equipmentType,
      difficulty: e.difficulty,
      popularity: e.popularity,
      imageUrl: e.imageUrl,
      videoUrl: e.videoUrl,
      keyPoints: e.keyPoints,
      precautions: e.precautions,
      primaryMuscles: e.primaryMuscles,
      secondaryMuscles: e.secondaryMuscles,
      recordType: e.recordType,
      isCustom: e.isCustom,
      userNote: e.userNote,
    );
class RecoverableSetSnapshot {
  final String kg;
  final String reps;
  final bool isDone;
  const RecoverableSetSnapshot({
    required this.kg,
    required this.reps,
    required this.isDone,
  });
  Map<String, dynamic> toJson() => {
        'kg': kg,
        'reps': reps,
        'isDone': isDone,
      };
  factory RecoverableSetSnapshot.fromJson(Map<String, dynamic> j) {
    return RecoverableSetSnapshot(
      kg: j['kg'] as String? ?? '',
      reps: j['reps'] as String? ?? '',
      isDone: j['isDone'] as bool? ?? false,
    );
  }
}
class RecoverableExerciseSnapshot {
  final Exercise exercise;
  final bool isExpanded;
  final String? weightFeeling;
  final String? note;
  final List<RecoverableSetSnapshot> sets;
  const RecoverableExerciseSnapshot({
    required this.exercise,
    required this.isExpanded,
    this.weightFeeling,
    this.note,
    required this.sets,
  });
  Map<String, dynamic> toJson() => {
        'exercise': exercise.toMap(),
        'isExpanded': isExpanded,
        'weightFeeling': weightFeeling,
        'note': note,
        'sets': sets.map((s) => s.toJson()).toList(),
      };
  factory RecoverableExerciseSnapshot.fromJson(Map<String, dynamic> j) {
    final exRaw = j['exercise'];
    final exercise = exRaw is Map<String, dynamic>
        ? Exercise.fromMap(exRaw)
        : Exercise(
            name: '',
            category: '',
            equipmentType: '',
            recordType: 'weight_reps',
          );
    final setsRaw = j['sets'] as List<dynamic>? ?? [];
    return RecoverableExerciseSnapshot(
      exercise: exercise,
      isExpanded: j['isExpanded'] as bool? ?? true,
      weightFeeling: j['weightFeeling'] as String?,
      note: j['note'] as String?,
      sets: setsRaw
          .map((e) => RecoverableSetSnapshot.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
class RecoverableWorkoutSnapshot {
  final RecoverableWorkoutKind kind;
  final String displayTitle;
  final int elapsedSeconds;
  final bool resumeTimerRunning;
  final List<RecoverableExerciseSnapshot> exercises;
  final int? planId;
  final int? dayId;
  const RecoverableWorkoutSnapshot({
    required this.kind,
    required this.displayTitle,
    required this.elapsedSeconds,
    required this.resumeTimerRunning,
    required this.exercises,
    this.planId,
    this.dayId,
  });
  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'displayTitle': displayTitle,
        'elapsedSeconds': elapsedSeconds,
        'resumeTimerRunning': resumeTimerRunning,
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'planId': planId,
        'dayId': dayId,
      };
  factory RecoverableWorkoutSnapshot.fromJson(Map<String, dynamic> j) {
    final exRaw = j['exercises'] as List<dynamic>? ?? [];
    return RecoverableWorkoutSnapshot(
      kind: recoverableKindFromString(j['kind'] as String? ?? 'empty'),
      displayTitle: j['displayTitle'] as String? ?? 'Workout',
      elapsedSeconds: (j['elapsedSeconds'] as num?)?.toInt() ?? 0,
      resumeTimerRunning: j['resumeTimerRunning'] as bool? ?? false,
      exercises: exRaw
          .map((e) => RecoverableExerciseSnapshot.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList(),
      planId: (j['planId'] as num?)?.toInt(),
      dayId: (j['dayId'] as num?)?.toInt(),
    );
  }
}
