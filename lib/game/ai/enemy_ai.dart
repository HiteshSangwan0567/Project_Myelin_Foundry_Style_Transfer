import 'dart:math' as math;
import '../components/fighter_component.dart';

class EnemyAI {
  EnemyAI({required this.aggression});

  final double aggression; // 0.45 .. 0.96
  final math.Random _rng = math.Random();
  double _decisionCooldown = 0.25;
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
      if (!_wantsBlock && distance > 82) {
        enemy.setMoveInput(dx >= 0 ? 1.0 : -1.0);
      } else {
        enemy.setMoveInput(0);
      }
      return;
    }

    // Stronger, sharper tactical decision cadence
    _decisionCooldown = 0.30 + (1.0 - aggression) * 0.35;
    _wantsBlock = false;

    // Unleash Shadow Surge immediately when charged and in range
    if (enemy.chi >= 100 &&
        enemy.shadowSurgeCooldown <= 0 &&
        distance <= 155) {
      enemy.setBlocking(false);
      enemy.startShadowSurge();
      return;
    }

    // React defensively if player is mid-attack nearby
    final playerAttacking = player.state == FighterState.lightAttack ||
        player.state == FighterState.heavyAttack ||
        player.state == FighterState.kick ||
        player.state == FighterState.shadowSurge;

    if (playerAttacking && distance < 130) {
      final roll = _rng.nextDouble();
      if (roll < aggression * 0.68) {
        _wantsBlock = true;
        enemy.setBlocking(true);
        enemy.setMoveInput(0);
        return;
      } else if (roll < aggression * 0.88) {
        enemy.dash(dx >= 0 ? -1.0 : 1.0);
        return;
      }
    }

    enemy.setBlocking(false);

    if (distance > 96) {
      // Aggressive gap-closing with dashes
      if (_rng.nextDouble() < aggression * 0.42) {
        enemy.dash(dx >= 0 ? 1.0 : -1.0);
      } else {
        enemy.setMoveInput(dx >= 0 ? 1.0 : -1.0);
      }
      return;
    }

    // Within melee range — rotate through all available moves respecting 5s cooldowns
    enemy.setMoveInput(0);
    final attackRoll = _rng.nextDouble();
    if (attackRoll < aggression * 0.48 && enemy.heavyAttackCooldown <= 0) {
      enemy.startHeavyAttack();
    } else if (attackRoll < aggression * 0.78 &&
        enemy.lightAttackCooldown <= 0) {
      enemy.startLightAttack();
    } else if (enemy.kickCooldown <= 0) {
      enemy.startKick();
    } else if (enemy.lightAttackCooldown <= 0) {
      enemy.startLightAttack();
    } else if (enemy.heavyAttackCooldown <= 0) {
      enemy.startHeavyAttack();
    } else if (_rng.nextDouble() < 0.30) {
      enemy.jump();
    }
  }
}
