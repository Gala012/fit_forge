import 'package:get/get.dart';
import 'fit_forge_plan_detail_logic.dart';
class FitForgePlanDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FitForgePlanDetailLogic>(() => FitForgePlanDetailLogic());
  }
}
