import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/text_field.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../../main.dart';
import '../../utils/index.dart';
class FitForgeExerciseDetailLogic extends GetxController {
  final _db = Get.find<FitForgeDatabase>();
  final exercise = Rxn<Exercise>();
  final isLoading = true.obs;
  final noteController = TextEditingController();
  bool _shouldRefreshPrevious = false;
  void _markPreviousShouldRefresh() => _shouldRefreshPrevious = true;
  void popWithResult() {
    final refresh = _shouldRefreshPrevious;
    _shouldRefreshPrevious = false;
    Get.back(result: refresh);
  }
  List<String> get keyPoints {
    final raw = exercise.value?.keyPoints;
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.cast<String>();
    } catch (_) {
      return [raw];
    }
  }
  List<String> get secondaryMuscles {
    final raw = exercise.value?.secondaryMuscles;
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.cast<String>();
    } catch (_) {
      return [];
    }
  }
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    final id = args?['exerciseId'] as int?;
    if (id != null) _loadExercise(id);
  }
  Future<void> _loadExercise(int id) async {
    isLoading.value = true;
    try {
      final ex = await _db.getExerciseById(id);
      exercise.value = ex;
      if (ex != null) {
        noteController.text = ex.userNote ?? '';
      }
    } finally {
      isLoading.value = false;
    }
  }
  void onRenameTap(BuildContext context) {
    final ex = exercise.value;
    if (ex == null) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: cardColor,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: _RenameExerciseDialog(
            controller: this,
            initialName: ex.name,
          ),
        );
      },
    );
  }
  Future<void> onSaveRename(String newName) async {
    final ex = exercise.value;
    if (ex == null) return;
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      errorToast('Name cannot be empty');
      return;
    }
    if (trimmed.length > 120) {
      errorToast('Name is too long');
      return;
    }
    if (trimmed == ex.name) {
      Get.back();
      return;
    }
    try {
      final updated = Exercise(
        id: ex.id,
        name: trimmed,
        category: ex.category,
        subCategory: ex.subCategory,
        equipmentType: ex.equipmentType,
        difficulty: ex.difficulty,
        popularity: ex.popularity,
        imageUrl: ex.imageUrl,
        videoUrl: ex.videoUrl,
        keyPoints: ex.keyPoints,
        precautions: ex.precautions,
        primaryMuscles: ex.primaryMuscles,
        secondaryMuscles: ex.secondaryMuscles,
        recordType: ex.recordType,
        isCustom: ex.isCustom,
        userNote: ex.userNote,
      );
      final n = await _db.updateExercise(updated);
      if (n < 0) {
        errorToast('Failed to update name');
        return;
      }
      exercise.value = updated;
      _markPreviousShouldRefresh();
      successToast('Name saved');
      Get.back();
    } catch (e) {
      errorToast('Failed to update name');
    }
  }
  Future<void> onSaveNote() async {
    final ex = exercise.value;
    if (ex == null) return;
    try {
      await _db.updateExerciseNote(ex.id!, noteController.text.trim());
      _markPreviousShouldRefresh();
      successToast('Note saved');
    } catch (e) {
      errorToast('Failed to save note');
    }
  }
  void onEditNoteTap(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _NoteEditSheet(controller: this),
      ),
    );
  }
  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }
}
class _RenameExerciseDialog extends StatefulWidget {
  final FitForgeExerciseDetailLogic controller;
  final String initialName;
  const _RenameExerciseDialog({
    required this.controller,
    required this.initialName,
  });
  @override
  State<_RenameExerciseDialog> createState() => _RenameExerciseDialogState();
}
class _RenameExerciseDialogState extends State<_RenameExerciseDialog> {
  late String _name;
  @override
  void initState() {
    super.initState();
    _name = widget.initialName;
  }
  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide.none,
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rename exercise',
                  style: TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.close, color: Color(0xFFB0B0B8)),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            MyTextField(
              value: _name,
              onChange: (v) => setState(() => _name = v),
              hintText: 'Exercise name',
              textStyle: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              bgColor: const Color(0xFF24242E),
              border: border,
              focusedBorder: border,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF3B5C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => widget.controller.onSaveRename(_name),
                child: const Text(
                  'Save',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _NoteEditSheet extends StatelessWidget {
  final FitForgeExerciseDetailLogic controller;
  const _NoteEditSheet({required this.controller});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Exercise Notes',
                style: TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFFB0B0B8)),
                onPressed: () => Get.back(),
              ),
            ],
          ),
          TextField(
            controller: controller.noteController,
            maxLines: 5,
            autofocus: true,
            style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 14),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF24242E),
              hintText: 'Add your personal notes...',
              hintStyle: const TextStyle(color: Color(0xFFB0B0B8)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF3B5C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                controller.onSaveNote();
                Get.back();
              },
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
