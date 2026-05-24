import 'package:get/get.dart';
import '../../../data/services/database_service.dart';

class ProgressSession {
  final String id;
  final String phobiaName;
  final int level;
  final DateTime date;
  final int sudsPre;
  final int sudsPost;
  final int durationSeconds;

  ProgressSession({
    required this.id,
    required this.phobiaName,
    required this.level,
    required this.date,
    required this.sudsPre,
    required this.sudsPost,
    required this.durationSeconds,
  });
}

class ProgressController extends GetxController {
  // Filter Fobia yang terpilih ('Semua', 'Acrophobia', 'Thalassophobia', 'Astraphobia')
  final rxSelectedFilter = 'Semua'.obs;
  String get selectedFilter => rxSelectedFilter.value;

  // Real-time reactive session history loaded from Hive
  final rxSessions = <ProgressSession>[].obs;

  late final DatabaseService _dbService;

  @override
  void onInit() {
    super.onInit();
    try {
      _dbService = Get.find<DatabaseService>();
      loadSessions();
    } catch (_) {
      // Fallback in case of initialization order issues
    }
  }

  // Load and map sessions from Hive database
  void loadSessions() {
    try {
      final hiveSessions = _dbService.getAllSessions();
      rxSessions.value = hiveSessions.map((s) => ProgressSession(
        id: s.idSesi,
        phobiaName: _mapPhobiaIdToName(s.idFobia),
        level: s.levelDimainkan,
        date: s.waktuMulai,
        sudsPre: s.skorSudsAwal,
        sudsPost: s.skorSudsAkhir,
        durationSeconds: s.durasiSesi,
      )).toList();
    } catch (_) {}
  }

  // Map lowcase phobia key back to capitalized name for UI compatibility
  String _mapPhobiaIdToName(String id) {
    final lower = id.toLowerCase();
    if (lower == 'acrophobia') return 'Acrophobia';
    if (lower == 'thalassophobia') return 'Thalassophobia';
    if (lower == 'astraphobia') return 'Astraphobia';
    return id.capitalizeFirst ?? id;
  }

  void setFilter(String value) {
    rxSelectedFilter.value = value;
  }

  // Mendapatkan riwayat latihan yang sudah difilter
  List<ProgressSession> getFilteredHistory() {
    if (selectedFilter == 'Semua') {
      return rxSessions;
    }
    return rxSessions.where((s) => s.phobiaName == selectedFilter).toList();
  }

  // Statistik Ringkasan: Total Sesi
  int getTotalSessions(String phobiaName) {
    return rxSessions.where((s) => s.phobiaName == phobiaName).length;
  }

  // Statistik Ringkasan: Level Tertinggi yang Dicapai
  int getHighestLevel(String phobiaName) {
    try {
      final progress = _dbService.getProgress(phobiaName);
      return progress.levelTerbuka;
    } catch (_) {
      return 1;
    }
  }

  // Statistik Ringkasan: Rata-rata Penurunan Kecemasan SUDS
  double getAverageReduction() {
    final sessions = getFilteredHistory();
    if (sessions.isEmpty) return 0.0;
    
    int totalReduction = 0;
    for (var session in sessions) {
      totalReduction += (session.sudsPre - session.sudsPost);
    }
    return totalReduction / sessions.length;
  }

  String formatDuration(int seconds) {
    int minutes = seconds ~/ 60;
    return '$minutes Menit';
  }

  String formatDateString(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

