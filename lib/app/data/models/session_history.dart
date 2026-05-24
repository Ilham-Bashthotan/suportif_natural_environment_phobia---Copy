import 'package:hive/hive.dart';

part 'session_history.g.dart';

@HiveType(typeId: 1)
class SessionHistory extends HiveObject {
  @HiveField(0)
  final String idSesi; // Unique offline session ID (e.g. timestamp-based)

  @HiveField(1)
  final String idFobia; // 'acrophobia', 'thalassophobia', 'astraphobia'

  @HiveField(2)
  final int levelDimainkan; // Level played (1, 2, or 3)

  @HiveField(3)
  final DateTime waktuMulai; // Exact date and time when session started

  @HiveField(4)
  final int skorSudsAwal; // SUD score before session (1-10)

  @HiveField(5)
  final int skorSudsAkhir; // SUD score after session (1-10)

  @HiveField(6)
  final int durasiSesi; // Total seconds spent on 360° screen

  SessionHistory({
    required this.idSesi,
    required this.idFobia,
    required this.levelDimainkan,
    required this.waktuMulai,
    required this.skorSudsAwal,
    required this.skorSudsAkhir,
    required this.durasiSesi,
  });
}
