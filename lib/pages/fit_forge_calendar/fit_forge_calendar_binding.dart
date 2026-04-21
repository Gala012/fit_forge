import 'package:get/get.dart';
import 'fit_forge_calendar_logic.dart';
class FitForgeCalendarBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FitForgeCalendarLogic>()) {
      Get.lazyPut<FitForgeCalendarLogic>(() => FitForgeCalendarLogic());
    }
  }
}
