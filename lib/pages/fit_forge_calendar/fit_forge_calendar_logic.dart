import 'package:get/get.dart';
import '../../db_fit_forge/data.dart';
import '../../db_fit_forge/db_fit_forge_entity.dart';
import '../fit_forge_tab/fit_forge_tab_logic.dart';
class FitForgeCalendarLogic extends GetxController {
  final _db = Get.find<FitForgeDatabase>();
  final currentMonth = DateTime(DateTime.now().year, DateTime.now().month).obs;
  final selectedDay = DateTime.now().day.obs;
  final markedTrainingDays = <int>[].obs;
  final thisWeekCount = 0.obs;
  final streakDays = 0.obs;
  final selectedDaySessions = <TrainingSession>[].obs;
  static const int _calendarTabIndex = 2;
  String get monthTitle {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return months[currentMonth.value.month - 1];
  }
  int get daysInMonth {
    return DateTime(currentMonth.value.year, currentMonth.value.month + 1, 0).day;
  }
  int get firstWeekdayOfMonth {
    final w = DateTime(currentMonth.value.year, currentMonth.value.month, 1).weekday;
    return (w - 1) % 7;
  }
  bool isToday(int day) {
    final now = DateTime.now();
    return now.year == currentMonth.value.year &&
        now.month == currentMonth.value.month &&
        now.day == day;
  }
  @override
  void onInit() {
    super.onInit();
    _refreshData();
    if (Get.isRegistered<FitForgeTabLogic>()) {
      ever(Get.find<FitForgeTabLogic>().currentIndex, (index) {
        if (index == _calendarTabIndex) {
          _refreshData();
        }
      });
    }
  }
  Future<void> _refreshData() async {
    try {
      final sessions = await _db.getTrainingSessions();
      _updateMonthMarkers(sessions);
      _updateWeekAndStreak(sessions);
      if (selectedDay.value > 0) {
        _filterSelectedDaySessions(sessions);
      }
    } catch (_) {}
  }
  void _updateMonthMarkers(List<TrainingSession> sessions) {
    final month = currentMonth.value;
    final days = <int>{};
    for (final s in sessions) {
      final dt = DateTime.tryParse(s.createdAt);
      if (dt != null && dt.year == month.year && dt.month == month.month) {
        days.add(dt.day);
      }
    }
    final sorted = days.toList()..sort();
    markedTrainingDays.assignAll(sorted);
  }
  void _updateWeekAndStreak(List<TrainingSession> sessions) {
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    int weekCount = 0;
    final Set<String> sessionDates = {};
    for (final s in sessions) {
      final dt = DateTime.tryParse(s.createdAt);
      if (dt == null) continue;
      final date = DateTime(dt.year, dt.month, dt.day);
      sessionDates.add('${dt.year}-${dt.month}-${dt.day}');
      if (!date.isBefore(weekStart)) {
        weekCount++;
      }
    }
    thisWeekCount.value = weekCount;
    int streak = 0;
    DateTime checkDate = DateTime(now.year, now.month, now.day);
    while (true) {
      final key = '${checkDate.year}-${checkDate.month}-${checkDate.day}';
      if (sessionDates.contains(key)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    streakDays.value = streak;
  }
  void _filterSelectedDaySessions(List<TrainingSession> sessions) {
    final day = selectedDay.value;
    final month = currentMonth.value;
    final filtered = sessions.where((s) {
      final dt = DateTime.tryParse(s.createdAt);
      return dt != null &&
          dt.year == month.year &&
          dt.month == month.month &&
          dt.day == day;
    }).toList();
    selectedDaySessions.assignAll(filtered);
  }
  Future<void> onDaySelected(int day) async {
    selectedDay.value = day;
    try {
      final sessions = await _db.getTrainingSessions();
      _filterSelectedDaySessions(sessions);
    } catch (_) {
      selectedDaySessions.clear();
    }
  }
  void onPreviousMonth() {
    currentMonth.value = DateTime(
        currentMonth.value.year, currentMonth.value.month - 1);
    selectedDay.value = -1;
    selectedDaySessions.clear();
    _refreshData();
  }
  void onNextMonth() {
    currentMonth.value = DateTime(
        currentMonth.value.year, currentMonth.value.month + 1);
    selectedDay.value = -1;
    selectedDaySessions.clear();
    _refreshData();
  }
  void onSettingsTap() {
    if (Get.isRegistered<FitForgeTabLogic>()) {
      Get.find<FitForgeTabLogic>().currentIndex.value =
          FitForgeTabLogic.settingsTabIndex;
    } else {
      Get.toNamed('/settings');
    }
  }
}
