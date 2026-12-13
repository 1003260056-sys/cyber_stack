import 'package:material_ui/material_ui.dart';

import '../game_services.dart';
import '../levels/game_level.dart';
import '../ui/neon_theme.dart';
import 'game_screen.dart';

class _LevelProgress {
  const _LevelProgress({
    required this.unlockedLevel,
    required this.stars,
    required this.bestScores,
    required this.endlessBest,
  });

  final int unlockedLevel;
  final Map<int, int> stars;
  final Map<int, int> bestScores;
  final int endlessBest;
}

/// 3. Level Selection – pemilihan level.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key, required this.services});

  final GameServices services;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late Future<_LevelProgress> _progress = _loadProgress();

  Future<_LevelProgress> _loadProgress() async {
    final store = widget.services.progressStore;
    final stars = <int, int>{};
    final bestScores = <int, int>{};
    for (final level in campaignLevels) {
      stars[level.number] = await store.loadStars(level.number);
      bestScores[level.number] = await store.loadBestScore(level.number);
    }
    return _LevelProgress(
      unlockedLevel: await store.loadUnlockedLevel(),
      stars: stars,
      bestScores: bestScores,
      endlessBest: await store.loadBestScore(GameLevel.endless.number),
    );
  }

  Future<void> _play(GameLevel level) async {
    await Navigator.of(
      context,
    ).push(neonRoute<void>(GameScreen(services: widget.services, level: level)));
    if (mounted) {
      setState(() => _progress = _loadProgress());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
        child: Column(
          children: [
            const NeonHeader(title: 'SELECT LEVEL'),
            Expanded(
              child: FutureBuilder<_LevelProgress>(
                future: _progress,
                builder: (context, snapshot) {
                  final progress = snapshot.data;
                  if (progress == null) {
                    return const Center(
                      child: CircularProgressIndicator(color: NeonColors.cyan),
                    );
                  }
                  final totalStars = progress.stars.values.fold(
                    0,
                    (sum, value) => sum + value,
                  );
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: NeonColors.amber,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$totalStars / ${campaignLevels.length * 3}',
                              style: neonTextStyle(
                                color: NeonColors.amber,
                                fontSize: 14,
                                glow: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final level in campaignLevels)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _LevelCard(
                            level: level,
                            locked: level.number > progress.unlockedLevel,
                            stars: progress.stars[level.number] ?? 0,
                            bestScore: progress.bestScores[level.number] ?? 0,
                            onTap: () => _play(level),
                          ),
                        ),
                      const SizedBox(height: 6),
                      _LevelCard(
                        level: GameLevel.endless,
                        locked: false,
                        stars: -1,
                        bestScore: progress.endlessBest,
                        onTap: () => _play(GameLevel.endless),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.locked,
    required this.stars,
    required this.bestScore,
    required this.onTap,
  });

  final GameLevel level;
  final bool locked;

  /// `-1` berarti bintang tidak ditampilkan (mode endless).
  final int stars;
  final int bestScore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = locked ? Colors.white24 : level.blockColor;
    return Opacity(
      opacity: locked ? 0.6 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: locked ? null : onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: NeonColors.panel,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color, width: 1.5),
              boxShadow: [
                if (!locked)
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: 14,
                  ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color),
                  ),
                  child: locked
                      ? const Icon(Icons.lock, color: Colors.white54)
                      : level.isEndless
                      ? Icon(Icons.all_inclusive, color: color)
                      : Text(
                          '${level.number}',
                          style: neonTextStyle(color: color, fontSize: 24),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.name,
                        style: neonTextStyle(
                          color: locked ? Colors.white54 : Colors.white,
                          fontSize: 16,
                          glow: 0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        locked
                            ? 'Selesaikan level ${level.number - 1} untuk membuka'
                            : level.isEndless
                            ? level.subtitle
                            : '${level.subtitle} \u2022 ${level.targetBlocks} blok',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                      if (!locked) ...[
                        const SizedBox(height: 6),
                        Text(
                          'BEST: $bestScore',
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (stars >= 0) StarRow(stars: stars, size: 18),
                if (!locked && stars < 0)
                  Icon(Icons.chevron_right, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
