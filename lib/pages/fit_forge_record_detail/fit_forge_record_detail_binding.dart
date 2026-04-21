import 'package:get/get.dart';
import 'fit_forge_record_detail_logic.dart';
class FitForgeRecordDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FitForgeRecordDetailLogic>(
        () => FitForgeRecordDetailLogic());
  }
}
