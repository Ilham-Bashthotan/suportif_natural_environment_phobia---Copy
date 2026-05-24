import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

enum BreathingPhase {
  inhale,  // Tarik Napas
  hold,    // Tahan Napas
  exhale,  // Hembuskan Napas
  holdPost // Tahan Napas (khusus Box Breathing)
}

class PanicModeController extends GetxController {
  // Pilihan Teknik Pernapasan
  final rxSelectedTechnique = 'Box Breathing'.obs;
  String get selectedTechnique => rxSelectedTechnique.value;

  // Status Latihan
  final rxIsActive = false.obs;
  bool get isActive => rxIsActive.value;

  // Fase Pernapasan Aktif
  final rxCurrentPhase = BreathingPhase.inhale.obs;
  BreathingPhase get currentPhase => rxCurrentPhase.value;

  // Sisa Waktu Detik Fase Aktif
  final rxPhaseSeconds = 4.obs;
  int get phaseSeconds => rxPhaseSeconds.value;

  // Status Suara / Mute
  final rxIsMuted = false.obs;
  bool get isMuted => rxIsMuted.value;

  // Apakah dibuka dari Latihan Paparan (FAB)?
  final rxIsFromExposure = false.obs;
  bool get isFromExposure => rxIsFromExposure.value;

  // Audio Player Engine
  late final AudioPlayer _audioPlayer;

  // Video Player Engine for 4-7-8 Breathing
  VideoPlayerController? videoController;
  final rxIsVideoInitialized = false.obs;
  final rxVideoError = ''.obs;
  String get videoError => rxVideoError.value;

  Timer? _timer;
  
  // Konfigurasi Durasi per Teknik (dalam detik)
  // Box Breathing: Tarik(4) -> Tahan(4) -> Hembus(4) -> Tahan(4)
  // 4-7-8 Breathing: Tarik(4) -> Tahan(7) -> Hembus(8)
  final Map<String, Map<BreathingPhase, int>> configurations = {
    'Box Breathing': {
      BreathingPhase.inhale: 4,
      BreathingPhase.hold: 4,
      BreathingPhase.exhale: 4,
      BreathingPhase.holdPost: 4,
    },
    'Pernapasan 4-7-8': {
      BreathingPhase.inhale: 4,
      BreathingPhase.hold: 7,
      BreathingPhase.exhale: 8,
      BreathingPhase.holdPost: 0, // Tidak ada tahan post
    }
  };

  @override
  void onInit() {
    super.onInit();
    _audioPlayer = AudioPlayer();

    // Inisialisasi video player untuk 4-7-8 secara offline
    _initVideoPlayer();

    // Periksa apakah dibuka dari exposure (FAB)
    if (Get.arguments != null && Get.arguments is Map) {
      rxIsFromExposure.value = Get.arguments['fromExposure'] ?? false;
    }
  }

  Future<void> _initVideoPlayer() async {
    rxIsVideoInitialized.value = false;
    rxVideoError.value = '';
    try {
      const assetPath = 'assets/videos/478 Calm Breathing Exercise.mp4';
      final byteData = await rootBundle.load(assetPath);
      final tempDir = await getTemporaryDirectory();
      
      // Mengamankan penamaan file agar tidak mengandung spasi untuk native player
      final file = File('${tempDir.path}/478_calm_breathing_exercise.mp4');
      
      await file.writeAsBytes(
        byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
        flush: true,
      );

      videoController?.dispose();
      videoController = VideoPlayerController.file(file);
      await videoController!.initialize();
      await videoController!.setLooping(true);
      await videoController!.setVolume(rxIsMuted.value ? 0.0 : 1.0);
      rxIsVideoInitialized.value = true;
      rxVideoError.value = '';
    } catch (e) {
      debugPrint("Error initializing 4-7-8 breathing video: $e");
      rxVideoError.value = e.toString();
    }
  }

  void retryVideoInit() {
    _initVideoPlayer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    videoController?.dispose();
    super.onClose();
  }

  void setTechnique(String name) {
    if (isActive) stopBreathing();
    rxSelectedTechnique.value = name;
    _resetPhase();
  }

  void toggleMute() {
    rxIsMuted.value = !rxIsMuted.value;
    videoController?.setVolume(rxIsMuted.value ? 0.0 : 1.0);
    if (rxIsMuted.value) {
      _audioPlayer.setVolume(0.0);
    } else {
      _audioPlayer.setVolume(1.0);
    }
  }

  // Memulai Latihan Pernapasan
  void startBreathing() {
    rxIsActive.value = true;
    _resetPhase();
    _runBreathingCycle();
    if (selectedTechnique == 'Pernapasan 4-7-8') {
      videoController?.seekTo(Duration.zero);
      videoController?.play();
    } else if (selectedTechnique == 'Box Breathing') {
      _playBoxBreathingAudio();
    }
  }

