import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/phobia_level_progress.dart';
import '../models/session_history.dart';

class DatabaseService extends GetxService {
  late Box<PhobiaLevelProgress> _progressBox;
  late Box<SessionHistory> _historyBox;
  late Box _settingsBox;

  final rxIsPremium = false.obs;

  Future<DatabaseService> init() async {
    await Hive.initFlutter();

    // Register Adapters
    Hive.registerAdapter(PhobiaLevelProgressAdapter());
    Hive.registerAdapter(SessionHistoryAdapter());

    // Open Boxes
    _progressBox = await Hive.openBox<PhobiaLevelProgress>('phobia_progress');
    _historyBox = await Hive.openBox<SessionHistory>('session_history');
    _settingsBox = await Hive.openBox('settings');

    // Load initial premium state
    rxIsPremium.value = _settingsBox.get('isPremium', defaultValue: false);

    // Seed default progress if empty
    if (_progressBox.isEmpty) {
      await _progressBox.put('acrophobia', PhobiaLevelProgress(idFobia: 'acrophobia'));
      await _progressBox.put('thalassophobia', PhobiaLevelProgress(idFobia: 'thalassophobia'));
      await _progressBox.put('astraphobia', PhobiaLevelProgress(idFobia: 'astraphobia'));
    }

    return this;
  }

  // Get and set premium status
  bool get isPremium => rxIsPremium.value;

  Future<void> setPremiumStatus(bool value) async {
    await _settingsBox.put('isPremium', value);
    rxIsPremium.value = value;
  }

  // Reset database back to default state
  Future<void> resetDatabase() async {
    await _historyBox.clear();
    await _progressBox.clear();
    
    // Seed default progress again
    await _progressBox.put('acrophobia', PhobiaLevelProgress(idFobia: 'acrophobia'));
    await _progressBox.put('thalassophobia', PhobiaLevelProgress(idFobia: 'thalassophobia'));
    await _progressBox.put('astraphobia', PhobiaLevelProgress(idFobia: 'astraphobia'));
  }

  // Get progress for a specific phobia
  PhobiaLevelProgress getProgress(String idFobia) {
    final key = idFobia.toLowerCase();
    return _progressBox.get(key) ?? PhobiaLevelProgress(idFobia: key);
  }

  // Get all session history
  List<SessionHistory> getAllSessions() {
    return _historyBox.values.toList();
  }

  // Get session history for a specific phobia
  List<SessionHistory> getSessionsByPhobia(String idFobia) {
    final key = idFobia.toLowerCase();
    return _historyBox.values.where((s) => s.idFobia == key).toList();
  }

  // Save session & update level progress
  Future<void> saveSession({
    required String phobiaId,
    required int levelDimainkan,
    required DateTime waktuMulai,
    required int skorSudsAwal,
    required int skorSudsAkhir,
    required int durasiSesi,
  }) async {
    final key = phobiaId.toLowerCase();
    final idSesi = DateTime.now().millisecondsSinceEpoch.toString();

    final newSession = SessionHistory(
      idSesi: idSesi,
      idFobia: key,
      levelDimainkan: levelDimainkan,
      waktuMulai: waktuMulai,
      skorSudsAwal: skorSudsAwal,
      skorSudsAkhir: skorSudsAkhir,
      durasiSesi: durasiSesi,
    );

    // Save history
    await _historyBox.add(newSession);

    // Update phobia level progress
    final progress = getProgress(key);
    progress.totalSesiSelesai += 1;

    // Check level-unlocking gating logic
    if (levelDimainkan == progress.levelTerbuka && progress.levelTerbuka < 3) {
      progress.levelTerbuka += 1;
    }

    await _progressBox.put(key, progress);
  }
}
