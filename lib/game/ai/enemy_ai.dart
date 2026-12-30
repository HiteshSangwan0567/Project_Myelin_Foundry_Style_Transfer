import 'dart:math' as math;
import '../components/fighter_component.dart';

class EnemyAI {
  EnemyAI({required this.aggression});

  final double aggression; // 0.25 .. 0.78
  final math.Random _rng = math.Random();
  double _decisionCooldown = 0.45;
  bool _wantsBlock = false;

  void update(double dt, FighterComponent enemy, FighterComponent player) {
    if (enemy.isDead || player.isDead) {
      enemy.setMoveInput(0);
      enemy.setBlocking(false);
      return;
    }

    final dx = player.position.x - enemy.position.x;
    final distance = dx.abs();
    enemy.facingRight = dx >= 0;

    _decisionCooldown -= dt;
    if (_decisionCooldown > 0) {
      enemy.setBlocking(_wantsBlock);
      if (!_wantsBlock && distance > 86) {
        enemy.setMoveInput(dx >= 0 ? 1.0 : -1.0);
      } else {
        enemy.setMoveInput(0);
      }
      return;
    }

    // Milder, fair tactical decision cadence
    _decisionCooldown = 0.50 + (1.0 - aggression) * 0.55;
    _wantsBlock = false;

    // Occasionally use Shadow Surge when charged
    if (enemy.chi >= 100 &&
        enemy.shadowSurgeCooldown <= 0 &&
        distance <= 145 &&
        _rng.nextDouble() < aggression * 0.65) {
      enemy.setBlocking(false);
      enemy.startShadowSurge();
      return;
    }

    // Moderate defensive reaction
    final playerAttacking = player.state == FighterState.lightAttack ||
        player.state == FighterState.heavyAttack ||
        player.state == FighterState.kick ||
        player.state == FighterState.shadowSurge;

    if (playerAttacking && distance < 120) {
      final roll = _rng.nextDouble();
      if (roll < aggression * 0.42) {
        _wantsBlock = true;
        enemy.setBlocking(true);
        enemy.setMoveInput(0);
        return;
      } else if (roll < aggression * 0.58) {
        enemy.dash(dx >= 0 ? -1.0 : 1.0);
        return;
      }
    }

    enemy.setBlocking(false);

    if (distance > 96) {
      if (_rng.nextDouble() < aggression * 0.20) {
        enemy.dash(dx >= 0 ? 1.0 : -1.0);
      } else {
        enemy.setMoveInput(dx >= 0 ? 1.0 : -1.0);
      }
      return;
    }

    // Within melee range — balanced strike rotation respecting 2s cooldowns
    enemy.setMoveInput(0);
    final attackRoll = _rng.nextDouble();
    if (attackRoll < aggression * 0.45 && enemy.lightAttackCooldown <= 0) {
      enemy.startLightAttack();
    } else if (attackRoll < aggression * 0.72 && enemy.kickCooldown <= 0) {
      enemy.startKick();
    } else if (attackRoll < aggression * 0.90 &&
        enemy.heavyAttackCooldown <= 0) {
      enemy.startHeavyAttack();
    } else if (_rng.nextDouble() < 0.25) {
      enemy.jump();
    }
  }
}
