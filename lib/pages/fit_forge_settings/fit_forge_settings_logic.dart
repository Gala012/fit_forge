import 'package:get/get.dart';
class FitForgeSettingsLogic extends GetxController {
  void onTrainingRecordsTap() => Get.toNamed(
        '/records',
        arguments: {'trainingOnly': true},
      );
}
