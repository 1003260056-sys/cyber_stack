import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'audio/game_sound_effects.dart';
import 'storage/game_settings_store.dart';
import 'storage/high_score_store.dart';
import 'storage/progress_store.dart';

/// Kumpulan dependensi yang dibagikan ke semua layar.
class GameServices {
  GameServices({
    required this.highScoreStore,
    required this.soundEffects,
    required this.settingsStore,
    required this.progressStore,
    bool soundEnabled = true,
    bool hapticsEnabled = true,
  }) : soundEnabled = ValueNotifier(soundEnabled),
       hapticsEnabled = ValueNotifier(hapticsEnabled);

  final HighScoreStore highScoreStore;
  final GameSoundEffects soundEffects;
  final GameSettingsStore settingsStore;
  final ProgressStore progressStore;

  final ValueNotifier<bool> soundEnabled;
  final ValueNotifier<bool> hapticsEnabled;

  void setSoundEnabled(bool enabled) {
    soundEnabled.value = enabled;
    unawaited(
      _guard(() => settingsStore.saveSoundEnabled(enabled), 'sound settings'),
    );
  }

  void setHapticsEnabled(bool enabled) {
    hapticsEnabled.value = enabled;
    unawaited(
      _guard(
        () => settingsStore.saveHapticsEnabled(enabled),
        'haptic settings',
      ),
    );
  }

  /// Getaran ringan untuk umpan balik, hanya jika diaktifkan.
  void vibrate({bool heavy = false}) {
    if (!hapticsEnabled.value) {
      return;
    }
    unawaited(
      heavy ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact(),
    );
  }

  Future<void> _guard(Future<void> Function() action, String what) async {
    try {
      await action();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'cyber_stack',
          context: ErrorDescription('while saving $what'),
        ),
      );
    }
  }
}
