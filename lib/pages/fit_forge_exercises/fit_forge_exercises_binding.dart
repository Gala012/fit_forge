import 'package:get/get.dart';
import 'fit_forge_exercises_logic.dart';
class FitForgeExercisesBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FitForgeExercisesLogic>()) {
      Get.lazyPut<FitForgeExercisesLogic>(() => FitForgeExercisesLogic());
    }
  }
}
