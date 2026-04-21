import 'package:get/get.dart';
import 'fit_forge_records_logic.dart';
class FitForgeRecordsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FitForgeRecordsLogic>()) {
      Get.lazyPut<FitForgeRecordsLogic>(() => FitForgeRecordsLogic());
    }
  }
}
