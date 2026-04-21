import 'dart:async';
import 'package:get/get.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
class FitForgeExercisesLogic extends GetxController {
  final _db = Get.find<FitForgeDatabase>();
  final selectedCategory = ''.obs;
  final searchText = ''.obs;
  final isLoading = false.obs;
  final categories = <String>[].obs;
  final groupedExercises = <String, List<Exercise>>{}.obs;
  Timer? _debounce;
  bool get isSelectionMode =>
      Get.arguments != null && Get.arguments['selectionMode'] == true;
  @override
  void onInit() {
    super.onInit();
    _loadCategories();
  }
  Future<void> _loadCategories() async {
    final cats = await _db.getExerciseCategories();
    categories.assignAll(cats);
    if (cats.isNotEmpty) {
      selectedCategory.value = cats.first;
      await _loadExercises();
    }
  }
  Future<void> _loadExercises() async {
    isLoading.value = true;
    try {
      final query = searchText.value.trim();
      Map<String, List<Exercise>> grouped;
      if (query.isEmpty) {
        grouped = await _db.getExercisesGroupedByEquipment(selectedCategory.value);
      } else {
        final results = await _db.searchExercisesInCategory(query, selectedCategory.value);
        grouped = {};
        for (final e in results) {
          grouped.putIfAbsent(e.equipmentType, () => []).add(e);
        }
      }
      groupedExercises.value = grouped;
    } finally {
      isLoading.value = false;
    }
  }
  void onCategoryTap(String cat) {
    selectedCategory.value = cat;
    _loadExercises();
  }
  void onSearchChanged(String val) {
    searchText.value = val;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _loadExercises);
  }
  void onExerciseTap(Exercise exercise) {
    if (isSelectionMode) {
      Get.back(result: exercise);
      return;
    }
    Get.toNamed('/exercise_detail',
            arguments: {'exerciseId': exercise.id})
        ?.then((r) {
      if (r == true) _loadExercises();
    });
  }
  void onCreateExerciseTap() {
    Get.toNamed('/create_exercise')?.then((r) async {
      if (r != true) return;
      await _reloadAfterCustomExerciseCreated();
    });
  }
  Future<void> _reloadAfterCustomExerciseCreated() async {
    final prev = selectedCategory.value;
    final cats = await _db.getExerciseCategories();
    categories.assignAll(cats);
    if (cats.isEmpty) {
      groupedExercises.clear();
      return;
    }
    if (prev.isNotEmpty && cats.contains(prev)) {
      selectedCategory.value = prev;
    } else {
      selectedCategory.value = cats.first;
    }
    await _loadExercises();
  }
  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }
}
