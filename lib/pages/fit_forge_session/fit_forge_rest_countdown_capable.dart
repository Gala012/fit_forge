import 'package:get/get.dart';
abstract class FitForgeRestCountdownCapable {
  RxBool get isResting;
  RxInt get restSecondsLeft;
  RxInt get restTargetSeconds;
  void adjustRestSeconds(int delta);
  void markPendingSetDone();
}
