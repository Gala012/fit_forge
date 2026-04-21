import 'package:get/get.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
class RecordExerciseItem {
  final SessionExercise sessionExercise;
  final Exercise exercise;
  final List<ExerciseSet> sets;
  RecordExerciseItem({
    required this.sessionExercise,
    required this.exercise,
    required this.sets,
  });
  List<ExerciseSet> get completedSets =>
      sets.where((s) => s.isCompleted == 1).toList();
  double get totalVolume =>
      completedSets.fold(0.0, (sum, s) => sum + (s.weight ?? 0) * (s.reps ?? 0));
  double get maxWeight => completedSets.isEmpty
      ? 0
      : completedSets.map((s) => s.weight ?? 0.0).reduce((a, b) => a > b ? a : b);
}
class FitForgeRecordDetailLogic extends GetxController {
  final session = Rxn<TrainingSession>();
  final exerciseItems = <RecordExerciseItem>[].obs;
  final isLoading = true.obs;
  @override
  void onInit() {
    super.onInit();
    _loadData();
  }
  Future<void> _loadData() async {
    try {
      final args = Get.arguments;
      if (args is Map && args['sessionId'] != null) {
        await _loadFromDb(args['sessionId'] as int);
      }
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> _loadFromDb(int sessionId) async {
    final db = Get.find<FitForgeDatabase>();
    session.value = await db.getTrainingSessionById(sessionId);
    if (session.value == null) return;
    final sessionExercises = await db.getSessionExercises(sessionId);
    final items = <RecordExerciseItem>[];
    for (final se in sessionExercises) {
      final exercise = await db.getExerciseById(se.exerciseId);
      final sets = await db.getExerciseSets(se.id!);
      if (exercise != null) {
        items.add(RecordExerciseItem(
          sessionExercise: se,
          exercise: exercise,
          sets: sets,
        ));
      }
    }
    exerciseItems.value = items;
  }
  int get totalSets =>
      exerciseItems.fold(0, (sum, e) => sum + e.completedSets.length);
  double get totalVolume =>
      exerciseItems.fold(0.0, (sum, e) => sum + e.totalVolume);
  String get formattedDuration {
    final secs = session.value?.durationSeconds ?? 0;
    if (secs == 0) return '-';
    final mins = secs ~/ 60;
    final remaining = secs % 60;
    if (mins == 0) return '${secs}s';
    if (mins < 60) return remaining > 0 ? '${mins}m ${remaining}s' : '${mins}m';
    return '${mins ~/ 60}h ${mins % 60}m';
  }
  String get formattedDate {
    final raw = session.value?.createdAt ?? '';
    if (raw.isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return raw;
    }
  }
  String get formattedTime {
    final raw = session.value?.createdAt ?? '';
    if (raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return '';
    }
  }
}
