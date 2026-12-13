import 'package:material_ui/material_ui.dart';

import '../game_result.dart';
import '../game_services.dart';
import '../levels/game_level.dart';
import '../ui/neon_theme.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';

/// 7. Result Screen – menampilkan skor dan pencapaian.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.services, required this.result});

  final GameServices services;
  final GameResult result;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward();

  GameResult get _result => widget.result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play(GameLevel level) {
    Navigator.of(context).pushReplacement(
      neonRoute<void>(GameScreen(services: widget.services, level: level)),
    );
  }

  void _openLevels() {
    // Kembali ke Main Menu lalu buka Level Selection yang baru (data segar).
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    navigator.push(neonRoute<void>(LevelSelectScreen(services: widget.services)));
  }

  void _goToMainMenu() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String get _title {
    if (_result.level.isEndless) return 'RUN COMPLETE';
    return _result.cleared ? 'MISSION COMPLETE' : 'MISSION FAILED';
  }

  Color get _accent {
    if (_result.level.isEndless) return NeonColors.cyan;
    return _result.cleared ? NeonColors.green : NeonColors.red;
  }

  @override
  Widget build(BuildContext context) {
    final next = _result.cleared ? _result.level.next : null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _openLevels();
      },
      child: Scaffold(
        body: NeonBackground(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  children: [
                    Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: neonTextStyle(
                        color: _accent,
                        fontSize: 28,
                        glow: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_result.level.label}  \u2022  ${_result.level.name}',
                      style: const TextStyle(
                        color: Colors.white60,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _AnimatedStars(
                      controller: _controller,
                      stars: _result.stars,
                    ),
                    const SizedBox(height: 16),
                    _buildScore(),
                    const SizedBox(height: 20),
                    _buildStats(),
                    const SizedBox(height: 20),
                    _buildAchievements(),
                    const SizedBox(height: 24),
                    if (next != null) ...[
                      NeonButton(
                        label: 'NEXT LEVEL',
                        icon: Icons.skip_next_rounded,
                        color: NeonColors.green,
                        onPressed: () => _play(next),
                      ),
                      const SizedBox(height: 12),
                    ],
                    NeonButton(
                      label: 'PLAY AGAIN',
                      icon: Icons.replay,
                      filled: next == null,
                      onPressed: () => _play(_result.level),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: NeonButton(
                            label: 'LEVELS',
                            filled: false,
                            color: NeonColors.purple,
                            onPressed: _openLevels,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: NeonButton(
                            label: 'MENU',
                            filled: false,
                            color: Colors.white70,
                            onPressed: _goToMainMenu,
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
    );
  }

  Widget _buildScore() {
    return NeonPanel(
      color: _accent,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      child: Column(
        children: [
          const Text(
            'FINAL SCORE',
            style: TextStyle(color: Colors.white54, letterSpacing: 3),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final value = Curves.easeOut.transform(_controller.value);
              return Text(
                '${(_result.score * value).round()}',
                style: neonTextStyle(fontSize: 52, glow: 20),
              );
            },
          ),
          if (_result.isNewBest)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: NeonColors.amber,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'NEW BEST!',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            )
          else
            Text(
              'BEST: ${_result.bestScore}',
              style: const TextStyle(color: Colors.white70, letterSpacing: 2),
            ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    final target = _result.level.targetBlocks;
    final stats = [
      (
        icon: Icons.layers,
        label: 'BLOCKS',
        value: target == null
            ? '${_result.blocksPlaced}'
            : '${_result.blocksPlaced}/$target',
      ),
      (
        icon: Icons.center_focus_strong,
        label: 'PERFECT',
        value: '${_result.perfectPlacements}',
      ),
      (icon: Icons.bolt, label: 'MAX COMBO', value: 'x${_result.maxCombo}'),
    ];
    return Row(
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: NeonColors.panel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: NeonColors.purple.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                children: [
                  Icon(stats[i].icon, color: NeonColors.purple, size: 20),
                  const SizedBox(height: 4),
                  Text(
                    stats[i].value,
                    style: neonTextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      glow: 0,
                    ),
                  ),
                  Text(
                    stats[i].label,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAchievements() {
    final achievements = _result.achievements;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NeonColors.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NeonColors.amber.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ACHIEVEMENTS',
            style: neonTextStyle(color: NeonColors.amber, fontSize: 14),
          ),
          const SizedBox(height: 10),
          for (final achievement in achievements)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Icon(
                    achievement.unlocked
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: achievement.unlocked
                        ? NeonColors.green
                        : Colors.white24,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          achievement.title,
                          style: TextStyle(
                            color: achievement.unlocked
                                ? Colors.white
                                : Colors.white38,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          achievement.description,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AnimatedStars extends StatelessWidget {
  const _AnimatedStars({required this.controller, required this.stars});

  final AnimationController controller;
  final int stars;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Transform.scale(
                scale: i < stars
                    ? Curves.elasticOut.transform(
                        ((controller.value - i * 0.2) / 0.5).clamp(0.0, 1.0),
                      )
                    : 1,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 6,
                    right: 6,
                    top: i == 1 ? 0 : 14,
                  ),
                  child: Icon(
                    i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: i == 1 ? 64 : 50,
                    color: i < stars ? NeonColors.amber : Colors.white24,
                    shadows: [
                      if (i < stars)
                        Shadow(
                          color: NeonColors.amber.withValues(alpha: 0.8),
                          blurRadius: 16,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
