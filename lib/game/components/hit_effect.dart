import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class SlashArcComponent extends PositionComponent {
  SlashArcComponent({
    required Vector2 position,
    required this.facingRight,
    required this.color,
    required this.radius,
    this.doubleArc = false,
  }) : super(position: position, anchor: Anchor.center);

  final bool facingRight;
  final Color color;
  final double radius;
  final bool doubleArc;
  double _life = 0.22;
  final double _maxLife = 0.22;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / _maxLife).clamp(0.0, 1.0);
    final startAngle = facingRight ? -math.pi * 0.45 : math.pi * 0.55;
    const sweepAngle = math.pi * 0.90;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: alpha * 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14.0 * alpha
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..strokeCap = StrokeCap.round;

    final corePaint = Paint()
      ..color = Colors.white.withValues(alpha: alpha * 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5 * alpha + 1.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius),
      startAngle,
      sweepAngle,
      false,
      glowPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius),
      startAngle,
      sweepAngle,
      false,
      corePaint,
    );

    if (doubleArc) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius * 0.72),
        startAngle + 0.15,
        sweepAngle * 0.8,
        false,
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5 * alpha
          ..strokeCap = StrokeCap.round,
      );
    }
  }
}

class ShockwaveRingComponent extends PositionComponent {
  ShockwaveRingComponent({
    required Vector2 position,
    required this.color,
    this.maxRadius = 90,
  }) : super(position: position, anchor: Anchor.center);

  final Color color;
  final double maxRadius;
  double _life = 0.34;
  final double _maxLife = 0.34;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final progress = 1.0 - (_life / _maxLife).clamp(0.0, 1.0);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    final r = 14.0 + progress * maxRadius;

    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = color.withValues(alpha: alpha * 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5 * alpha + 1.0,
    );
    canvas.drawCircle(
      Offset.zero,
      r * 0.78,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * alpha,
    );
  }
}

class HitSparkComponent extends PositionComponent {
  HitSparkComponent({
    required Vector2 position,
    required this.color,
    this.count = 14,
  }) : super(position: position, anchor: Anchor.center) {
    final rng = math.Random();
    for (int i = 0; i < count; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final speed = 110 + rng.nextDouble() * 230;
      _particles.add(
        _Spark(
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed,
          size: 2.2 + rng.nextDouble() * 3.4,
        ),
      );
    }
  }

  final Color color;
  final int count;
  final List<_Spark> _particles = [];
  double _life = 0.35;
  final double _maxLife = 0.35;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    for (final p in _particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 290 * dt;
    }
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / _maxLife).clamp(0.0, 1.0);
    final paint = Paint()..color = color.withValues(alpha: alpha);
    for (final p in _particles) {
      canvas.drawCircle(Offset(p.x, p.y), p.size * alpha, paint);
    }
  }
}

class _Spark {
  _Spark({required this.vx, required this.vy, required this.size});
  double x = 0;
  double y = 0;
  final double vx;
  double vy;
  final double size;
}

class FloatingCombatText extends PositionComponent {
  FloatingCombatText({
    required Vector2 position,
    required this.text,
    required this.color,
    this.fontSize = 18,
  }) : super(position: position, anchor: Anchor.center);

  final String text;
  final Color color;
  final double fontSize;
  double _life = 0.85;
  final double _maxLife = 0.85;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    position.y -= 44 * dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / _maxLife).clamp(0.0, 1.0);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withValues(alpha: alpha),
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: alpha * 0.85),
              blurRadius: 5,
              offset: const Offset(1, 1),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }
}
