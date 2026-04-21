import 'package:get/get.dart';
import '../../services/fit_forge_active_empty_workout_service.dart';
class FitForgeEmptySessionBinding extends Bindings {
  @override
  void dependencies() {
    Get.find<FitForgeActiveEmptyWorkoutService>().ensureSessionLogicRegistered();
  }
}
