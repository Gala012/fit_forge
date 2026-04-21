import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../utils/index.dart';
class RecordTypeOption {
  final String key;
  final String title;
  final String subtitle;
  const RecordTypeOption({
    required this.key,
    required this.title,
    required this.subtitle,
  });
}
class CategoryOption {
  final String key;
  final String label;
  const CategoryOption({required this.key, required this.label});
}
class FitForgeCreateExerciseLogic extends GetxController {
  final _db = Get.find<FitForgeDatabase>();
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final subCategoryController = TextEditingController();
  final selectedCategory = ''.obs;
  final selectedRecordType = ''.obs;
  final pickedImagePath = ''.obs;
  final isLoading = false.obs;
  static const recordTypeOptions = [
    RecordTypeOption(
      key: 'weight_reps',
      title: 'Weight & Reps',
      subtitle: 'Log weight and reps for each set',
    ),
    RecordTypeOption(
      key: 'time_distance',
      title: 'Time & Distance',
      subtitle: 'Log duration and distance',
    ),
    RecordTypeOption(
      key: 'reps_only',
      title: 'Reps Only',
      subtitle: 'Log repetitions only',
    ),
    RecordTypeOption(
      key: 'duration',
      title: 'Timed Only',
      subtitle: 'Log duration only',
    ),
  ];
  static const categoryOptions = [
    CategoryOption(key: 'chest', label: 'Chest'),
    CategoryOption(key: 'back', label: 'Back'),
    CategoryOption(key: 'upper legs', label: 'Legs'),
    CategoryOption(key: 'glutes', label: 'Glutes'),
    CategoryOption(key: 'shoulders', label: 'Shoulders'),
    CategoryOption(key: 'biceps', label: 'Biceps'),
    CategoryOption(key: 'triceps', label: 'Triceps'),
    CategoryOption(key: 'waist', label: 'Abs'),
    CategoryOption(key: 'machine', label: 'Machine'),
    CategoryOption(key: 'traps', label: 'Traps'),
    CategoryOption(key: 'lower legs', label: 'Calves'),
    CategoryOption(key: 'lower arms', label: 'Forearms'),
    CategoryOption(key: 'core', label: 'Core'),
    CategoryOption(key: 'stretching', label: 'Stretching'),
    CategoryOption(key: 'release', label: 'Release'),
    CategoryOption(key: 'activation', label: 'Activation'),
    CategoryOption(key: 'cardio', label: 'Cardio'),
    CategoryOption(key: 'general', label: 'Other'),
  ];
  @override
  void onInit() {
    super.onInit();
    selectedCategory.value = categoryOptions.first.key;
    selectedRecordType.value = recordTypeOptions.first.key;
  }
  String categoryLabel(String key) {
    for (final c in categoryOptions) {
      if (c.key == key) return c.label;
    }
    return key;
  }
  String recordTypeTitle(String key) {
    for (final r in recordTypeOptions) {
      if (r.key == key) return r.title;
    }
    return key;
  }
  Future<void> pickExerciseImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final x = await picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );
      if (x == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final ext = p.extension(x.path).isEmpty ? '.jpg' : p.extension(x.path);
      final destPath = p.join(
        dir.path,
        'custom_ex_${DateTime.now().millisecondsSinceEpoch}$ext',
      );
      final prev = pickedImagePath.value;
      if (prev.isNotEmpty &&
          !prev.startsWith('assets/') &&
          File(prev).existsSync()) {
        try {
          await File(prev).delete();
        } catch (_) {}
      }
      await File(x.path).copy(destPath);
      pickedImagePath.value = destPath;
    } catch (e) {
      errorToast('Could not pick image');
    }
  }
  void clearExerciseImage() {
    final prev = pickedImagePath.value;
    if (prev.isNotEmpty &&
        !prev.startsWith('assets/') &&
        File(prev).existsSync()) {
      try {
        File(prev).deleteSync();
      } catch (_) {}
    }
    pickedImagePath.value = '';
  }
  Future<void> onCreateTap() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      errorToast('Exercise name is required');
      return;
    }
    if (selectedRecordType.value.isEmpty) {
      errorToast('Record method is required');
      return;
    }
    if (selectedCategory.value.isEmpty) {
      errorToast('Category is required');
      return;
    }
    isLoading.value = true;
    try {
      final sub = subCategoryController.text.trim();
      final exercise = Exercise(
        name: name,
        category: selectedCategory.value,
        subCategory: sub.isEmpty ? null : sub,
        equipmentType: 'other',
        recordType: selectedRecordType.value,
        imageUrl: pickedImagePath.value.isEmpty ? null : pickedImagePath.value,
        isCustom: 1,
        keyPoints: descController.text.trim().isEmpty
            ? null
            : descController.text.trim(),
      );
      final id = await _db.insertExercise(exercise);
      if (id > 0) {
        successToast('Exercise created');
        Get.back(result: true);
      } else {
        errorToast('Failed to create exercise');
      }
    } catch (e) {
      errorToast('Error: $e');
    } finally {
      isLoading.value = false;
    }
  }
  @override
  void onClose() {
    nameController.dispose();
    descController.dispose();
    subCategoryController.dispose();
    super.onClose();
  }
}
