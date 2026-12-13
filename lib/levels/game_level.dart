import 'package:material_ui/material_ui.dart';

/// Konfigurasi satu level permainan.
///
/// [targetBlocks] bernilai `null` untuk mode Endless (tanpa target).
class GameLevel {
  const GameLevel({
    required this.number,
    required this.name,
    required this.subtitle,
    required this.initialSpeed,
    required this.speedIncrement,
    required this.maximumSpeed,
    required this.initialBlockWidth,
    required this.targetBlocks,
    required this.blockColor,
  });

  final int number;
  final String name;
  final String subtitle;
  final double initialSpeed;
  final double speedIncrement;
  final double maximumSpeed;
  final double initialBlockWidth;
  final int? targetBlocks;
  final Color blockColor;

  bool get isEndless => targetBlocks == null;

  String get label => isEndless ? 'ENDLESS' : 'LEVEL $number';

  /// Mode tanpa batas, menggunakan parameter klasik permainan.
  static const endless = GameLevel(
    number: 0,
    name: 'ENDLESS',
    subtitle: 'Tumpuk setinggi mungkin',
    initialSpeed: 200,
    speedIncrement: 15,
    maximumSpeed: 600,
    initialBlockWidth: 120,
    targetBlocks: null,
    blockColor: Colors.purpleAccent,
  );

  /// Level berikutnya, atau `null` jika ini level terakhir / mode endless.
  GameLevel? get next {
    if (isEndless || number >= campaignLevels.length) {
      return null;
    }
    return campaignLevels[number];
  }
}

/// Daftar level kampanye, diurutkan dari yang paling mudah.
const campaignLevels = <GameLevel>[
  GameLevel(
    number: 1,
    name: 'NEON DISTRICT',
    subtitle: 'Pemanasan di jalanan neon',
    initialSpeed: 150,
    speedIncrement: 8,
    maximumSpeed: 320,
    initialBlockWidth: 150,
    targetBlocks: 8,
    blockColor: Colors.purpleAccent,
  ),
  GameLevel(
    number: 2,
    name: 'DATA HIGHWAY',
    subtitle: 'Arus data makin cepat',
    initialSpeed: 190,
    speedIncrement: 12,
    maximumSpeed: 420,
    initialBlockWidth: 130,
    targetBlocks: 10,
    blockColor: Colors.pinkAccent,
  ),
  GameLevel(
    number: 3,
    name: 'GRID CORE',
    subtitle: 'Masuk ke inti jaringan',
    initialSpeed: 230,
    speedIncrement: 15,
    maximumSpeed: 500,
    initialBlockWidth: 120,
    targetBlocks: 12,
    blockColor: Colors.lightGreenAccent,
  ),
  GameLevel(
    number: 4,
    name: 'QUANTUM SPIRE',
    subtitle: 'Menara kuantum yang labil',
    initialSpeed: 270,
    speedIncrement: 18,
    maximumSpeed: 580,
    initialBlockWidth: 110,
    targetBlocks: 14,
    blockColor: Colors.orangeAccent,
  ),
  GameLevel(
    number: 5,
    name: 'SINGULARITY',
    subtitle: 'Batas akhir sistem',
    initialSpeed: 320,
    speedIncrement: 22,
    maximumSpeed: 680,
    initialBlockWidth: 100,
    targetBlocks: 16,
    blockColor: Colors.redAccent,
  ),
];
