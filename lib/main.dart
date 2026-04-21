import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'db_fit_forge/data.dart';
import '../pages/fit_forge_tab/fit_forge_tab_binding.dart';
import '../pages/fit_forge_tab/fit_forge_tab_view.dart';
import '../pages/fit_forge_training/fit_forge_training_binding.dart';
import '../pages/fit_forge_training/fit_forge_training_view.dart';
import '../pages/fit_forge_plan_intro/fit_forge_plan_intro_binding.dart';
import '../pages/fit_forge_plan_intro/fit_forge_plan_intro_view.dart';
import '../pages/fit_forge_plan_detail/fit_forge_plan_detail_binding.dart';
import '../pages/fit_forge_plan_detail/fit_forge_plan_detail_view.dart';
import '../pages/fit_forge_session/fit_forge_session_binding.dart';
import '../pages/fit_forge_session/fit_forge_session_view.dart';
import '../pages/fit_forge_empty_session/fit_forge_empty_session_binding.dart';
import '../pages/fit_forge_empty_session/fit_forge_empty_session_view.dart';
import '../pages/fit_forge_exercises/fit_forge_exercises_binding.dart';
import '../pages/fit_forge_exercises/fit_forge_exercises_view.dart';
import '../pages/fit_forge_exercise_detail/fit_forge_exercise_detail_binding.dart';
import '../pages/fit_forge_exercise_detail/fit_forge_exercise_detail_view.dart';
import '../pages/fit_forge_create_exercise/fit_forge_create_exercise_binding.dart';
import '../pages/fit_forge_create_exercise/fit_forge_create_exercise_view.dart';
import '../pages/fit_forge_records/fit_forge_records_binding.dart';
import '../pages/fit_forge_records/fit_forge_records_view.dart';
import '../pages/fit_forge_record_detail/fit_forge_record_detail_binding.dart';
import '../pages/fit_forge_record_detail/fit_forge_record_detail_view.dart';
import '../pages/fit_forge_calendar/fit_forge_calendar_binding.dart';
import '../pages/fit_forge_calendar/fit_forge_calendar_view.dart';
import '../pages/fit_forge_settings/fit_forge_settings_binding.dart';
import '../pages/fit_forge_settings/fit_forge_settings_view.dart';
import 'services/fit_forge_active_empty_workout_service.dart';
import 'components/fit_forge_active_empty_workout_overlay.dart';
const Color primaryColor = Color(0xFFFF3B5C);
const Color secondaryColor = Color(0xFF00E5B8);
const Color goldColor = Color(0xFFFFD700);
const Color bgColor = Color(0xFF0F0F12);
const Color cardColor = Color(0xFF1A1A21);
const Color surfaceColor = Color(0xFF24242E);
const Color exerciseImageBackdropColor = Color(0xFFF5F5F7);
const Color exerciseImagePlaceholderIconColor = Color(0xFF8E8E98);
const Color textPrimary = Color(0xFFFFFFFF);
const Color textSecondary = Color(0xFFB0B0B8);
const Color warningColor = Color(0xFFFF9500);
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final db = await Get.putAsync<FitForgeDatabase>(() async {
    final service = FitForgeDatabase();
    await service.database;
    return service;
  });
  final jsonStr = await rootBundle.loadString(
    'assets/exercises_simplified.json',
  );
  await db.seedData(jsonStr);
  Get.put(FitForgeActiveEmptyWorkoutService(), permanent: true);
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          getPages: Wake,
          initialRoute: '/tab',
          routingCallback: (routing) {
            if (Get.isRegistered<FitForgeActiveEmptyWorkoutService>()) {
              Get.find<FitForgeActiveEmptyWorkoutService>().notifyRouteChanged();
            }
          },
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: bgColor,
            colorScheme: const ColorScheme.dark(
              primary: primaryColor,
              secondary: secondaryColor,
              surface: surfaceColor,
              onSurface: textPrimary,
            ),
            appBarTheme: AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              backgroundColor: cardColor,
              titleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: textPrimary,
              ),
              iconTheme: const IconThemeData(size: 22, color: textPrimary),
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              selectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 11.sp,
              ),
              unselectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 11.sp,
              ),
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedItemColor: primaryColor,
              unselectedItemColor: textSecondary,
              elevation: 0,
              backgroundColor: cardColor,
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: surfaceColor,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(10.w)),
              ),
              hintStyle: const TextStyle(color: textSecondary),
            ),
            dividerTheme: const DividerThemeData(
              thickness: 1,
              color: Color(0xFF2A2A35),
            ),
          ),
          builder: (context, child) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  child: child ?? const SizedBox.shrink(),
                ),
                const FitForgeActiveEmptyWorkoutOverlay(),
              ],
            );
          },
        );
      },
    );
  }
}
List<GetPage<dynamic>> Wake = [
  GetPage(
    name: '/tab',
    page: () => const FitForgeTabView(),
    binding: FitForgeTabBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/training',
    page: () => const FitForgeTrainingView(),
    binding: FitForgeTrainingBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/plan_intro',
    page: () => const FitForgePlanIntroView(),
    binding: FitForgePlanIntroBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/plan_detail',
    page: () => const FitForgePlanDetailView(),
    binding: FitForgePlanDetailBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/session',
    page: () => const FitForgeSessionView(),
    binding: FitForgeSessionBinding(),
    transition: Transition.cupertino,
    popGesture: false,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/empty_session',
    page: () => const FitForgeEmptySessionView(),
    binding: FitForgeEmptySessionBinding(),
    transition: Transition.cupertino,
    popGesture: false,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/exercises',
    page: () => const FitForgeExercisesView(),
    binding: FitForgeExercisesBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/exercise_detail',
    page: () => const FitForgeExerciseDetailView(),
    binding: FitForgeExerciseDetailBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/create_exercise',
    page: () => const FitForgeCreateExerciseView(),
    binding: FitForgeCreateExerciseBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/records',
    page: () => const FitForgeRecordsView(),
    binding: FitForgeRecordsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/record_detail',
    page: () => const FitForgeRecordDetailView(),
    binding: FitForgeRecordDetailBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/calendar',
    page: () => const FitForgeCalendarView(),
    binding: FitForgeCalendarBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/settings',
    page: () => const FitForgeSettingsView(),
    binding: FitForgeSettingsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];