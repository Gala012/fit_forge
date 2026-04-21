import 'package:get/get.dart';
import '../fit_forge_calendar/fit_forge_calendar_logic.dart';
import '../fit_forge_exercises/fit_forge_exercises_logic.dart';
import '../fit_forge_settings/fit_forge_settings_logic.dart';
import '../fit_forge_training/fit_forge_training_logic.dart';
import 'fit_forge_tab_logic.dart';
class FitForgeTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FitForgeTabLogic>(() => FitForgeTabLogic());
    if (!Get.isRegistered<FitForgeTrainingLogic>()) {
      Get.lazyPut<FitForgeTrainingLogic>(() => FitForgeTrainingLogic());
    }
    if (!Get.isRegistered<FitForgeExercisesLogic>()) {
      Get.lazyPut<FitForgeExercisesLogic>(() => FitForgeExercisesLogic());
    }
    if (!Get.isRegistered<FitForgeCalendarLogic>()) {
      Get.lazyPut<FitForgeCalendarLogic>(() => FitForgeCalendarLogic());
    }
    if (!Get.isRegistered<FitForgeSettingsLogic>()) {
      Get.lazyPut<FitForgeSettingsLogic>(() => FitForgeSettingsLogic());
    }
  }
}
