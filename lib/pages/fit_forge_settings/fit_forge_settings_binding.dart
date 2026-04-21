import 'package:get/get.dart';
import 'fit_forge_settings_logic.dart';
class FitForgeSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FitForgeSettingsLogic>(() => FitForgeSettingsLogic());
  }
}
