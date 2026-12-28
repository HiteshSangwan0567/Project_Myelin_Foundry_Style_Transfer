import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class ShurikenProjectile extends PositionComponent {
  ShurikenProjectile({
    required Vector2 position,
    required this.vx,
    required this.vy,
    required this.damage,
    required this.isFromPlayer,
    required this.color,
    required this.arenaWidth,
  }) : super(position: position, anchor: Anchor.center);

  final double vx;
  final double vy;
  final int damage;
  final bool isFromPlayer;
  final Color color;
  final double arenaWidth;

  double _rotation = 0;
  bool consumed = false;
  final List<Offset> _trail = [];

  @override
  void update(double dt) {
    super.update(dt);
    if (consumed) return;

    _trail.add(Offset(position.x, position.y));
    if (_trail.length > 6) {
      _trail.removeAt(0);
    }

    position.x += vx * dt;
    position.y += vy * dt;
    _rotation += dt * 26.0 * (vx >= 0 ? 1 : -1);

    if (position.x < -30 || position.x > arenaWidth + 30 || position.y > 600) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    // Motion trail
    for (int i = 0; i < _trail.length; i++) {
      final t = _trail[i];
      final alpha = (i + 1) / _trail.length * 0.45;
      canvas.drawCircle(
        Offset(t.dx - position.x, t.dy - position.y),
        2.5,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }

    canvas.save();
    canvas.rotate(_rotation);

    // Glow
    canvas.drawCircle(
      Offset.zero,
      11,
      Paint()
        ..color = color.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // 4-point ninja shuriken star
    final star = Path();
    const outer = 11.5;
    const inner = 3.2;
    for (int i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final aNext = a + math.pi / 4;
      if (i == 0) {
        star.moveTo(math.cos(a) * outer, math.sin(a) * outer);
      } else {
        star.lineTo(math.cos(a) * outer, math.sin(a) * outer);
      }
      star.lineTo(math.cos(aNext) * inner, math.sin(aNext) * inner);
    }
    star.close();

    canvas.drawPath(star, Paint()..color = Colors.white);
    canvas.drawPath(
      star,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(Offset.zero, 2.2, Paint()..color = const Color(0xFF0A0A10));

    canvas.restore();
  }
}
