import 'package:get/get.dart';

import '../controllers/psychoeducation_controller.dart';

class PsychoeducationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PsychoeducationController>(
      () => PsychoeducationController(),
    );
  }
}
