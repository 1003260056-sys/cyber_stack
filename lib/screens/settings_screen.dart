import 'package:material_ui/material_ui.dart';

import '../game_services.dart';
import '../ui/neon_theme.dart';

/// 8. Settings – pengaturan suara dan permainan.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.services});

  final GameServices services;

  Future<void> _confirmReset(BuildContext context) async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeonPanel(
          color: NeonColors.red,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'RESET PROGRESS?',
                style: neonTextStyle(color: NeonColors.red, fontSize: 20),
              ),
              const SizedBox(height: 12),
              const Text(
                'Semua level, bintang, dan skor terbaik per level akan dihapus.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              NeonButton(
                label: 'RESET',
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
    if (!(reset ?? false)) {
      return;
    }
    await services.progressStore.reset();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: NeonColors.panel,
          content: Text(
            'Progres berhasil direset',
            style: TextStyle(color: NeonColors.cyan),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
        child: Column(
          children: [
            const NeonHeader(title: 'SETTINGS'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const _SectionTitle('AUDIO'),
                  ValueListenableBuilder<bool>(
                    valueListenable: services.soundEnabled,
                    builder: (context, enabled, _) => _SettingTile(
                      icon: enabled ? Icons.volume_up : Icons.volume_off,
                      title: 'Sound Effects',
                      subtitle: 'Suara saat blok ditempatkan & game over',
                      value: enabled,
                      onChanged: services.setSoundEnabled,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle('GAMEPLAY'),
                  ValueListenableBuilder<bool>(
                    valueListenable: services.hapticsEnabled,
                    builder: (context, enabled, _) => _SettingTile(
                      icon: Icons.vibration,
                      title: 'Vibration',
                      subtitle: 'Getaran saat menempatkan blok',
                      value: enabled,
                      onChanged: services.setHapticsEnabled,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _confirmReset(context),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: NeonColors.panel,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: NeonColors.red.withValues(alpha: 0.7),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.delete_forever, color: NeonColors.red),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Reset Progress',
                                    style: TextStyle(
                                      color: NeonColors.red,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Kunci ulang level & hapus bintang',
                                    style: TextStyle(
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
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _SectionTitle('HOW TO PLAY'),
                  const _InfoCard(
                    lines: [
                      'Tap layar untuk menjatuhkan blok yang bergerak.',
                      'Bagian blok yang tidak menumpuk akan terpotong.',
                      'Penempatan tepat di tengah = PERFECT & combo bonus.',
                      'Capai target blok untuk menyelesaikan level.',
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        text,
        style: neonTextStyle(color: NeonColors.purple, fontSize: 13, glow: 6),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = value ? NeonColors.cyan : Colors.white38;
    return Material(
      color: NeonColors.panel,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.7)),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.black,
        activeTrackColor: NeonColors.cyan,
        secondary: Icon(icon, color: color),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NeonColors.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NeonColors.cyan.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('\u25B8 ', style: TextStyle(color: NeonColors.cyan)),
                  Expanded(
                    child: Text(
                      line,
                      style: const TextStyle(color: Colors.white70),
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
