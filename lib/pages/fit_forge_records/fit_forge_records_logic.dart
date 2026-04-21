import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../services/fit_forge_active_empty_workout_service.dart';
import '../../services/fit_forge_recoverable_workout_snapshot.dart';
class FitForgeRecordsLogic extends GetxController {
  final _db = Get.find<FitForgeDatabase>();
  late final FitForgeActiveEmptyWorkoutService _workoutSvc;
  final trainingOnlyMode = false.obs;
  final completedSessions = <TrainingSession>[].obs;
  final isLoading = true.obs;
  void syncFromRouteArguments() {
    final args = Get.arguments;
    final only = args is Map && args['trainingOnly'] == true;
    trainingOnlyMode.value = only;
  }
  @override
  void onInit() {
    super.onInit();
    _workoutSvc = Get.find<FitForgeActiveEmptyWorkoutService>();
  }
  @override
  void onReady() {
    super.onReady();
    reloadLists();
  }
  Future<void> reloadLists() async {
    isLoading.value = true;
    try {
      final list = await _db.getTrainingSessions();
      completedSessions.assignAll(list);
      await _workoutSvc.refreshDraftsFromDb();
    } finally {
      isLoading.value = false;
    }
  }
  String formatSessionSubtitle(TrainingSession s) {
    final datePart = _formatShortDateTime(s.createdAt);
    final dur = _formatDuration(s.durationSeconds);
    final cal = s.caloriesBurned > 0 ? '${s.caloriesBurned} kcal' : '—';
    return '$datePart · $dur · $cal';
  }
  String formatDraftSubtitle(FitForgeWorkoutDraftRow row) {
    final datePart = _formatMs(row.updatedAtMs);
    final dur = _formatDuration(row.snapshot.elapsedSeconds);
    final kind = row.snapshot.kind == RecoverableWorkoutKind.plan
        ? 'Plan'
        : 'Empty';
    return '$datePart · $dur · $kind';
  }
  void onCompletedTap(TrainingSession session) {
    final id = session.id;
    if (id == null) return;
    Get.toNamed(
      '/record_detail',
      arguments: {'sessionId': id},
    );
  }
  Future<void> onDraftTap(BuildContext context, String draftId) async {
    await _workoutSvc.tryRestoreDraft(context, draftId);
    await reloadLists();
  }
  static String _formatDuration(int secs) {
    if (secs <= 0) return '—';
    final m = secs ~/ 60;
    final r = secs % 60;
    if (m == 0) return '${secs}s';
    if (m < 60) return r > 0 ? '${m}m ${r}s' : '${m}m';
    return '${m ~/ 60}h ${m % 60}m';
  }
  static String _formatShortDateTime(String iso) {
    if (iso.isEmpty) return '—';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final mon = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][dt.month - 1];
      final h = dt.hour.toString().padLeft(2, '0');
      final min = dt.minute.toString().padLeft(2, '0');
      return '$mon ${dt.day}, $h:$min';
    } catch (_) {
      return iso;
    }
  }
  static String _formatMs(int ms) {
    if (ms <= 0) return '—';
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(ms).toLocal();
      final mon = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][dt.month - 1];
      final h = dt.hour.toString().padLeft(2, '0');
      final min = dt.minute.toString().padLeft(2, '0');
      return '$mon ${dt.day}, $h:$min';
    } catch (_) {
      return '—';
    }
  }
}
