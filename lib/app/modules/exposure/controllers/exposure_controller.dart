import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_360/video_360.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../data/services/database_service.dart';
import '../../progress/controllers/progress_controller.dart';

enum ExposureStep {
  selection, // Pemilihan fobia & level
  sudsPre, // Input SUDS pra-sesi
  activeSession, // Sesi aktif visual 360°
  sudsPost, // Input SUDS pasca-sesi
  completed, // Sesi selesai & rujukan profesional
}

class ExposureController extends GetxController {
  // Langkah alur aktif
  final rxStep = ExposureStep.selection.obs;
  ExposureStep get currentStep => rxStep.value;

  // Status panic abort
  final rxIsPanicAborted = false.obs;
  bool get isPanicAborted => rxIsPanicAborted.value;

  // Mode Fullscreen / VR imersif
  final rxIsFullscreen = false.obs;
  bool get isFullscreen => rxIsFullscreen.value;

  // Mode VR Split Screen (stereoskopik)
  final rxIsVrSplitMode = false.obs;
  bool get isVrSplitMode => rxIsVrSplitMode.value;

  // Data pilihan pengguna (inisialisasi kosong agar tidak ada pilihan terpilih saat masuk)
  final rxSelectedPhobia = ''.obs;
  String get selectedPhobia => rxSelectedPhobia.value;

  final rxSelectedLevel = 0.obs;
  int get selectedLevel => rxSelectedLevel.value;

  // Input SUDS (1 - 10)
  final rxSudsPre = 5.0.obs;
  double get sudsPre => rxSudsPre.value;

  final rxSudsPost = 5.0.obs;
  double get sudsPost => rxSudsPost.value;

  // Waktu Latihan (dalam detik)
  final rxSecondsRemaining = 300.obs; // Default 5 menit (300 detik)
  int get secondsRemaining => rxSecondsRemaining.value;

  Timer? _timer;
  DateTime? _sessionStartTime;
  final rxSessionDurationSeconds = 0.obs;
  int get sessionDurationSeconds => rxSessionDurationSeconds.value;

  // List data fobia dan deskripsi levelnya
  final List<Map<String, dynamic>> phobiaList = [
    {
      'name': 'Acrophobia',
      'icon': '',
      'levels': {
        1: 'Ketinggian rendah: Balkon lantai 2',
        2: 'Ketinggian sedang: Jembatan penyeberangan orang',
        3: 'Ketinggian tinggi: Rooftop gedung pencakar langit',
      },
    },
    {
      'name': 'Thalassophobia',
      'icon': '',
      'levels': {
        1: 'Pantai landai: Deburan ombak kecil',
        2: 'Laut sedang: Berada di atas kapal sekoci',
        3: 'Laut dalam: Pemandangan bawah laut gelap',
      },
    },
    {
      'name': 'Astraphobia',
      'icon': '',
      'levels': {
        1: 'Gerimis ringan: Mendung tipis dari jendela kamar',
        2: 'Hujan lebat: Suara gemuruh angin dari teras rumah',
        3: 'Badai petir ekstrim: Kilatan petir bersahutan di lapangan terbuka',
      },
    },
  ];

  // Map berisi path/URL media 360° (Gambar atau Video) berdasarkan fobia dan level
  final Map<String, Map<int, String>> phobia360Assets = {
    'Astraphobia': {
      1: 'assets/videos/Astraphobia_1.mp4',
      2: 'assets/videos/Astraphobia_2.mp4',
      3: 'assets/videos/Astraphobia_3.mp4',
    },
    'Acrophobia': {
      1: 'assets/videos/Acrophobia_1.mp4',
      2: 'assets/videos/Acrophobia_2.mp4',
      3: 'assets/videos/Acrophobia_3.mp4',
    },
    'Thalassophobia': {
      1: 'assets/videos/Thalassophobia_1.mp4',
      2: 'assets/videos/Thalassophobia_2.mp4',
      3: 'assets/videos/Thalassophobia_3.mp4',
    },
  };

