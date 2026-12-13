import 'levels/game_level.dart';

/// Pencapaian yang ditampilkan di Result Screen.
class Achievement {
  const Achievement({
    required this.title,
    required this.description,
    required this.unlocked,
  });

  final String title;
  final String description;
  final bool unlocked;
}

/// Ringkasan hasil satu sesi permainan.
class GameResult {
  const GameResult({
    required this.level,
    required this.score,
    required this.blocksPlaced,
    required this.perfectPlacements,
    required this.maxCombo,
    required this.cleared,
    this.isNewBest = false,
    this.bestScore = 0,
  });

  static const comboTarget = 3;
  static const perfectTarget = 5;
  static const endlessStarScores = [10, 25, 45];

  final GameLevel level;
  final int score;
  final int blocksPlaced;
  final int perfectPlacements;
  final int maxCombo;
  final bool cleared;
  final bool isNewBest;
  final int bestScore;

  /// Jumlah bintang (0 - 3).
  int get stars {
    if (level.isEndless) {
      return endlessStarScores.where((target) => score >= target).length;
    }
    if (!cleared) {
      return 0;
    }
    var stars = 1;
    if (maxCombo >= comboTarget) {
      stars++;
    }
    if (perfectPlacements >= (level.targetBlocks! / 2).ceil()) {
      stars++;
    }
    return stars;
  }

  List<Achievement> get achievements => [
    if (!level.isEndless)
      Achievement(
        title: 'SYSTEM CLEARED',
        description: 'Selesaikan ${level.targetBlocks} blok',
        unlocked: cleared,
      )
    else
      Achievement(
        title: 'SKY HACKER',
        description: 'Capai skor ${endlessStarScores.last}',
        unlocked: score >= endlessStarScores.last,
      ),
    Achievement(
      title: 'COMBO MASTER',
      description: 'Raih combo x$comboTarget',
      unlocked: maxCombo >= comboTarget,
    ),
    Achievement(
      title: 'PERFECTIONIST',
      description: '$perfectTarget penempatan sempurna',
      unlocked: perfectPlacements >= perfectTarget,
    ),
    Achievement(
      title: 'NEW RECORD',
      description: 'Pecahkan skor terbaik',
      unlocked: isNewBest,
    ),
  ];

  GameResult copyWith({bool? isNewBest, int? bestScore}) => GameResult(
    level: level,
    score: score,
    blocksPlaced: blocksPlaced,
    perfectPlacements: perfectPlacements,
    maxCombo: maxCombo,
    cleared: cleared,
    isNewBest: isNewBest ?? this.isNewBest,
    bestScore: bestScore ?? this.bestScore,
  );
}
