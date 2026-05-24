import 'package:get/get.dart';

import '../modules/exposure/bindings/exposure_binding.dart';
import '../modules/exposure/views/exposure_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/panic_mode/bindings/panic_mode_binding.dart';
import '../modules/panic_mode/views/panic_mode_view.dart';
import '../modules/progress/bindings/progress_binding.dart';
import '../modules/progress/views/progress_view.dart';
import '../modules/psychoeducation/bindings/psychoeducation_binding.dart';
import '../modules/psychoeducation/views/psychoeducation_view.dart';
import '../modules/referral/bindings/referral_binding.dart';
import '../modules/referral/views/referral_view.dart';
import '../modules/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  // ignore: constant_identifier_names
  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.PSYCHOEDUCATION,
      page: () => const PsychoeducationView(),
      binding: PsychoeducationBinding(),
    ),
    GetPage(
      name: _Paths.EXPOSURE,
      page: () => const ExposureView(),
      binding: ExposureBinding(),
    ),
    GetPage(
      name: _Paths.PROGRESS,
      page: () => const ProgressView(),
      binding: ProgressBinding(),
    ),
    GetPage(
      name: _Paths.PANIC_MODE,
      page: () => const PanicModeView(),
      binding: PanicModeBinding(),
    ),
    GetPage(
      name: _Paths.REFERRAL,
      page: () => const ReferralView(),
      binding: ReferralBinding(),
    ),
  ];
}
