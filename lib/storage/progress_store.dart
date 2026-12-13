import 'dart:math' as math;

import 'package:hive/hive.dart';

/// Menyimpan progres level: level yang terbuka, skor terbaik, dan bintang.
abstract interface class ProgressStore {
  Future<int> loadUnlockedLevel();

  Future<int> loadBestScore(int level);

  Future<int> loadStars(int level);

  /// Menyimpan hasil permainan. Mengembalikan `true` jika skor ini adalah
  /// rekor baru untuk level tersebut.
  Future<bool> saveResult({
    required int level,
    required int score,
    required int stars,
    required bool cleared,
  });

  Future<void> reset();
}

class HiveProgressStore implements ProgressStore {
  HiveProgressStore(this._box);

  static const _unlockedLevelKey = 'unlockedLevel';

  final Box<int> _box;

  static String _bestKey(int level) => 'best_level_$level';

  static String _starsKey(int level) => 'stars_level_$level';

  @override
  Future<int> loadUnlockedLevel() async => _box.get(_unlockedLevelKey) ?? 1;

  @override
  Future<int> loadBestScore(int level) async => _box.get(_bestKey(level)) ?? 0;

  @override
  Future<int> loadStars(int level) async => _box.get(_starsKey(level)) ?? 0;

  @override
  Future<bool> saveResult({
    required int level,
    required int score,
    required int stars,
    required bool cleared,
  }) async {
    final previousBest = await loadBestScore(level);
    final isNewBest = score > previousBest;
    if (isNewBest) {
      await _box.put(_bestKey(level), score);
    }
    final previousStars = await loadStars(level);
    if (stars > previousStars) {
      await _box.put(_starsKey(level), stars);
    }
    if (cleared) {
      final unlocked = await loadUnlockedLevel();
      await _box.put(_unlockedLevelKey, math.max(unlocked, level + 1));
    }
    return isNewBest;
  }

  @override
  Future<void> reset() => _box.clear();
}

/// Implementasi di memori, berguna untuk pengujian.
class InMemoryProgressStore implements ProgressStore {
  int unlockedLevel = 1;
  final Map<int, int> bestScores = {};
  final Map<int, int> stars = {};

  @override
  Future<int> loadUnlockedLevel() async => unlockedLevel;

  @override
  Future<int> loadBestScore(int level) async => bestScores[level] ?? 0;

  @override
  Future<int> loadStars(int level) async => stars[level] ?? 0;

  @override
  Future<bool> saveResult({
    required int level,
    required int score,
    required int stars,
    required bool cleared,
  }) async {
    final isNewBest = score > (bestScores[level] ?? 0);
    if (isNewBest) {
      bestScores[level] = score;
    }
    this.stars[level] = math.max(this.stars[level] ?? 0, stars);
    if (cleared) {
      unlockedLevel = math.max(unlockedLevel, level + 1);
    }
    return isNewBest;
  }

  @override
  Future<void> reset() async {
    unlockedLevel = 1;
    bestScores.clear();
    stars.clear();
  }
}
