import 'package:get/get.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../utils/index.dart';
class FitForgePlanIntroLogic extends GetxController {
  final _db = Get.find<FitForgeDatabase>();
  final plan = Rxn<TrainingPlan>();
  final versions = <PlanVersion>[].obs;
  final isVersionSheetOpen = false.obs;
  final selectedVersionIndex = 0.obs;
  final isLoading = true.obs;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    final planId = args?['planId'] as int?;
    if (planId != null) _loadPlan(planId);
  }
  Future<void> _loadPlan(int planId) async {
    isLoading.value = true;
    try {
      final p = await _db.getTrainingPlanById(planId);
      plan.value = p;
      if (p != null) {
        final vs = await _db.getPlanVersions(planId);
        versions.assignAll(vs);
      }
    } finally {
      isLoading.value = false;
    }
  }
  void onGeneratePlanTap() {
    if (versions.isEmpty) {
      errorToast('No versions available');
      return;
    }
    isVersionSheetOpen.value = true;
  }
  void onVersionSelect(int index) => selectedVersionIndex.value = index;
  void onVersionConfirm() {
    isVersionSheetOpen.value = false;
    if (versions.isEmpty) return;
    final version = versions[selectedVersionIndex.value];
    Get.toNamed('/plan_detail', arguments: {
      'planId': plan.value!.id,
      'versionId': version.id,
      'planName': plan.value!.name,
      'versionName': version.versionName,
    });
  }
}
