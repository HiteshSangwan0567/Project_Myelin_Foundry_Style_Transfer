import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/life_stage.dart';

/// Renders a stylized 2D silhouette of the protagonist at a given [LifeStage],
/// visually reflecting his aging from a small boy to a bearded old master.
class SilhouettePreview extends StatelessWidget {
  const SilhouettePreview({
    super.key,
    required this.stage,
    required this.auraColor,
    this.size = 120,
  });

  final LifeStage stage;
  final Color auraColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SilhouettePainter(stage: stage, auraColor: auraColor),
      ),
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter({required this.stage, required this.auraColor});

  final LifeStage stage;
  final Color auraColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.48;
    final groundY = h * 0.90;

    final scale = stage.heightScale;
    final bulk = stage.bulkScale;
    final figH = h * 0.72 * scale;

    // Aura halo behind fighter
    canvas.drawCircle(
      Offset(cx, groundY - figH * 0.52),
      figH * 0.48,
      Paint()
        ..color = auraColor.withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    final bodyPaint = Paint()..color = const Color(0xFF0A0A10);
    final outlinePaint = Paint()
      ..color = auraColor.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final limbPaint = Paint()
      ..color = const Color(0xFF0A0A10)
      ..strokeWidth = 8.0 * bulk
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final hunch = stage == LifeStage.oldMaster ? 6.0 : 0.0;
    final hip = Offset(cx, groundY - figH * 0.42);
    final shoulder = Offset(cx + hunch, groundY - figH * 0.76);
    final head = Offset(cx + hunch + 1, groundY - figH * 0.90);

    // Legs
    canvas.drawLine(hip, Offset(cx - 12 * bulk, groundY), limbPaint);
    canvas.drawLine(hip, Offset(cx + 13 * bulk, groundY), limbPaint);

    // Cloak for Adult, Veteran, Old Master
    if (stage == LifeStage.adult ||
        stage == LifeStage.veteran ||
        stage == LifeStage.oldMaster) {
      final cloak = Path()
        ..moveTo(shoulder.dx - 3, shoulder.dy)
        ..lineTo(shoulder.dx - 22 * bulk, groundY - figH * 0.22)
        ..lineTo(shoulder.dx - 4, groundY - figH * 0.28)
        ..close();
      canvas.drawPath(cloak, bodyPaint);
      canvas.drawPath(cloak, outlinePaint);
    }

    // Torso
    final torso = Path()
      ..moveTo(shoulder.dx - 9 * bulk, shoulder.dy)
      ..lineTo(shoulder.dx + 10 * bulk, shoulder.dy)
      ..lineTo(hip.dx + 7 * bulk, hip.dy)
      ..lineTo(hip.dx - 7 * bulk, hip.dy)
      ..close();
    canvas.drawPath(torso, bodyPaint);
    canvas.drawPath(torso, outlinePaint);

    // Head
    final headR = 9.5 * bulk.clamp(0.85, 1.12);
    canvas.drawCircle(head, headR, bodyPaint);
    canvas.drawCircle(head, headR, outlinePaint);

    // Eye
    canvas.drawCircle(
      Offset(head.dx + headR * 0.45, head.dy - 1),
      2.0,
      Paint()..color = auraColor,
    );

    // Youth headband
    if (stage == LifeStage.youth) {
      canvas.drawLine(
        Offset(head.dx - headR, head.dy - 2),
        Offset(head.dx - headR - 14, head.dy + 4),
        Paint()
          ..color = auraColor
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Veteran & Old Master beard
    if (stage == LifeStage.veteran) {
      final beard = Path()
        ..moveTo(head.dx + 2, head.dy + headR * 0.4)
        ..lineTo(head.dx + headR * 0.85, head.dy + headR * 1.1)
        ..lineTo(head.dx - 2, head.dy + headR)
        ..close();
      canvas.drawPath(beard, Paint()..color = const Color(0xFFCFD8DC));
    } else if (stage == LifeStage.oldMaster) {
      final beard = Path()
        ..moveTo(head.dx + 2, head.dy + headR * 0.4)
        ..lineTo(head.dx + 10, head.dy + 22)
        ..lineTo(head.dx - 2, head.dy + 19)
        ..close();
      canvas.drawPath(beard, Paint()..color = const Color(0xFFECEFF1));
    }

    // Weapon arm
    final hand = Offset(shoulder.dx + 20 * bulk, shoulder.dy + 6);
    canvas.drawLine(shoulder, hand, limbPaint..strokeWidth = 6.5 * bulk);

    final weaponPaint = Paint()
      ..color = stage == LifeStage.boy ? const Color(0xFFBCAAA4) : auraColor
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    final weaponLen = stage == LifeStage.veteran ? 38.0 : 30.0;
    canvas.drawLine(
      hand,
      Offset(
        hand.dx + math.cos(-0.6) * weaponLen,
        hand.dy + math.sin(-0.6) * weaponLen,
      ),
      weaponPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SilhouettePainter oldDelegate) =>
      oldDelegate.stage != stage || oldDelegate.auraColor != auraColor;
}
