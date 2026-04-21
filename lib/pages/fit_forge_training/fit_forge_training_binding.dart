import 'package:get/get.dart';
import 'fit_forge_training_logic.dart';
class FitForgeTrainingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FitForgeTrainingLogic>()) {
      Get.lazyPut<FitForgeTrainingLogic>(() => FitForgeTrainingLogic());
    }
  }
}
