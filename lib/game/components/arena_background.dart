import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../models/combat_stance.dart';
import '../../models/life_stage.dart';

class ArenaBackground extends PositionComponent {
  ArenaBackground({
    required this.stage,
    required this.groundY,
  });

  final LifeStage stage;
  final double groundY;
  double _time = 0;

  CombatStance activeElement = CombatStance.wind;
  double powerFactor = 0.2; // 0.2 .. 1.0 scaled by Weapon Mastery + Chi

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  List<Color> _blendedSky() {
    final base = stage.skyGradient;
    final elemColors = switch (activeElement) {
      CombatStance.wind => const [
          Color(0xFF0E2A33),
          Color(0xFF1F5A66),
          Color(0xFF7FD1AE),
        ],
      CombatStance.air => const [
          Color(0xFF16243B),
          Color(0xFF456990),
          Color(0xFFE0F7FA),
        ],
      CombatStance.fire => const [
          Color(0xFF230707),
          Color(0xFF7F1D1D),
          Color(0xFFFF7043),
        ],
      CombatStance.water => const [
          Color(0xFF061626),
          Color(0xFF0D3B66),
          Color(0xFF29B6F6),
        ],
    };

    final t = (0.28 + powerFactor * 0.58).clamp(0.0, 0.88);
    return [
      Color.lerp(base[0], elemColors[0], t)!,
      Color.lerp(base[1], elemColors[1], t)!,
      Color.lerp(base[2], elemColors[2], t)!,
    ];
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    if (w <= 0 || h <= 0) return;

    final elemColor = activeElement.color;
    final intensity = (0.35 + powerFactor * 0.65).clamp(0.35, 1.0);

    // 1. Reactive elemental sky gradient
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _blendedSky(),
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // 2. Celestial body (Sun / Moon) pulsing with Power Factor
    final sunCenter = Offset(w * 0.5, groundY * 0.38);
    final sunRadius = math.min(w, h) * (0.15 + powerFactor * 0.03);
    canvas.drawCircle(
      sunCenter,
      sunRadius * (1.7 + powerFactor * 0.6),
      Paint()
        ..color = elemColor.withValues(alpha: 0.22 * intensity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 42),
    );
    canvas.drawCircle(
      sunCenter,
      sunRadius,
      Paint()
        ..color = activeElement == CombatStance.fire
            ? const Color(0xFFFF7043).withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.75),
    );

    // 3. Far & Mid Parallax Mountains
    _drawMountainLayer(
      canvas,
      w,
      h,
      peaks: [0.12, 0.32, 0.54, 0.76, 0.94],
      heights: [0.30, 0.19, 0.36, 0.22, 0.28],
      color: const Color(0xFF0E1118).withValues(alpha: 0.38),
    );
    _drawMountainLayer(
      canvas,
      w,
      h,
      peaks: [0.06, 0.26, 0.48, 0.68, 0.88],
      heights: [0.18, 0.24, 0.15, 0.26, 0.19],
      color: const Color(0xFF0A0C12).withValues(alpha: 0.55),
    );

    // 4. Midground stage-specific silhouettes
    _drawStageScenery(canvas, w, h);

