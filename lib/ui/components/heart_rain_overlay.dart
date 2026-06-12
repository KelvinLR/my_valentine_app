import 'dart:math';
import 'package:flutter/material.dart';

class HeartRainOverlay extends StatefulWidget {
  final VoidCallback onComplete;

  const HeartRainOverlay({super.key, required this.onComplete});

  @override
  State<HeartRainOverlay> createState() => _HeartRainOverlayState();
}

class _HeartRainOverlayState extends State<HeartRainOverlay>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final List<_FallingHeart> _hearts = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _generateHearts();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..addListener(() => setState(() {}))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              widget.onComplete();
            }
          })
          ..forward();
  }

  void _generateHearts() {
    for (int i = 0; i < 30; i++) {
      _hearts.add(
        _FallingHeart(
          x: _random.nextDouble(),
          delay: _random.nextDouble() * 0.5,
          speed: 0.5 + _random.nextDouble() * 0.5,
          size: 18.0 + _random.nextDouble() * 28.0,
          wobble: _random.nextDouble() * 2.0 - 1.0,
          color: [
            const Color(0xFFE91E63),
            const Color(0xFFF44336),
            const Color(0xFFFF5252),
            const Color(0xFFFF80AB),
            const Color(0xFFFF1744),
            const Color(0xFFD50000),
          ][_random.nextInt(6)],
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _HeartRainPainter(
            hearts: _hearts,
            progress: _controller.value,
          ),
        ),
      ),
    );
  }
}

class _FallingHeart {
  final double x;
  final double delay;
  final double speed;
  final double size;
  final double wobble;
  final Color color;

  _FallingHeart({
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.wobble,
    required this.color,
  });
}

class _HeartRainPainter extends CustomPainter {
  final List<_FallingHeart> hearts;
  final double progress;

  _HeartRainPainter({required this.hearts, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final heart in hearts) {
      final adjustedProgress = (progress - heart.delay).clamp(0.0, 1.0);
      if (adjustedProgress <= 0) continue;

      final fallProgress = adjustedProgress * heart.speed;
      if (fallProgress > 1.0) continue;

      final y = -heart.size + fallProgress * (size.height + heart.size * 2);
      final x =
          heart.x * size.width + sin(fallProgress * pi * 3) * 20 * heart.wobble;

      final opacity = (1.0 - fallProgress).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = heart.color.withAlpha((opacity * 255).toInt());

      _drawHeart(canvas, Offset(x, y), heart.size, paint);
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    final w = size;
    final h = size;

    path.moveTo(center.dx, center.dy + h * 0.35);

    path.cubicTo(
      center.dx - w * 0.5,
      center.dy - h * 0.1,
      center.dx - w * 0.5,
      center.dy - h * 0.45,
      center.dx,
      center.dy - h * 0.2,
    );

    path.cubicTo(
      center.dx + w * 0.5,
      center.dy - h * 0.45,
      center.dx + w * 0.5,
      center.dy - h * 0.1,
      center.dx,
      center.dy + h * 0.35,
    );

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HeartRainPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
