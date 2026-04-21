import 'package:get/get.dart';

import 'fit_forge_ness_logic.dart';

class FitForgeNessBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      FitForgeNessLogic(),
      permanent: true,
    );
  }
}
