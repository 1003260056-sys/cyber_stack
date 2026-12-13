import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game_result.dart';
import '../game_services.dart';
import '../games/cyber_stack_game.dart';
import '../levels/game_level.dart';
import '../ui/neon_theme.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

/// 4. Gameplay Screen – layar permainan.
///
/// Berisi juga overlay 5. Pause Screen dan 6. Game Over.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.services,
    this.level = GameLevel.endless,
  });

  final GameServices services;
  final GameLevel level;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final CyberStackGame _game;
  bool _showGameOver = false;
  Future<GameResult>? _savedResult;

  GameServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _game = CyberStackGame(
      highScoreStore: _services.highScoreStore,
      soundEffects: _services.soundEffects,
      soundEnabled: _services.soundEnabled.value,
      level: widget.level,
      onGameEnded: _handleGameEnded,
      onPlacement: (isPerfect) => _services.vibrate(heavy: isPerfect),
    );
    _services.soundEnabled.addListener(_syncSound);
  }

  @override
  void dispose() {
    _services.soundEnabled.removeListener(_syncSound);
    super.dispose();
  }

  void _syncSound() {
    if (!mounted) {
      return;
    }
    setState(() => _game.soundEnabled = _services.soundEnabled.value);
  }

  void _handleGameEnded() {
    _services.vibrate(heavy: true);
    _savedResult = _saveResult(_game.result);
    if (mounted) {
      setState(() => _showGameOver = true);
    }
  }

  Future<GameResult> _saveResult(GameResult result) async {
    try {
      final store = _services.progressStore;
      final isNewBest = await store.saveResult(
        level: result.level.number,
        score: result.score,
        stars: result.stars,
        cleared: result.cleared,
      );
      final best = await store.loadBestScore(result.level.number);
      return result.copyWith(isNewBest: isNewBest, bestScore: best);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'cyber_stack',
          context: ErrorDescription('while saving level progress'),
        ),
      );
      return result;
    }
  }

  void _togglePause() {
    setState(() {
      if (_game.isPaused) {
        _game.resumeGame();
      } else {
        _game.pauseGame();
      }
    });
  }

  void _toggleSound() {
    _services.setSoundEnabled(!_services.soundEnabled.value);
  }

  void _restart() {
    setState(() {
      _game.restart();
      _showGameOver = false;
      _savedResult = null;
    });
  }

  Future<void> _openSettings() async {
    await Navigator.of(
      context,
    ).push(neonRoute<void>(SettingsScreen(services: _services)));
    if (mounted) {
      setState(() {});
    }
  }

  void _goToMainMenu() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _viewResult() async {
    final result = await (_savedResult ?? Future.value(_game.result));
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      neonRoute<void>(ResultScreen(services: _services, result: result)),
    );
  }

  void _handleBack() {
    if (_showGameOver) {
      Navigator.of(context).pop();
    } else if (_game.isPaused) {
      _togglePause();
    } else if (_game.isStarted) {
      _togglePause();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final soundEnabled = _services.soundEnabled.value;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: GameWidget(game: _game)),
            if (!_showGameOver)
              Positioned(
                top: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton.filledTonal(
                          onPressed: _togglePause,
                          tooltip: _game.isPaused
                              ? 'Resume game'
                              : 'Pause game',
                          icon: Icon(
                            _game.isPaused ? Icons.play_arrow : Icons.pause,
                          ),
                        ),
                        const SizedBox(height: 8),
                        IconButton.filledTonal(
                          onPressed: _toggleSound,
                          tooltip: soundEnabled ? 'Mute sound' : 'Enable sound',
                          icon: Icon(
                            soundEnabled ? Icons.volume_up : Icons.volume_off,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (_game.isPaused) ...[
              Positioned.fill(
                child: Container(color: Colors.black.withValues(alpha: 0.65)),
              ),
              Center(child: _buildPauseMenu()),
            ],
            if (_showGameOver) ...[
              Positioned.fill(
                child: Container(color: Colors.black.withValues(alpha: 0.7)),
              ),
              Center(child: _buildGameOver()),
            ],
          ],
        ),
      ),
    );
  }

  /// 5. Pause Screen.
  Widget _buildPauseMenu() {
    return NeonPanel(
      width: 290,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'GAME PAUSED',
            style: neonTextStyle(color: Colors.white, fontSize: 22, glow: 0),
          ),
          const SizedBox(height: 6),
          Text(
            widget.level.label,
            style: neonTextStyle(color: widget.level.blockColor, fontSize: 13),
          ),
          const SizedBox(height: 22),
          NeonButton(label: 'RESUME', onPressed: _togglePause),
          const SizedBox(height: 14),
          NeonButton(label: 'RESTART', filled: false, onPressed: _restart),
          const SizedBox(height: 14),
          NeonButton(
            label: 'SETTINGS',
            filled: false,
            onPressed: _openSettings,
          ),
          const SizedBox(height: 14),
          NeonButton(
            label: 'MAIN MENU',
            color: NeonColors.red,
            filled: false,
            onPressed: _goToMainMenu,
          ),
        ],
      ),
    );
  }

  /// 6. Game Over.
  Widget _buildGameOver() {
    final cleared = _game.isLevelCleared;
    final color = cleared ? NeonColors.green : NeonColors.red;
    return NeonPanel(
      width: 300,
      color: color,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            cleared ? Icons.verified_rounded : Icons.warning_amber_rounded,
            color: color,
            size: 44,
          ),
          const SizedBox(height: 8),
          Text(
            cleared ? 'LEVEL CLEARED' : 'GAME OVER',
            style: neonTextStyle(color: color, fontSize: 26, glow: 16),
          ),
          const SizedBox(height: 6),
          Text(
            widget.level.label,
            style: const TextStyle(color: Colors.white60, letterSpacing: 2),
          ),
          const SizedBox(height: 18),
          const Text(
            'SCORE',
            style: TextStyle(color: Colors.white54, letterSpacing: 2),
          ),
          Text(
            '${_game.score}',
            style: neonTextStyle(fontSize: 44, glow: 18),
          ),
          const SizedBox(height: 22),
          NeonButton(
            label: 'VIEW RESULT',
            icon: Icons.emoji_events,
            color: color,
            onPressed: _viewResult,
          ),
          const SizedBox(height: 14),
          NeonButton(
            label: 'RETRY',
            icon: Icons.replay,
            filled: false,
            onPressed: _restart,
          ),
          const SizedBox(height: 14),
          NeonButton(
            label: 'MAIN MENU',
            icon: Icons.home,
            filled: false,
            color: Colors.white70,
            onPressed: _goToMainMenu,
          ),
        ],
      ),
    );
  }
}
