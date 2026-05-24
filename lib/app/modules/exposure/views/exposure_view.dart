import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:panorama_viewer/panorama_viewer.dart';
import 'package:video_360/video_360.dart';
import '../controllers/exposure_controller.dart';
import '../../../data/services/database_service.dart';

class ExposureView extends GetView<ExposureController> {
  const ExposureView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isVrMode =
          controller.isFullscreen &&
          controller.currentStep == ExposureStep.activeSession;
      return Scaffold(
        extendBody: true, // Memungkinkan konten meluncur di bawah area bottom
        backgroundColor: const Color(0xFFFFF9F5), // Soothing premium warm cream
        appBar: isVrMode
            ? null
            : AppBar(
                title: const Text(
                  'Latihan Paparan 360°',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C4A4A),
                  ),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                leading: Obx(() {
                  if (controller.currentStep != ExposureStep.selection) {
                    return IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFF2C4A4A),
                      ),
                      onPressed: () => controller.previousStep(),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ),
        body: Obx(() {
          switch (controller.currentStep) {
            case ExposureStep.selection:
              return _buildSelectionScreen(context);
            case ExposureStep.sudsPre:
              return _buildSudsScreen(isPreSession: true);
            case ExposureStep.activeSession:
              return _buildActiveSessionScreen();
            case ExposureStep.sudsPost:
              return _buildSudsScreen(isPreSession: false);
            case ExposureStep.completed:
              return _buildCompletedScreen();
          }
        }),
      );
    });
  }

  // ================= 1. LAYAR SELEKSI FOBIA & LEVEL =================
  Widget _buildSelectionScreen(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        110,
      ), // Jarak kosong bawah ekstra agar tidak tertutup navbar
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Area Fobia Anda',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C4A4A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Latihan paparan ini dirancang untuk melatih toleransi kecemasan Anda secara bertahap dan aman.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            ...controller.phobiaList.map((phobia) {
              final isSelected = controller.selectedPhobia == phobia['name'];
              return GestureDetector(
                onTap: () => controller.selectPhobia(phobia['name']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFE2EFEF) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF5CA3A3)
                          : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF5CA3A3)
                              : Colors.grey[350],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              phobia['name'],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C4A4A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Latihan visual paparan 3D 360°',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),
            const Text(
              'Pilih Tingkat Intensitas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C4A4A),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: List.generate(3, (index) {
                final levelNum = index + 1;
                final isLocked = controller.isLevelLocked(levelNum);
                final isSelected = controller.selectedLevel == levelNum;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (isLocked) {
                        final dbService = Get.find<DatabaseService>();
                        final isPremium = dbService.isPremium;
                        Get.snackbar(
                          'Level Terkunci',
                          !isPremium
                              ? 'Fitur Premium! Level 2 & 3 hanya dapat diakses oleh pengguna Premium.'
                              : 'Selesaikan level sebelumnya terlebih dahulu untuk membuka level ini!',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: !isPremium
                              ? const Color(0xFFD1553B)
                              : Colors.redAccent.withValues(alpha: 0.9),
                          colorText: Colors.white,
                          borderRadius: 12,
                          margin: const EdgeInsets.all(16),
                          duration: const Duration(seconds: 4),
                          mainButton: !isPremium
                              ? TextButton(
                                  onPressed: () {
                                    Get.back(); // Tutup snackbar
                                    _simulateUpgradeFromExposure(context);
                                  },
                                  child: const Text(
                                    'UPGRADE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : null,
                        );
                      } else {
                        controller.selectLevel(levelNum);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(
                        left: index == 0 ? 0 : 6,
                        right: index == 2 ? 0 : 6,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isLocked
                            ? Colors.grey[200]
                            : isSelected
                            ? const Color(0xFF5CA3A3)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isLocked
                              ? Colors.grey.withValues(alpha: 0.3)
                              : isSelected
                              ? const Color(0xFF5CA3A3)
                              : Colors.transparent,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            children: [
                              Text(
                                'Level $levelNum',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isLocked
                                      ? Colors.grey[500]
                                      : isSelected
                                      ? Colors.white
                                      : const Color(0xFF2C4A4A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                levelNum == 1
                                    ? 'Ringan'
                                    : levelNum == 2
                                    ? 'Sedang'
                                    : 'Tinggi',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isLocked
                                      ? Colors.grey[400]
                                      : isSelected
                                      ? Colors.white.withValues(alpha: 0.8)
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          if (isLocked)
                            const Positioned(
                              top: 0,
                              right: 8,
                              child: Icon(
                                Icons.lock_rounded,
                                size: 14,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Deskripsi Skenario:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          controller.getActiveLevelDescription(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF2C4A4A),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            Obx(() {
              final isReady =
                  controller.selectedPhobia.isNotEmpty &&
                  controller.selectedLevel != 0;
              return SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isReady ? () => controller.nextStep() : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5CA3A3),
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: isReady ? 2 : 0,
                  ),
                  child: Text(
                    'Mulai Sesi Latihan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isReady ? Colors.white : Colors.grey[500],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }

  // ================= 2. LAYAR INPUT SKALA SUDS (PRA/PASCA-SESI) =================
  Widget _buildSudsScreen({required bool isPreSession}) {
    final sudsVal = isPreSession ? controller.sudsPre : controller.sudsPost;

    String getDistressLabel(double value) {
      if (value <= 2) return '1-2: Tenang / Sangat Nyaman';
      if (value <= 4) return '3-4: Sedikit Cemas / Masih Terkendali';
      if (value <= 6) return '5-6: Cemas Sedang / Mulai Tidak Nyaman';
      if (value <= 8) return '7-8: Sangat Cemas / Jantung Berdebar Kencang';
      return '9-10: Panik Luar Biasa / Sangat Takut';
    }

    Color getDistressColor(double value) {
      if (value <= 4) return const Color(0xFF5CA3A3);
      if (value <= 7) return Colors.orange;
      return Colors.redAccent;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'DIAGNOSIS MANDIRI',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5CA3A3),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isPreSession
                ? 'Tingkat Kecemasan Pra-Sesi'
                : 'Tingkat Kecemasan Pasca-Sesi',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C4A4A),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isPreSession
                ? 'Bagaimana tingkat kecemasan Anda SAAT INI sebelum latihan paparan dimulai?'
                : 'Bagaimana tingkat kecemasan Anda SEKARANG setelah menyelesaikan latihan paparan?',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),

          Text(
            sudsVal.toInt().toString(),
            style: TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.w900,
              color: getDistressColor(sudsVal),
            ),
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: getDistressColor(sudsVal).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              getDistressLabel(sudsVal),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: getDistressColor(sudsVal),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 40),

          SliderTheme(
            data: SliderTheme.of(Get.context!).copyWith(
              activeTrackColor: getDistressColor(sudsVal),
              inactiveTrackColor: Colors.grey[300],
              thumbColor: getDistressColor(sudsVal),
              overlayColor: getDistressColor(sudsVal).withValues(alpha: 0.2),
              valueIndicatorColor: getDistressColor(sudsVal),
              trackHeight: 6,
            ),
            child: Slider(
              value: sudsVal,
              min: 1.0,
              max: 10.0,
              divisions: 9,
              label: sudsVal.toInt().toString(),
              onChanged: (val) {
                if (isPreSession) {
                  controller.setSudsPre(val);
                } else {
                  controller.setSudsPost(val);
                }
              },
            ),
          ),

          const SizedBox(height: 50),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () => controller.nextStep(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5CA3A3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
              ),
              child: Text(
                isPreSession ? 'Mulai Paparan Visual' : 'Simpan Sesi',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper untuk merender Viewer Visual 360 (Gambar Panorama / Video 360)
  Widget _buildExposureViewer() {
    Widget buildSingleViewer(Key key) {
      if (controller.isVideoAsset()) {
        if (controller.preparedVideoPath.isEmpty) {
          return Container(
            color: const Color(0xFFFFF9F5),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5CA3A3)),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Memuat Video 360°...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C4A4A),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Video360View(
          key: key,
          url: controller.preparedVideoPath,
          onVideo360ViewCreated: (vController) {
            controller.addVideo360Controller(vController);
          },
          isRepeat: true,
        );
      } else {
        return PanoramaViewer(
          key: key,
          zoom: 1.0,
          animSpeed: 0.1,
          sensorControl: SensorControl.orientation,
          child: Image.network(
            controller.getActive360Asset(),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2C4A4A), Color(0xFF5CA3A3)],
                  ),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'LAYER PAPARAN AKTIF',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white60,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '360° Virtual Grid Active',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }
    }

    return Obx(() {
      if (controller.isVrSplitMode) {
        return Row(
          children: [
            Expanded(child: buildSingleViewer(const ValueKey('viewer_left'))),
            Container(width: 2, color: Colors.black),
            Expanded(child: buildSingleViewer(const ValueKey('viewer_right'))),
          ],
        );
      } else {
        return buildSingleViewer(const ValueKey('viewer_main'));
      }
    });
  }

  // ================= 3. LAYAR SESI PAPARAN VISUAL 360° AKTIF =================
  Widget _buildActiveSessionScreen() {
    return Stack(
      children: [
        // Viewer 360° penuh layar — selalu ada, tidak di-rebuild saat toggle fullscreen
        Positioned.fill(child: _buildExposureViewer()),

        // TOP HUD: Info Skenario & Timer (bisa disembunyikan dalam Fullscreen)
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Obx(
            () => IgnorePointer(
              ignoring: controller.isFullscreen,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: controller.isFullscreen ? 0.0 : 1.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${controller.selectedPhobia} (Lvl ${controller.selectedLevel})',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Latihan Paparan Aktif',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Obx(
                            () => IconButton(
                              icon: Icon(
                                controller.isAudioMuted
                                    ? Icons.volume_off_rounded
                                    : Icons.volume_up_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              onPressed: () => controller.toggleAudioMute(),
                              tooltip: 'Mute/Unmute Audio Ambient',
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                          ),
                          Obx(
                            () => IconButton(
                              icon: Icon(
                                controller.isVrSplitMode
                                    ? Icons.panorama_rounded
                                    : Icons.vrpano_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              onPressed: () => controller.toggleVrSplitMode(),
                              tooltip: 'Mode VR (Split Screen)',
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.fullscreen_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            onPressed: () => controller.toggleFullscreen(),
                            tooltip: 'Mode Layar Penuh (Imersif)',
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.timer_outlined,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  controller.getFormattedTime(),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // FLOATING FULLSCREEN TOGGLE (Hanya muncul saat Fullscreen aktif untuk tombol keluar)
        Positioned(
          top: 16,
          right: 16,
          child: Obx(
            () => AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: controller.isFullscreen ? 1.0 : 0.0,
              child: IgnorePointer(
                ignoring: !controller.isFullscreen,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.fullscreen_exit_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: () => controller.toggleFullscreen(),
                    tooltip: 'Keluar Mode Layar Penuh',
                  ),
                ),
              ),
            ),
          ),
        ),

        // BOTTOM OVERLAY: Instruksi Penenang & Tombol Selesai (bisa disembunyikan dalam Fullscreen)
        Positioned(
          bottom: 24,
          left: 16,
          right: 16,
          child: Obx(
            () => IgnorePointer(
              ignoring: controller.isFullscreen,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: controller.isFullscreen ? 0.0 : 1.0,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Tarik napas perlahan. Ingat, Anda berada di tempat yang aman. Geser layar untuk melihat sekeliling.',
                        style: TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () => controller.nextStep(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.9,
                                ),
                                foregroundColor: const Color(0xFF2C4A4A),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Selesaikan Sesi',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // PANIC MODE FAB (Selalu tampil, melayang di atas segalanya)
        Positioned(
          right: 20,
          bottom: 160,
          child: FloatingActionButton(
            onPressed: () {
              controller.enterPanicMode();
            },
            backgroundColor: Colors.redAccent,
            elevation: 8,
            shape: const CircleBorder(),
            child: const Icon(
              Icons.warning_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }

  // ================= 4. LAYAR SESI SELESAI & RUJUKAN PROFESIONAL =================
  Widget _buildCompletedScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      child: Column(
        children: [
          const Text(
            'SELESAI',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5CA3A3),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Latihan Selesai!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C4A4A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Luar biasa, Anda telah berhasil menyelesaikan sesi paparan.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text(
                      'SUDS Awal',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.sudsPre.toInt().toString(),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
                Container(height: 40, width: 1, color: Colors.grey[300]),
                Column(
                  children: [
                    const Text(
                      'SUDS Akhir',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.sudsPost.toInt().toString(),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5CA3A3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                controller.resetSession();
                Get.offAllNamed('/referral');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5CA3A3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Lihat Rujukan Profesional',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== SIMULASI UPGRADE PREMIUM SEGERA ====================
  void _simulateUpgradeFromExposure(BuildContext context) {
    Get.dialog(
      const Center(
        child: Card(
          color: Colors.white,
          shape: CircleBorder(),
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD1553B)),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    // Simulasi loading 1.2 detik
    Future.delayed(const Duration(milliseconds: 1200), () async {
      Get.back(); // Tutup loading dialog
      final dbService = Get.find<DatabaseService>();
      await dbService.setPremiumStatus(
        true,
      ); // Aktifkan premium secara persisten

      // Tampilkan dialog sukses premium mewah
      Get.dialog(
        AlertDialog(
          backgroundColor: const Color(0xFFFFF9F5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Column(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF5CA3A3),
                size: 54,
              ),
              SizedBox(height: 12),
              Text(
                'Selamat! Akun Premium Aktif',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF2C4A4A),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Text(
            'Selamat datang di Suportif Premium! Semua level latihan dan grafik analitik progres kini telah terbuka secara penuh.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              height: 1.45,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () {
                Get.back(); // Tutup sukses dialog
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C4A4A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Lanjutkan Latihan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    });
  }
}