  // Menghentikan Latihan
  void stopBreathing() {
    _timer?.cancel();
    rxIsActive.value = false;
    _resetPhase();
    if (selectedTechnique == 'Pernapasan 4-7-8') {
      videoController?.pause();
      videoController?.seekTo(Duration.zero);
    } else if (selectedTechnique == 'Box Breathing') {
      _stopBoxBreathingAudio();
    }
  }

  void _playBoxBreathingAudio() {
    try {
      _audioPlayer.setReleaseMode(ReleaseMode.loop);
      _audioPlayer.setVolume(rxIsMuted.value ? 0.0 : 1.0);
      _audioPlayer.play(AssetSource('videos/444.mp3')).catchError((e) {
        debugPrint("Error playing Box Breathing audio: $e");
      });
    } catch (e) {
      debugPrint("Error playing Box Breathing audio: $e");
    }
  }

  void _stopBoxBreathingAudio() {
    try {
      _audioPlayer.stop();
    } catch (e) {
      debugPrint("Error stopping Box Breathing audio: $e");
    }
  }

  void _resetPhase() {
    rxCurrentPhase.value = BreathingPhase.inhale;
    rxPhaseSeconds.value = configurations[selectedTechnique]?[BreathingPhase.inhale] ?? 4;
  }

  void _runBreathingCycle() {
    _playVoiceCue();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (rxPhaseSeconds.value > 1) {
        rxPhaseSeconds.value--;
      } else {
        _moveToNextPhase();
      }
    });
  }

  void _moveToNextPhase() {
    final config = configurations[selectedTechnique]!;
    
    switch (currentPhase) {
      case BreathingPhase.inhale:
        rxCurrentPhase.value = BreathingPhase.hold;
        break;
      case BreathingPhase.hold:
        rxCurrentPhase.value = BreathingPhase.exhale;
        break;
      case BreathingPhase.exhale:
        if (selectedTechnique == 'Box Breathing') {
          rxCurrentPhase.value = BreathingPhase.holdPost;
        } else {
          rxCurrentPhase.value = BreathingPhase.inhale; // Ulang siklus
        }
        break;
      case BreathingPhase.holdPost:
        rxCurrentPhase.value = BreathingPhase.inhale; // Ulang siklus
        break;
    }
    
    rxPhaseSeconds.value = config[currentPhase] ?? 4;
    _playVoiceCue();
  }

  // Mengambil instruksi teks dinamis untuk UI
  String getInstructionText() {
    if (!isActive) return 'Tekan tombol di bawah untuk mulai menenangkan diri';
    
    switch (currentPhase) {
      case BreathingPhase.inhale:
        return 'Tarik napas Anda perlahan...';
      case BreathingPhase.hold:
        return 'Tahan napas Anda...';
      case BreathingPhase.exhale:
        return 'Hembuskan napas perlahan...';
      case BreathingPhase.holdPost:
        return 'Tahan napas sebelum menarik kembali...';
    }
  }

  // Mengambil warna instruksi yang cocok
  String getPhaseNameString() {
    switch (currentPhase) {
      case BreathingPhase.inhale:
        return 'TARIK';
      case BreathingPhase.hold:
      case BreathingPhase.holdPost:
        return 'TAHAN';
      case BreathingPhase.exhale:
        return 'HEMBUS';
    }
  }

  // Memutar suara pemandu napas (Voice Cue) lokal luring
  void _playVoiceCue() {
    if (selectedTechnique == 'Box Breathing') return; // Skip voice cues since we play 444.mp3 in loop
    if (isMuted || !isActive) return;
    
    // Tentukan file panduan suara luring berdasarkan fase aktif
    // File lokal harus didaftarkan di pubspec.yaml assets nantinya.
    // Contoh path lokal: 'assets/audio/inhale.mp3'
    String soundFile = '';
    switch (currentPhase) {
      case BreathingPhase.inhale:
        soundFile = 'audio/inhale.mp3';
        break;
      case BreathingPhase.hold:
      case BreathingPhase.holdPost:
        soundFile = 'audio/hold.mp3';
        break;
      case BreathingPhase.exhale:
        soundFile = 'audio/exhale.mp3';
        break;
    }

    // Eksekusi pemutaran lokal secara aman agar tidak crash jika berkas belum ada
    try {
      _audioPlayer.play(AssetSource(soundFile)).catchError((e) {
        // Abaikan error luring jika berkas aset audio belum ditambahkan ke proyek
        debugPrint("Audio cue $soundFile will play when assets are installed.");
      });
    } catch (_) {
      // Graceful fallback
    }
  }
}
