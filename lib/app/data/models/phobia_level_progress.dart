import 'package:hive/hive.dart';

part 'phobia_level_progress.g.dart';

@HiveType(typeId: 0)
class PhobiaLevelProgress extends HiveObject {
  @HiveField(0)
  final String idFobia; // 'acrophobia', 'thalassophobia', 'astraphobia'

  @HiveField(1)
  int levelTerbuka; // 1, 2, or 3 (Level 1 is open by default)

  @HiveField(2)
  int totalSesiSelesai; // Accumulation of completed sessions

  PhobiaLevelProgress({
    required this.idFobia,
    this.levelTerbuka = 1,
    this.totalSesiSelesai = 0,
  });
}
