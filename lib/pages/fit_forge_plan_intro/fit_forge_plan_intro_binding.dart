import 'package:get/get.dart';
import 'fit_forge_plan_intro_logic.dart';
class FitForgePlanIntroBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FitForgePlanIntroLogic>(() => FitForgePlanIntroLogic());
  }
}
