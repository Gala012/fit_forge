import 'package:get/get.dart';
class FitForgeTabLogic extends GetxController {
  static const int settingsTabIndex = 3;
  final currentIndex = 0.obs;
  void onTabTap(int index) {
    currentIndex.value = index;
  }
}