  // Map berisi path audio ambient terpisah berdasarkan fobia dan level
  final Map<String, Map<int, String>> phobiaAmbientAudios = {
    'Astraphobia': {
      1: 'videos/Astraphobia_1.mp3',
      2: 'videos/Astraphobia_2.mp3',
      3: 'videos/Astraphobia_3.mp3',
    },
    'Acrophobia': {
      1: 'videos/Acrophobia_1.mp3',
      2: 'videos/Acrophobia_2.mp3',
      3: 'videos/Acrophobia_3.mp3',
    },
    'Thalassophobia': {
      1: 'videos/Thalassophobia_1.mp3',
      2: 'videos/Thalassophobia_2.mp3',
      3: 'videos/Thalassophobia_3.mp3',
    },
  };

  // State untuk Video 360 (Mendukung stereoskopik VR terbelah dua)
  final List<Video360Controller> _video360Controllers = [];
  final rxPreparedVideoPath = ''.obs;
  String get preparedVideoPath => rxPreparedVideoPath.value;

  final rxIsVideoInitialized = false.obs;
  bool get isVideoInitialized => rxIsVideoInitialized.value;

  // Audio Player Engine untuk suara ambient terpisah
  late final AudioPlayer _audioPlayer;

  final rxIsAudioMuted = false.obs;
  bool get isAudioMuted => rxIsAudioMuted.value;

  // Variabel untuk menyimpan posisi video saat mode berganti agar tidak mulai dari awal
  double _resumePositionMs = 0.0;

  @override
  void onInit() {
    super.onInit();
    _audioPlayer = AudioPlayer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    _disposeVideo();
    _stopAmbientAudio();
    _audioPlayer.dispose();
    super.onClose();
  }

  void toggleAudioMute() {
    rxIsAudioMuted.value = !rxIsAudioMuted.value;
    if (rxIsAudioMuted.value) {
      _audioPlayer.setVolume(0.0);
    } else {
      _audioPlayer.setVolume(1.0);
    }
  }

