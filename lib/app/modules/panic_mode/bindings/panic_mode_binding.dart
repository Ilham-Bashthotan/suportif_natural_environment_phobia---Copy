import 'package:get/get.dart';

import '../controllers/panic_mode_controller.dart';

class PanicModeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PanicModeController>(
      () => PanicModeController(),
    );
  }
}
