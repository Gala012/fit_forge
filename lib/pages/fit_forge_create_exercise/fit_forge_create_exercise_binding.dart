import 'package:get/get.dart';
import 'fit_forge_create_exercise_logic.dart';
class FitForgeCreateExerciseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FitForgeCreateExerciseLogic>(
        () => FitForgeCreateExerciseLogic());
  }
}