  void toggleFullscreen({bool isInternalToggle = false}) async {
    rxIsFullscreen.value = !rxIsFullscreen.value;
    if (rxIsFullscreen.value) {
      // Masuk Fullscreen: Sembunyikan System UI (status bar + nav bar)
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      // Keluar Fullscreen: Kembalikan System UI
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      if (rxIsVrSplitMode.value && !isInternalToggle) {
        int currentPosition = 0;
        if (_video360Controllers.isNotEmpty) {
          try {
            currentPosition = await _video360Controllers.first.getCurrentPosition();
          } catch (e) {
            debugPrint("Error getting position before exiting fullscreen: $e");
          }
        }
        _resumePositionMs = currentPosition.toDouble();

        rxIsVrSplitMode.value = false; // Turn off VR mode if exiting fullscreen
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
        ]);
        // Re-initialize video controllers when exiting VR mode
        _disposeVideoOnly();
        if (isVideoAsset()) {
          _initializeVideoIfNeeded();
        }
      }
    }
  }

  void toggleVrSplitMode() async {
    // Simpan posisi video saat ini sebelum dihancurkan
    int currentPosition = 0;
    if (_video360Controllers.isNotEmpty) {
      try {
        currentPosition = await _video360Controllers.first.getCurrentPosition();
      } catch (e) {
        debugPrint("Error getting position before toggle VR: $e");
      }
    }
    _resumePositionMs = currentPosition.toDouble();

    rxIsVrSplitMode.value = !rxIsVrSplitMode.value;
    if (rxIsVrSplitMode.value) {
      if (!rxIsFullscreen.value) toggleFullscreen(isInternalToggle: true);
      // Lock to landscape mode for VR
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeRight,
        DeviceOrientation.landscapeLeft,
      ]);
    } else {
      // Restore to portrait mode
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
    // Re-initialize video controllers so they sync up properly when layout changes
    _disposeVideoOnly();
    if (isVideoAsset()) {
      _initializeVideoIfNeeded();
    }
  }

  void _disposeVideoOnly() {
    for (var controller in _video360Controllers) {
      try {
        controller.stop();
      } catch (e) {
        debugPrint("Error stopping video controller: $e");
      }
    }
    _video360Controllers.clear();
    rxIsVideoInitialized.value = false;
  }

  String _getActiveAmbientAudio() {
    final levels = phobiaAmbientAudios[selectedPhobia];
    if (levels != null) {
      return levels[selectedLevel] ?? '';
    }
    return '';
  }

  void _playAmbientAudio() {
    final audioPath = _getActiveAmbientAudio();
    if (audioPath.isNotEmpty) {
      try {
        _audioPlayer.setReleaseMode(ReleaseMode.loop);
        if (rxIsAudioMuted.value) {
          _audioPlayer.setVolume(0.0);
        } else {
          _audioPlayer.setVolume(1.0);
        }
        _audioPlayer.play(AssetSource(audioPath));
      } catch (e) {
        debugPrint("Error playing ambient audio: $e");
      }
    }
  }

  void _stopAmbientAudio() {
    try {
      _audioPlayer.stop();
    } catch (e) {
      debugPrint("Error stopping ambient audio: $e");
    }
  }

  void selectPhobia(String name) {
    rxSelectedPhobia.value = name;
    rxSelectedLevel.value = 1; // Default to Level 1, which is always unlocked
  }

  void selectLevel(int level) {
    rxSelectedLevel.value = level;
  }

  bool isLevelLocked(int level) {
    if (level == 1) {
      return false; // Level 1 is always unlocked for both Free and Premium
    }

    try {
      final dbService = Get.find<DatabaseService>();

      // Gating for Free Users: Level 2 and 3 are locked.
      if (!dbService.isPremium) {
        return true;
      }

      if (selectedPhobia.isEmpty) {
        return level > 1;
      }

      final progress = dbService.getProgress(selectedPhobia);
      return level > progress.levelTerbuka;
    } catch (_) {
      return level > 1;
    }
  }

  void setSudsPre(double value) {
    rxSudsPre.value = value;
  }

  void setSudsPost(double value) {
    rxSudsPost.value = value;
  }

  // Pindah ke langkah berikutnya
  void nextStep() async {
    switch (currentStep) {
      case ExposureStep.selection:
        rxStep.value = ExposureStep.sudsPre;
        break;
      case ExposureStep.sudsPre:
        startSession();
        break;
      case ExposureStep.activeSession:
        stopSession();
        rxStep.value = ExposureStep.sudsPost;
        break;
      case ExposureStep.sudsPost:
        try {
          final dbService = Get.find<DatabaseService>();
          await dbService.saveSession(
            phobiaId: selectedPhobia,
            levelDimainkan: selectedLevel,
            waktuMulai: _sessionStartTime ?? DateTime.now(),
            skorSudsAwal: sudsPre.toInt(),
            skorSudsAkhir: sudsPost.toInt(),
            durasiSesi: rxSessionDurationSeconds.value,
          );

          // Refresh progress controller to dynamically update charts and stats reactively
          try {
            final progressCtrl = Get.find<ProgressController>();
            progressCtrl.loadSessions();
          } catch (_) {}
        } catch (e) {
          debugPrint("Error saving session to Hive: $e");
        }
        rxStep.value = ExposureStep.completed;
        break;
      case ExposureStep.completed:
        resetSession();
        break;
    }
  }

  // Kembali ke langkah sebelumnya
  void previousStep() {
    switch (currentStep) {
      case ExposureStep.sudsPre:
        rxStep.value = ExposureStep.selection;
        break;
      case ExposureStep.activeSession:
        stopSession();
        rxStep.value = ExposureStep.sudsPre;
        break;
      case ExposureStep.sudsPost:
        if (isPanicAborted) {
          rxIsPanicAborted.value = false;
          rxStep.value = ExposureStep.selection;
        } else {
          resumeSession();
        }
        break;
      case ExposureStep.completed:
        rxStep.value = ExposureStep.sudsPost;
        break;
      default:
        break;
    }
  }

  void startSession() {
    _sessionStartTime = DateTime.now();
    rxSecondsRemaining.value = 300; // Reset ke 5 menit
    rxSessionDurationSeconds.value = 0;
    rxStep.value = ExposureStep.activeSession;

    _initializeVideoIfNeeded();
    _playAmbientAudio();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (rxSecondsRemaining.value > 0) {
        rxSecondsRemaining.value--;
      } else {
        nextStep(); // Selesai jika waktu habis
      }
    });
  }

  void resumeSession() {
    rxStep.value = ExposureStep.activeSession;
    _initializeVideoIfNeeded();
    _playAmbientAudio();

    if (isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (rxSecondsRemaining.value > 0) {
        rxSecondsRemaining.value--;
      } else {
        nextStep(); // Selesai jika waktu habis
      }
    });
  }

  void stopSession() {
    _timer?.cancel();
    _disposeVideo();
    _stopAmbientAudio();
    
    if (isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    
    if (_sessionStartTime != null) {
      rxSessionDurationSeconds.value = DateTime.now().difference(_sessionStartTime!).inSeconds;
    } else {
      rxSessionDurationSeconds.value = 300 - rxSecondsRemaining.value;
    }
  }

  void enterPanicMode() {
    rxIsPanicAborted.value = true;
    stopSession();
    rxStep.value = ExposureStep.sudsPost;
    Get.toNamed('/panic-mode', arguments: {'fromExposure': true});
  }

  void resetSession() {
    _timer?.cancel();
    _disposeVideo();
    _stopAmbientAudio();

    if (isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    rxSudsPre.value = 5.0;
    rxSudsPost.value = 5.0;
    rxSelectedPhobia.value = '';
    rxSelectedLevel.value = 0;
    rxStep.value = ExposureStep.selection;
    rxIsPanicAborted.value = false;
    rxIsFullscreen.value = false;
    rxIsVrSplitMode.value = false;
  }

  String getFormattedTime() {
    int minutes = rxSecondsRemaining.value ~/ 60;
    int seconds = rxSecondsRemaining.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Mendapatkan deskripsi level aktif berdasarkan fobia terpilih
  String getActiveLevelDescription() {
    if (selectedPhobia.isEmpty || selectedLevel == 0) {
      return 'Silakan pilih fobia dan tingkat intensitas untuk melihat deskripsi skenario latihan.';
    }
    final phobia = phobiaList.firstWhere(
      (p) => p['name'] == selectedPhobia,
      orElse: () => {},
    );
    if (phobia.isEmpty) return 'Deskripsi fobia tidak ditemukan';
    return phobia['levels'][selectedLevel] ?? 'Deskripsi level tidak tersedia';
  }

  // Mendapatkan aset 360 aktif berdasarkan fobia dan level
  String getActive360Asset() {
    final levels = phobia360Assets[selectedPhobia];
    if (levels != null) {
      return levels[selectedLevel] ?? '';
    }
    return '';
  }

  // Memeriksa apakah aset aktif berupa file video
  bool isVideoAsset() {
    final asset = getActive360Asset();
    return asset.endsWith('.mp4') ||
        asset.endsWith('.mkv') ||
        asset.endsWith('.mov') ||
        asset.endsWith('.avi');
  }

  // Inisialisasi video 360 jika aset merupakan video
  void _initializeVideoIfNeeded() async {
    if (isVideoAsset()) {
      final assetPath = getActive360Asset();
      rxIsVideoInitialized.value = false;
      rxPreparedVideoPath.value = '';

      try {
        final localPath = await _prepareVideoAsset(assetPath);
        rxPreparedVideoPath.value = localPath;
        // Peringatan: video360Controller akan diset dari View saat widget di-create
      } catch (e) {
        debugPrint("Error preparing 360 video: $e");
      }
    }
  }

  // Helper untuk menyalin video dari asset ke file temp lokal agar bisa diputar player native
  Future<String> _prepareVideoAsset(String assetPath) async {
    if (assetPath.startsWith('http')) {
      return assetPath;
    }

    try {
      final tempDir = await getTemporaryDirectory();
      final fileName = assetPath.split('/').last;
      final file = File('${tempDir.path}/$fileName');

      // Cek apakah file sudah disalin sebelumnya untuk menghindari penyalinan ulang yang lambat
      if (await file.exists() && await file.length() > 0) {
        debugPrint("Menggunakan aset video terkompresi dari cache lokal: ${file.path}");
        return file.path;
      }

      final byteData = await rootBundle.load(assetPath);
      await file.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        flush: true,
      );

      return file.path;
    } catch (e) {
      debugPrint("Error copying asset to local temp file: $e");
      return '';
    }
  }

  // Menambahkan controller video 360 (VR kiri & kanan)
  void addVideo360Controller(Video360Controller controller) {
    _video360Controllers.add(controller);
    
    // Pancing play segera saat controller dibuat agar mulai memuat video ke memori asinkron
    try {
      controller.play();
    } catch (e) {
      debugPrint("Error auto-playing added controller: $e");
    }

    if (isVrSplitMode) {
      if (_video360Controllers.length == 2) {
        _syncAndPlayControllers(_video360Controllers);
      }
    } else {
      _syncAndPlayControllers([controller]);
    }
  }

  void _syncAndPlayControllers(List<Video360Controller> controllers) async {
    // 1. Pancing native player dengan `play()` agar mulai memuat (buffering) video ke memori
    for (var c in controllers) {
      try {
        await c.play();
      } catch (e) {
        debugPrint("Error starting play on controller: $e");
      }
    }

    // 2. Tunggu sampai semua native player benar-benar siap dan durasinya terbaca > 0
    int duration = 0;
    bool allReady = false;
    for (int i = 0; i < 30; i++) {
      allReady = true;
      for (var c in controllers) {
        try {
          final d = await c.getDuration();
          if (d <= 0) {
            allReady = false;
            break;
          }
          duration = d; // Menggunakan durasi dari video yang valid
        } catch (_) {
          allReady = false;
          break;
        }
      }
      if (allReady) break;
      await Future.delayed(const Duration(milliseconds: 150));
    }

    // 3. Ambil posisi presisi dari audio yang sedang berjalan
    double targetPosMs = 0;
    try {
      final audioPos = await _audioPlayer.getCurrentPosition();
      if (audioPos != null) {
        targetPosMs = audioPos.inMilliseconds.toDouble();
      } else {
        targetPosMs = _resumePositionMs;
      }
    } catch (e) {
      targetPosMs = _resumePositionMs;
      debugPrint("Error getting audio position: $e");
    }

    // 4. Pastikan posisi target tidak melampaui durasi video agar tidak macet (terpause)
    if (duration > 0 && targetPosMs >= 0) {
      targetPosMs = targetPosMs % duration;
      
      // 5. Paksa semua video melompat ke posisi sinkronisasi yang benar
      // Kita menggunakan seekTo (Relative Seek) dengan selisih posisi (diff) agar kompatibel di semua platform
      for (var c in controllers) {
        try {
          final curPos = await c.getCurrentPosition();
          final diff = targetPosMs - curPos.toDouble();
          await c.seekTo(diff);
        } catch (e) {
          debugPrint("Error seeking controller: $e");
        }
      }

      // Memberi sedikit jeda agar proses seek di tingkat native selesai sebelum di-play ulang
      await Future.delayed(const Duration(milliseconds: 100));
    }

    // 6. Panggil `play()` kembali pada semua controller untuk memastikan semuanya aktif memutar
    for (var c in controllers) {
      try {
        await c.play();
      } catch (e) {
        debugPrint("Error playing controller after seek: $e");
      }
    }

    rxIsVideoInitialized.value = true;
    _resumePositionMs = 0.0;
  }

  // Membersihkan memori video controller
  void _disposeVideo() {
    for (var controller in _video360Controllers) {
      try {
        controller.stop();
      } catch (e) {
        debugPrint("Error stopping video controller: $e");
      }
    }
    _video360Controllers.clear();
    rxPreparedVideoPath.value = '';
    rxIsVideoInitialized.value = false;
  }
}
