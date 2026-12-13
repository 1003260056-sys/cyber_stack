import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../game_services.dart';
import '../ui/neon_theme.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';

/// 2. Main Menu – menu utama.
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key, required this.services});

  final GameServices services;

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  late Future<int> _highScore;

  @override
  void initState() {
    super.initState();
    _highScore = widget.services.highScoreStore.loadHighScore();
  }

  void _refresh() {
    setState(() {
      _highScore = widget.services.highScoreStore.loadHighScore();
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(neonRoute<void>(page));
    if (mounted) {
      _refresh();
    }
  }

  Future<void> _confirmExit() async {
    final exit = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeonPanel(
          color: NeonColors.red,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'EXIT GAME?',
                style: neonTextStyle(color: NeonColors.red, fontSize: 22),
              ),
              const SizedBox(height: 24),
              NeonButton(
                label: 'EXIT',
                color: NeonColors.red,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 12),
              NeonButton(
                label: 'CANCEL',
                filled: false,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (exit ?? false) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: Tween(begin: 0.95, end: 1.05).animate(
                      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                    ),
                    child: const StackLogo(scale: 0.8),
                  ),
                  const SizedBox(height: 24),
                  const GameTitle(fontSize: 38),
                  const SizedBox(height: 20),
                  FutureBuilder<int>(
                    future: _highScore,
                    builder: (context, snapshot) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: NeonColors.amber.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        'BEST SCORE: ${snapshot.data ?? 0}',
                        style: neonTextStyle(
                          color: NeonColors.amber,
                          fontSize: 14,
                          glow: 6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  NeonButton(
                    label: 'PLAY',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () =>
                        _open(LevelSelectScreen(services: widget.services)),
                  ),
                  const SizedBox(height: 14),
                  NeonButton(
                    label: 'SETTINGS',
                    icon: Icons.settings,
                    filled: false,
                    onPressed: () =>
                        _open(SettingsScreen(services: widget.services)),
                  ),
                  const SizedBox(height: 14),
                  NeonButton(
                    label: 'EXIT',
                    icon: Icons.power_settings_new,
                    color: NeonColors.red,
                    filled: false,
                    onPressed: _confirmExit,
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'v1.0.0  \u2022  IF140 Pemrograman Game Mobile',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
