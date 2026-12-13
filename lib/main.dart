import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'audio/game_sound_effects.dart';
import 'game_services.dart';
import 'screens/splash_screen.dart';
import 'storage/game_settings_store.dart';
import 'storage/high_score_store.dart';
import 'storage/progress_store.dart';
import 'ui/neon_theme.dart';

Future<void> main() async {
  // Pastikan binding Flutter terinisialisasi sebelum menjalankan engine game
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final highScoreBox = await Hive.openBox<int>('cyber_stack');
  final progressBox = await Hive.openBox<int>('cyber_stack_progress');
  final settingsStore = HiveGameSettingsStore(
    await Hive.openBox<bool>('cyber_stack_settings'),
  );
  final soundEnabled = await settingsStore.loadSoundEnabled();
  final hapticsEnabled = await settingsStore.loadHapticsEnabled();
  runApp(
    CyberStackApp(
      services: GameServices(
        highScoreStore: HiveHighScoreStore(highScoreBox),
        soundEffects: FlameGameSoundEffects(),
        settingsStore: settingsStore,
        progressStore: HiveProgressStore(progressBox),
        soundEnabled: soundEnabled,
        hapticsEnabled: hapticsEnabled,
      ),
    ),
  );
}

/// Alur layar:
/// Splash -> Main Menu -> Level Selection -> Gameplay (Pause / Game Over)
/// -> Result. Settings dapat dibuka dari Main Menu maupun Pause.
class CyberStackApp extends StatelessWidget {
  const CyberStackApp({super.key, required this.services});

  final GameServices services;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cyber Stack - Neon Drop',
      debugShowCheckedModeBanner: false,
      // Menggunakan tema gelap Material 3 yang cocok dengan nuansa cyberpunk
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: NeonColors.background,
        colorScheme: const ColorScheme.dark(
          primary: NeonColors.cyan,
          secondary: NeonColors.purple,
          surface: NeonColors.panel,
        ),
      ),
      home: SplashScreen(services: services),
    );
  }
}
