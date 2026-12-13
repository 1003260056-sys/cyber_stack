import 'package:material_ui/material_ui.dart';

/// Palet warna neon cyberpunk yang dipakai di seluruh layar.
abstract final class NeonColors {
  static const background = Color(0xFF05070F);
  static const panel = Color(0xFF0D121F);
  static const cyan = Colors.cyanAccent;
  static const purple = Colors.purpleAccent;
  static const amber = Colors.amberAccent;
  static const red = Colors.redAccent;
  static const green = Colors.greenAccent;
}

TextStyle neonTextStyle({
  Color color = NeonColors.cyan,
  double fontSize = 16,
  double letterSpacing = 2,
  FontWeight fontWeight = FontWeight.bold,
  double glow = 12,
}) {
  return TextStyle(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    shadows: [
      if (glow > 0)
        Shadow(color: color.withValues(alpha: 0.8), blurRadius: glow),
    ],
  );
}

/// Latar belakang gelap dengan grid neon bergaya synthwave.
class NeonBackground extends StatelessWidget {
  const NeonBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: NeonColors.background,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _GridPainter())),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.4),
                  radius: 1.1,
                  colors: [
                    NeonColors.purple.withValues(alpha: 0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(child: SafeArea(child: child)),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  static const _spacing = 36.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = NeonColors.cyan.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += _spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += _spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Panel bergaris neon (gaya yang sama dengan dialog Pause).
class NeonPanel extends StatelessWidget {
  const NeonPanel({
    super.key,
    required this.child,
    this.color = NeonColors.cyan,
    this.width,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
  });

  final Widget child;
  final Color color;
  final double? width;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: NeonColors.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Tombol neon: [filled] = solid, selain itu outlined.
class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = NeonColors.cyan,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    final child = icon == null
        ? text
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Icon(icon, size: 20), const SizedBox(width: 8), text],
          );

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: filled
          ? ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: shape,
              ),
              onPressed: onPressed,
              child: child,
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color, width: 1.5),
                shape: shape,
              ),
              onPressed: onPressed,
              child: child,
            ),
    );
  }
}

/// Logo tumpukan blok neon.
class StackLogo extends StatelessWidget {
  const StackLogo({super.key, this.scale = 1});

  final double scale;

  @override
  Widget build(BuildContext context) {
    const blocks = [
      (width: 56.0, color: NeonColors.red),
      (width: 76.0, color: NeonColors.amber),
      (width: 96.0, color: NeonColors.purple),
      (width: 116.0, color: NeonColors.cyan),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final block in blocks)
          Container(
            width: block.width * scale,
            height: 18 * scale,
            margin: EdgeInsets.only(top: 3 * scale),
            decoration: BoxDecoration(
              color: block.color,
              borderRadius: BorderRadius.circular(3 * scale),
              boxShadow: [
                BoxShadow(
                  color: block.color.withValues(alpha: 0.6),
                  blurRadius: 12 * scale,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Judul game "CYBER STACK / NEON DROP".
class GameTitle extends StatelessWidget {
  const GameTitle({super.key, this.fontSize = 40});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'CYBER STACK',
          textAlign: TextAlign.center,
          style: neonTextStyle(fontSize: fontSize, letterSpacing: 4, glow: 20),
        ),
        const SizedBox(height: 4),
        Text(
          'NEON DROP',
          textAlign: TextAlign.center,
          style: neonTextStyle(
            color: NeonColors.purple,
            fontSize: fontSize * 0.45,
            letterSpacing: 8,
          ),
        ),
      ],
    );
  }
}

/// Header layar dengan tombol kembali dan judul.
class NeonHeader extends StatelessWidget {
  const NeonHeader({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            color: NeonColors.cyan,
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(title, style: neonTextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
  }
}

/// Baris tiga bintang.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 20});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i < stars ? NeonColors.amber : Colors.white24,
          ),
      ],
    );
  }
}

/// Transisi fade untuk perpindahan layar.
Route<T> neonRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
