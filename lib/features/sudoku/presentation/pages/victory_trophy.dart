import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class VictoryTrophy extends StatefulWidget {
  const VictoryTrophy({super.key});

  @override
  State<VictoryTrophy> createState() => _VictoryTrophyState();
}

class _VictoryTrophyState extends State<VictoryTrophy>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.reset();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // The cup occupies about five sixths of its icon box.
    final size = (MediaQuery.sizeOf(context).width * .30).clamp(96.0, 124.0);
    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        height: size + 72,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const [Color(0xFF07254D), AppColors.primaryDark]
                : const [AppColors.primaryDark, AppColors.primary],
          ),
        ),
        child: CustomPaint(
          painter: _TrophyLight(_turn, size),
          child: Center(
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFB52C),
                  Color(0xFFFFF8E1),
                  Color(0xFFFFD54F),
                  Color(0xFFFFA319),
                  Color(0xFFFFEA8A),
                ],
                stops: [0, .32, .49, .72, 1],
              ).createShader(bounds),
              child: Icon(
                Icons.emoji_events_rounded,
                size: size,
                color: Colors.white,
                shadows: const [
                  Shadow(
                    color: Color(0x883E2400),
                    offset: Offset(0, 3),
                    blurRadius: 5,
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

class _TrophyLight extends CustomPainter {
  _TrophyLight(this.turn, this.cupSize) : super(repaint: turn);

  final Animation<double> turn;
  final double cupSize;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = turn.value * 2 * math.pi;
    final radius = cupSize * .78;
    final halo = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFD54F), Color(0x80FFDC70), Color(0x00FFDC70)],
        stops: [0, .40, 1],
      ).createShader(halo);
    canvas.drawCircle(Offset.zero, radius, paint);

    canvas.save();
    canvas.rotate(angle);
    paint.shader = const RadialGradient(
      colors: [Color(0xAAFFF3B0), Color(0x00FFF3B0)],
      stops: [.28, 1],
    ).createShader(halo);
    for (var i = 0; i < 16; i++) {
      canvas.drawArc(halo, 0, math.pi / 16, true, paint);
      canvas.rotate(math.pi / 8);
    }
    canvas.restore();

    paint
      ..shader = null
      ..color = Colors.white;
    void glint(double x, double y, double phase) {
      final pulse = .6 + .4 * math.cos(3 * angle + phase);
      final r = cupSize * .085 * pulse;
      final star = Path()
        ..moveTo(0, -r)
        ..quadraticBezierTo(0, 0, .72 * r, 0)
        ..quadraticBezierTo(0, 0, 0, r)
        ..quadraticBezierTo(0, 0, -.72 * r, 0)
        ..quadraticBezierTo(0, 0, 0, -r);
      canvas.drawPath(star.shift(Offset(x, y) * cupSize), paint);
    }

    glint(-.51, -.16, 0);
    glint(.43, -.38, 2);
    glint(.49, .22, 4);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrophyLight oldDelegate) =>
      oldDelegate.turn != turn || oldDelegate.cupSize != cupSize;
}
