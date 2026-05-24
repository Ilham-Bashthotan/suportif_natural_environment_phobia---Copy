import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../../psychoeducation/controllers/psychoeducation_controller.dart';
import '../../exposure/controllers/exposure_controller.dart';
import '../../progress/controllers/progress_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(),
    );
    Get.lazyPut<PsychoeducationController>(
      () => PsychoeducationController(),
    );
    Get.lazyPut<ExposureController>(
      () => ExposureController(),
    );
    Get.lazyPut<ProgressController>(
      () => ProgressController(),
    );
  }
}

