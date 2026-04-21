import 'package:get/get.dart';
import 'fit_forge_exercise_detail_logic.dart';
class FitForgeExerciseDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FitForgeExerciseDetailLogic>(
        () => FitForgeExerciseDetailLogic());
  }
}
