import 'package:get/get.dart';
import '../../progress/controllers/progress_controller.dart';
import '../../exposure/controllers/exposure_controller.dart';
import '../../../data/services/database_service.dart';

class HomeController extends GetxController {
  late final DatabaseService dbService;

  // Status tab navigasi aktif
  final tabIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    try {
      dbService = Get.find<DatabaseService>();
    } catch (_) {
      // Fallback
    }
  }

  // Reactive Premium Status Getter
  bool get isPremium => dbService.isPremium;

  // Toggles the simulated local premium subscription state
  Future<void> togglePremium() async {
    await dbService.setPremiumStatus(!isPremium);
  }

  // Deletes all application data and resets variables reactively
  Future<void> clearAllData() async {
    await dbService.resetDatabase();

    // 1. Refresh sessions logs in ProgressController
    try {
      final progressCtrl = Get.find<ProgressController>();
      progressCtrl.loadSessions();
    } catch (_) {}

    // 2. Reset active selector state in ExposureController
    try {
      final exposureCtrl = Get.find<ExposureController>();
      exposureCtrl.resetSession();
    } catch (_) {}
  }

  void changeTab(int index) {
    tabIndex.value = index;
    // Reset status latihan paparan agar kembali ke pilihan kosong setiap kali berganti tab/meninggalkan halaman
    try {
      final exposureCtrl = Get.find<ExposureController>();
      exposureCtrl.resetSession();
    } catch (_) {}
  }

  // Mengambil total sesi selesai dari data riwayat latihan
  int getTotalSessions() {
    try {
      final progressCtrl = Get.find<ProgressController>();
      return progressCtrl.rxSessions.length;
    } catch (_) {
      return 0; // Fallback jika modul progress belum di-instantiate
    }
  }

  // Mengambil level tertinggi yang telah dicapai dari semua fobia
  int getHighestLevelOpen() {
    try {
      final progressCtrl = Get.find<ProgressController>();
      // Accessing rxSessions to register reactivity in Obx
      final _ = progressCtrl.rxSessions.length;
      
      int maxLvl = 1;
      for (var phobia in ['Acrophobia', 'Thalassophobia', 'Astraphobia']) {
        int lvl = progressCtrl.getHighestLevel(phobia);
        if (lvl > maxLvl) maxLvl = lvl;
      }
      return maxLvl;
    } catch (_) {
      return 1; // Fallback jika modul progress belum di-instantiate
    }
  }
}

