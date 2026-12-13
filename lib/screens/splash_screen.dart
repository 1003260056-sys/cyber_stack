import 'package:material_ui/material_ui.dart';

import '../game_services.dart';
import '../ui/neon_theme.dart';
import 'main_menu_screen.dart';

/// 1. Splash Screen – tampilan pembuka dengan animasi logo neon.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.services});

  static const duration = Duration(milliseconds: 2800);

  final GameServices services;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _fade;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: SplashScreen.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _goToMenu();
        }
      })
      ..forward();
    _logoScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.4, curve: Curves.elasticOut),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.55, curve: Curves.easeIn),
    );
  }

  void _goToMenu() {
    if (_navigated || !mounted) {
      return;
    }
    _navigated = true;
    Navigator.of(context).pushReplacement(
      neonRoute<void>(MainMenuScreen(services: widget.services)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _statusText(double progress) {
    if (progress < 0.35) return 'BOOTING NEON CORE...';
    if (progress < 0.7) return 'LOADING GRID DATA...';
    if (progress < 1) return 'SYNCING BLOCKS...';
    return 'SYSTEM READY';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goToMenu,
        child: NeonBackground(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: _logoScale.value,
                      child: const StackLogo(),
                    ),
                    const SizedBox(height: 32),
                    Opacity(
                      opacity: _fade.value,
                      child: const GameTitle(),
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: 220,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _controller.value,
                          minHeight: 6,
                          color: NeonColors.cyan,
                          backgroundColor: NeonColors.panel,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _statusText(_controller.value),
                      style: neonTextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        glow: 0,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