    // 5. Rolling elemental mist band along the horizon
    canvas.drawRect(
      Rect.fromLTWH(0, groundY - 42, w, 44),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            elemColor.withValues(alpha: 0.24 * intensity),
          ],
        ).createShader(Rect.fromLTWH(0, groundY - 42, w, 44)),
    );

    // 6. Elemental Weather & Power Factor Particles
    _drawElementalWeather(canvas, w, h, elemColor, intensity);

    // 7. Ground plane with elemental sheen
    final groundRect = Rect.fromLTWH(0, groundY, w, h - groundY);
    canvas.drawRect(
      groundRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(const Color(0xFF10131C), elemColor, 0.12 * intensity)!,
            const Color(0xFF050609),
          ],
        ).createShader(groundRect),
    );

    // Water ripples on ground when Water element is active
    if (activeElement == CombatStance.water) {
      final ripplePaint = Paint()
        ..color = elemColor.withValues(alpha: 0.35 * intensity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      for (int i = 0; i < 4; i++) {
        final rx = w * (0.18 + i * 0.22);
        final phase = (_time * 1.1 + i * 0.25) % 1.0;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(rx, groundY + 14),
            width: 24 + phase * 65,
            height: 5 + phase * 10,
          ),
          ripplePaint..color = elemColor.withValues(alpha: (1 - phase) * 0.45),
        );
      }
    }

    // Horizon glow line
    canvas.drawLine(
      Offset(0, groundY),
      Offset(w, groundY),
      Paint()
        ..color = elemColor.withValues(alpha: 0.85 * intensity)
        ..strokeWidth = 2.4 + powerFactor * 1.8,
    );
  }

  void _drawElementalWeather(
    Canvas canvas,
    double w,
    double h,
    Color elemColor,
    double intensity,
  ) {
    final count = (16 + powerFactor * 18).round();

    switch (activeElement) {
      case CombatStance.wind:
        // Swirling horizontal gale streaks & leaves
        final streakPaint = Paint()
          ..color = elemColor.withValues(alpha: 0.34 * intensity)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        for (int i = 0; i < count; i++) {
          final px = ((i * 79.0 + _time * (180 + (i % 4) * 55)) % (w + 120)) - 60;
          final py = (groundY * 0.14) +
              ((i * 41.0 + math.sin(_time * 2.5 + i) * 16) % (groundY * 0.8));
          final len = 24.0 + (i % 4) * 14.0;
          canvas.drawLine(Offset(px, py), Offset(px + len, py - 4), streakPaint);
        }
        break;

      case CombatStance.air:
        // Rising luminous air motes & floating cloud wisps
        final motePaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.40 * intensity);
        for (int i = 0; i < count; i++) {
          final px = (w * ((i * 0.137) % 1.0)) + math.sin(_time * 1.6 + i) * 20;
          final py = groundY - ((_time * (28 + (i % 4) * 12) + i * 37) % groundY);
          canvas.drawCircle(Offset(px, py), 2.0 + (i % 3) * 1.1, motePaint);
        }
        break;

      case CombatStance.fire:
        // Rising glowing embers
        for (int i = 0; i < count; i++) {
          final px = (w * ((i * 0.173) % 1.0)) + math.sin(_time * 3.2 + i) * 14;
          final py = groundY - ((_time * (65 + (i % 5) * 18) + i * 29) % groundY);
          final emberColor = i.isEven
              ? const Color(0xFFFF7043)
              : const Color(0xFFFFD54F);
          canvas.drawCircle(
            Offset(px, py),
            2.0 + (i % 3) * 0.9,
            Paint()..color = emberColor.withValues(alpha: 0.65 * intensity),
          );
        }
        break;

      case CombatStance.water:
        // Diagonal falling rain streaks
        final rainPaint = Paint()
          ..color = elemColor.withValues(alpha: 0.42 * intensity)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        for (int i = 0; i < count + 8; i++) {
          final px = ((i * 61.0 - _time * 90) % (w + 60) + w + 60) % (w + 60) - 30;
          final py = ((_time * (290 + (i % 4) * 45) + i * 47) % groundY);
          canvas.drawLine(Offset(px, py), Offset(px - 8, py + 18), rainPaint);
        }
        break;
    }
  }

  void _drawMountainLayer(
    Canvas canvas,
    double w,
    double h, {
    required List<double> peaks,
    required List<double> heights,
    required Color color,
  }) {
    final path = Path()..moveTo(0, groundY);
    for (int i = 0; i < peaks.length; i++) {
      path.lineTo(w * peaks[i], groundY - h * heights[i]);
    }
    path.lineTo(w, groundY - h * 0.12);
    path.lineTo(w, groundY);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawStageScenery(Canvas canvas, double w, double h) {
    final silPaint = Paint()
      ..color = const Color(0xFF0A0C12).withValues(alpha: 0.78);

    switch (stage) {
      case LifeStage.boy:
        for (int i = 0; i < 8; i++) {
          final bx = w * (0.06 + i * 0.13);
          final windBend = activeElement == CombatStance.wind ? 14.0 : 7.0;
          final sway = math.sin(_time * 1.8 + i) * windBend;
          canvas.drawLine(
            Offset(bx, groundY),
            Offset(bx + sway, groundY - h * 0.58),
            Paint()
              ..color = const Color(0xFF0A0C12).withValues(alpha: 0.7)
              ..strokeWidth = 6.5,
          );
        }
        break;
      case LifeStage.youth:
        for (int i = 0; i < 6; i++) {
          final tx = w * (0.08 + i * 0.17);
          final tree = Path()
            ..moveTo(tx, groundY - h * 0.38)
            ..lineTo(tx - 26, groundY)
            ..lineTo(tx + 26, groundY)
            ..close();
          canvas.drawPath(tree, silPaint);
        }
        break;
      case LifeStage.adult:
      case LifeStage.veteran:
        final px = w * 0.82;
        for (int tier = 0; tier < 3; tier++) {
          final ty = groundY - 46 - (tier * 38);
          final tw = 74.0 - (tier * 14);
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(px, ty + 14),
              width: tw * 0.65,
              height: 28,
            ),
            silPaint,
          );
          final roof = Path()
            ..moveTo(px - tw * 0.65, ty + 4)
            ..lineTo(px + tw * 0.65, ty + 4)
            ..lineTo(px + tw * 0.4, ty - 10)
            ..lineTo(px - tw * 0.4, ty - 10)
            ..close();
          canvas.drawPath(roof, silPaint);
        }
        break;
      case LifeStage.oldMaster:
        final gx = w * 0.5;
        canvas.drawRect(Rect.fromLTWH(gx - 44, groundY - 98, 10, 98), silPaint);
        canvas.drawRect(Rect.fromLTWH(gx + 34, groundY - 98, 10, 98), silPaint);
        canvas.drawRect(Rect.fromLTWH(gx - 60, groundY - 105, 120, 10), silPaint);
        canvas.drawRect(Rect.fromLTWH(gx - 50, groundY - 84, 100, 7), silPaint);
        break;
    }
  }
}
