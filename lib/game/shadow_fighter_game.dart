import 'dart:math' as math;
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/combat_stance.dart';
import '../../models/level_data.dart';
import '../../models/life_stage.dart';
import '../../models/player_tier.dart';
import 'ai/enemy_ai.dart';
import 'components/arena_background.dart';
import 'components/fighter_component.dart';
import 'components/hit_effect.dart';
import 'components/shuriken_projectile.dart';

class BattleResult {
  const BattleResult({
    required this.victory,
    required this.remainingHpRatio,
    required this.elapsedSeconds,
    required this.maxCombo,
    required this.damageDealt,
  });

  final bool victory;
  final double remainingHpRatio;
  final double elapsedSeconds;
  final int maxCombo;
  final int damageDealt;
}

class ShadowFighterGame extends FlameGame with KeyboardEvents {
  ShadowFighterGame({
    required this.levelData,
    required this.playerTier,
    required this.auraColor,
    required this.onBattleFinished,
    this.selectedPower = CombatStance.wind,
  });

  final LevelData levelData;
  final PlayerTier playerTier;
  final Color auraColor;
  final void Function(BattleResult result) onBattleFinished;
  final CombatStance selectedPower;

  late FighterComponent player;
  late FighterComponent enemy;
  late ArenaBackground _background;
  late EnemyAI _enemyAi;

  final ValueNotifier<int> playerHpNotifier = ValueNotifier(100);
  final ValueNotifier<int> enemyHpNotifier = ValueNotifier(100);
  final ValueNotifier<double> playerChiNotifier = ValueNotifier(0);
  final ValueNotifier<double> enemyChiNotifier = ValueNotifier(0);
  final ValueNotifier<int> playerStrengthNotifier = ValueNotifier(14);
  final ValueNotifier<int> enemyStrengthNotifier = ValueNotifier(28);
  final ValueNotifier<int> comboNotifier = ValueNotifier(0);
  final ValueNotifier<int> timeRemainingNotifier = ValueNotifier(180);
  late final ValueNotifier<CombatStance> stanceNotifier =
      ValueNotifier(selectedPower);
  final ValueNotifier<WeaponUpgradeTier> weaponTierNotifier =
      ValueNotifier(WeaponUpgradeTier.base);
  final ValueNotifier<double> weaponMasteryNotifier = ValueNotifier(0);
  final ValueNotifier<({double active, double recharge})> powerStatusNotifier =
      ValueNotifier((active: 0.0, recharge: 0.0));
  final ValueNotifier<({
    double light,
    double heavy,
    double kick,
    double shuriken,
    double surge,
  })> cooldownsNotifier = ValueNotifier((
    light: 0.0,
    heavy: 0.0,
    kick: 0.0,
    shuriken: 0.0,
    surge: 0.0,
  ));

  double _groundY = 300;
  double _elapsedSeconds = 0;
  double _comboResetTimer = 0;
  int _maxCombo = 0;
  int _damageDealt = 0;
  double _hitStopTimer = 0;
  double _shakeTimer = 0;
  double _koSlowMoTimer = 0;
  bool _battleEnded = false;
  final math.Random _rng = math.Random();

  static const double _roundDuration = 180.0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final w = size.x > 0 ? size.x : 800.0;
    final h = size.y > 0 ? size.y : 420.0;
    _groundY = h * 0.82;

    _background = ArenaBackground(
      stage: levelData.stage,
      groundY: _groundY,
    )..size = Vector2(w, h);
    add(_background);

    final playerMaxHp =
        320 + playerTier.bonusHp + (levelData.levelNumber * 12);
    final playerBaseDmg =
        ((14 + levelData.levelNumber * 0.5) *
                levelData.stage.powerMultiplier *
                (1.0 + playerTier.bonusDamagePct))
            .round();

    player = FighterComponent(
      isPlayer: true,
      lifeStage: levelData.stage,
      maxHp: playerMaxHp,
      baseDamage: playerBaseDmg,
      groundY: _groundY,
      arenaWidth: w,
      auraColor: auraColor,
    )
      ..stance = selectedPower
      ..position = Vector2(w * 0.24, _groundY);

    final enemyBaseDmg =
        math.max((playerBaseDmg * 1.5).round(), (levelData.enemyDamage * 1.5).round());

    enemy = FighterComponent(
      isPlayer: false,
      lifeStage: levelData.stage,
      enemyArchetype: levelData.archetype,
      maxHp: levelData.enemyMaxHp,
      baseDamage: enemyBaseDmg,
      groundY: _groundY,
      arenaWidth: w,
      auraColor: levelData.enemyColor == const Color(0xFFB71C1C)
          ? const Color(0xFFFF5252)
          : const Color(0xFF90CAF9),
      scaleMultiplier: levelData.enemyScale,
      moveSpeed: 175.0 + levelData.levelNumber * 1.2,
    )
      ..facingRight = false
      ..position = Vector2(w * 0.76, _groundY);

    add(player);
    add(enemy);

    _enemyAi = EnemyAI(aggression: levelData.aiAggression);

    playerHpNotifier.value = player.hp;
    enemyHpNotifier.value = enemy.hp;
    playerStrengthNotifier.value = player.effectiveStrength;
    enemyStrengthNotifier.value = enemy.effectiveStrength;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (!isLoaded) return;
    _groundY = size.y * 0.82;
    _background.size = size;
  }

  // Touch control hooks
  void setPlayerMove(double dir) => player.setMoveInput(dir);
  void setPlayerBlock(bool blocking) => player.setBlocking(blocking);
  void playerJump() => player.jump();
  void playerDash() => player.dash(player.facingRight ? 1.0 : -1.0);
  void playerLightAttack() => player.startLightAttack();
  void playerHeavyAttack() => player.startHeavyAttack();
  void playerKick() => player.startKick();
  void playerShadowSurge() => player.startShadowSurge();

  void playerThrowShuriken() {
    if (!player.startShurikenThrow()) return;
    final dir = player.facingRight ? 1.0 : -1.0;
    final origin = Vector2(
      player.position.x + dir * 24,
      player.position.y - player.effectiveHeight * 0.62,
    );
    final dmg = (player.baseDamage *
            0.72 *
            player.weaponTier.damageMultiplier *
            player.stance.damageMultiplier)
        .round();

    final fanCount =
        (player.weaponTier.index >= 2 || player.stance == CombatStance.fire)
            ? 3
            : 1;

    for (int i = 0; i < fanCount; i++) {
      final spreadVy = fanCount == 1 ? 0.0 : (i - 1) * 70.0;
      add(
        ShurikenProjectile(
          position: origin.clone(),
          vx: dir * 430.0,
          vy: spreadVy,
          damage: dmg,
          isFromPlayer: true,
          color: player.activeAuraColor,
          arenaWidth: size.x > 0 ? size.x : 800.0,
        ),
      );
    }
  }

  void activateSelectedPower() {
    if (!player.activateElementalPower()) return;

    final pPos = player.position + Vector2(0, -player.effectiveHeight * 0.5);
    add(
      ShockwaveRingComponent(
        position: pPos,
        color: selectedPower.color,
        maxRadius: 115,
      ),
    );

    switch (selectedPower) {
      case CombatStance.air:
        add(
          FloatingCombatText(
            position: pPos + Vector2(0, -32),
            text: 'AIR FLOAT! (10s)',
            color: selectedPower.color,
            fontSize: 18,
          ),
        );
        break;
      case CombatStance.wind:
        add(
          FloatingCombatText(
            position: pPos + Vector2(0, -32),
            text: 'WIND +50% SPEED! (10s)',
            color: selectedPower.color,
            fontSize: 18,
          ),
        );
        break;
      case CombatStance.fire:
        add(
          FloatingCombatText(
            position: pPos + Vector2(0, -32),
            text: 'RED BLADE! +45% DMG (10s)',
            color: const Color(0xFFFF1744),
            fontSize: 18,
          ),
        );
        break;
      case CombatStance.water:
        final dist = (enemy.position.x - player.position.x).abs();
        if (dist <= 240) {
          enemy.slipAndFall(duration: 1.5);
          final ePos =
              enemy.position + Vector2(0, -enemy.effectiveHeight * 0.45);
          add(
            ShockwaveRingComponent(
              position: ePos,
              color: selectedPower.color,
              maxRadius: 95,
            ),
          );
          add(
            FloatingCombatText(
              position: ePos + Vector2(0, -24),
              text: 'SLIPPED & FELL!',
              color: selectedPower.color,
              fontSize: 19,
            ),
          );
        } else {
          add(
            FloatingCombatText(
              position: pPos + Vector2(0, -32),
              text: 'WATER SPLASH (TOO FAR)',
              color: selectedPower.color,
              fontSize: 15,
            ),
          );
        }
        break;
    }
    _shakeTimer = 0.14;
  }

  void switchStance() => activateSelectedPower();

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    if (_battleEnded) return KeyEventResult.ignored;

    double move = 0;
    if (keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA)) {
      move -= 1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD)) {
      move += 1;
    }
    player.setMoveInput(move);
    player.setBlocking(keysPressed.contains(LogicalKeyboardKey.keyS) ||
        keysPressed.contains(LogicalKeyboardKey.arrowDown));

    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.arrowUp ||
          event.logicalKey == LogicalKeyboardKey.keyW) {
        player.jump();
      } else if (event.logicalKey == LogicalKeyboardKey.keyJ) {
        player.startLightAttack();
      } else if (event.logicalKey == LogicalKeyboardKey.keyK) {
        player.startHeavyAttack();
      } else if (event.logicalKey == LogicalKeyboardKey.keyU) {
        player.startKick();
      } else if (event.logicalKey == LogicalKeyboardKey.keyI ||
          event.logicalKey == LogicalKeyboardKey.keyF) {
        playerThrowShuriken();
      } else if (event.logicalKey == LogicalKeyboardKey.keyL) {
        player.startShadowSurge();
      } else if (event.logicalKey == LogicalKeyboardKey.keyQ ||
          event.logicalKey == LogicalKeyboardKey.keyE) {
        switchStance();
      } else if (event.logicalKey == LogicalKeyboardKey.shiftLeft) {
        playerDash();
      }
    }
    return KeyEventResult.handled;
  }

  @override
  void update(double dt) {
    if (_battleEnded) return;

    if (_koSlowMoTimer > 0) {
      _koSlowMoTimer -= dt;
      super.update(dt * 0.25);
      if (_koSlowMoTimer <= 0) {
        _battleEnded = true;
        final victory = enemy.isDead ||
            (!player.isDead &&
                (player.hp / player.maxHp) >= (enemy.hp / enemy.maxHp));
        onBattleFinished(
          BattleResult(
            victory: victory,
            remainingHpRatio: (player.hp / player.maxHp).clamp(0.0, 1.0),
            elapsedSeconds: _elapsedSeconds,
            maxCombo: _maxCombo,
            damageDealt: _damageDealt,
          ),
        );
      }
      return;
    }

    if (_hitStopTimer > 0) {
      _hitStopTimer -= dt;
      return;
    }

    if (_shakeTimer > 0) {
      _shakeTimer -= dt;
    }

    super.update(dt);

    _elapsedSeconds += dt;
    timeRemainingNotifier.value =
        math.max(0, (_roundDuration - _elapsedSeconds).ceil());

    if (_comboResetTimer > 0) {
      _comboResetTimer -= dt;
      if (_comboResetTimer <= 0) {
        comboNotifier.value = 0;
      }
    }

    if (!player.isBusy) {
      player.facingRight = enemy.position.x >= player.position.x;
    }

    _enemyAi.update(dt, enemy, player);

    _resolveAttack(attacker: player, defender: enemy, isPlayerAttack: true);
    _resolveAttack(attacker: enemy, defender: player, isPlayerAttack: false);
    _resolveShurikens();

    _background.activeElement = player.stance;
    _background.powerFactor = player.powerFactor;

    playerHpNotifier.value = player.hp;
    enemyHpNotifier.value = enemy.hp;
    playerChiNotifier.value = player.chi;
    enemyChiNotifier.value = enemy.chi;
    playerStrengthNotifier.value = player.effectiveStrength;
    enemyStrengthNotifier.value = enemy.effectiveStrength;
    weaponMasteryNotifier.value = player.weaponMastery;
    powerStatusNotifier.value = (
      active: player.powerActiveTimer,
      recharge: player.powerRechargeTimer,
    );
    cooldownsNotifier.value = (
      light: player.lightAttackCooldown,
      heavy: player.heavyAttackCooldown,
      kick: player.kickCooldown,
      shuriken: player.shurikenCooldown,
      surge: player.shadowSurgeCooldown,
    );

    if (enemy.isDead || player.isDead || _elapsedSeconds >= _roundDuration) {
      _koSlowMoTimer = 0.65;
      add(
        FloatingCombatText(
          position: Vector2(
            (player.position.x + enemy.position.x) / 2,
            _groundY - 120,
          ),
          text: enemy.isDead ? 'K.O.!' : 'DEFEATED',
          color: const Color(0xFFFFD54F),
          fontSize: 32,
        ),
      );
    }
  }

  void _resolveAttack({
    required FighterComponent attacker,
    required FighterComponent defender,
    required bool isPlayerAttack,
  }) {
    if (!attacker.isAttackActive) return;

    final dx = defender.position.x - attacker.position.x;
    final inFront = attacker.facingRight ? dx >= -18 : dx <= 18;
    final dy = (defender.position.y - attacker.position.y).abs();

    if (inFront && dx.abs() <= attacker.attackReach && dy < 82) {
      attacker.markAttackLanded();
      final isSurge = attacker.state == FighterState.shadowSurge;
      final outcome = defender.takeDamage(
        attacker.currentAttackDamage,
        fromRight: attacker.position.x > defender.position.x,
        unblockable: isSurge,
      );

      final hitPos = Vector2(
        defender.position.x,
        defender.position.y - defender.effectiveHeight * 0.6,
      );

      if (outcome.perfectParry) {
        attacker.stagger(duration: 0.70);
        add(
          ShockwaveRingComponent(
            position: hitPos,
            color: const Color(0xFFFFD54F),
            maxRadius: 95,
          ),
        );
        add(HitSparkComponent(position: hitPos, color: const Color(0xFFFFD54F)));
        add(
          FloatingCombatText(
            position: hitPos + Vector2(0, -24),
            text: 'PERFECT PARRY!',
            color: const Color(0xFFFFD54F),
            fontSize: 20,
          ),
        );
        if (!isPlayerAttack) {
          _grantWeaponMastery(18);
        }
        _hitStopTimer = 0.08;
        _shakeTimer = 0.14;
        return;
      }

      add(
        SlashArcComponent(
          position: hitPos,
          facingRight: attacker.facingRight,
          color: attacker.activeAuraColor,
          radius: isSurge ? 58 : 38,
          doubleArc: isSurge ||
              (isPlayerAttack && attacker.weaponTier.index >= 2),
        ),
      );
      add(
        HitSparkComponent(
          position: hitPos,
          color: outcome.blocked
              ? Colors.lightBlueAccent
              : attacker.activeAuraColor,
        ),
      );

      add(
        FloatingCombatText(
          position: hitPos + Vector2(0, -18),
          text: outcome.blocked
              ? 'BLOCK -${outcome.damage}'
              : (isSurge ? 'SURGE -${outcome.damage}!' : '-${outcome.damage}'),
          color: outcome.blocked
              ? Colors.lightBlueAccent
              : (isSurge ? const Color(0xFFFFD54F) : Colors.white),
          fontSize: isSurge ? 22 : 17,
        ),
      );

      if (isPlayerAttack) {
        _damageDealt += outcome.damage;
        attacker.gainChi(isSurge ? 0 : 18);
        comboNotifier.value += 1;
        _maxCombo = math.max(_maxCombo, comboNotifier.value);
        _comboResetTimer = 2.4;
        _grantWeaponMastery(outcome.blocked ? 6 : 14);
      } else {
        attacker.gainChi(14);
      }

      _hitStopTimer = isSurge ? 0.075 : 0.035;
      _shakeTimer = isSurge ? 0.20 : 0.085;
    }
  }

  void _resolveShurikens() {
    for (final s in children.whereType<ShurikenProjectile>().toList()) {
      if (s.consumed || !s.isFromPlayer) continue;
      final dx = (s.position.x - enemy.position.x).abs();
      final dy = (s.position.y - (enemy.position.y - enemy.effectiveHeight * 0.55)).abs();
      if (dx < 32 && dy < enemy.effectiveHeight * 0.52) {
        s.consumed = true;
        s.removeFromParent();
        final outcome = enemy.takeDamage(
          s.damage,
          fromRight: s.vx < 0,
        );
        add(HitSparkComponent(position: s.position.clone(), color: s.color, count: 10));
        add(
          FloatingCombatText(
            position: s.position + Vector2(0, -14),
            text: outcome.blocked ? 'BLOCK -${outcome.damage}' : '-${outcome.damage}',
            color: outcome.blocked ? Colors.lightBlueAccent : s.color,
            fontSize: 15,
          ),
        );
        _damageDealt += outcome.damage;
        player.gainChi(10);
        comboNotifier.value += 1;
        _maxCombo = math.max(_maxCombo, comboNotifier.value);
        _comboResetTimer = 2.4;
        _grantWeaponMastery(9);
      }
    }
  }

  void _grantWeaponMastery(double amount) {
    final upgraded = player.gainWeaponMastery(amount);
    weaponTierNotifier.value = player.weaponTier;
    if (upgraded) {
      add(
        ShockwaveRingComponent(
          position: player.position + Vector2(0, -player.effectiveHeight * 0.55),
          color: player.weaponTier.glowColor,
          maxRadius: 110,
        ),
      );
      add(
        FloatingCombatText(
          position: player.position + Vector2(0, -player.effectiveHeight - 28),
          text: 'WEAPON ${player.weaponTier.title}!',
          color: player.weaponTier.glowColor,
          fontSize: 19,
        ),
      );
      _shakeTimer = 0.16;
    }
  }

  @override
  void render(Canvas canvas) {
    if (_shakeTimer > 0) {
      canvas.save();
      final mag = _shakeTimer * 30;
      canvas.translate(
        (_rng.nextDouble() - 0.5) * mag,
        (_rng.nextDouble() - 0.5) * mag,
      );
      super.render(canvas);
      canvas.restore();
    } else {
      super.render(canvas);
    }
  }

  @override
  void onRemove() {
    playerHpNotifier.dispose();
    enemyHpNotifier.dispose();
    playerChiNotifier.dispose();
    enemyChiNotifier.dispose();
    playerStrengthNotifier.dispose();
    enemyStrengthNotifier.dispose();
    comboNotifier.dispose();
    timeRemainingNotifier.dispose();
    stanceNotifier.dispose();
    weaponTierNotifier.dispose();
    weaponMasteryNotifier.dispose();
    powerStatusNotifier.dispose();
    cooldownsNotifier.dispose();
    super.onRemove();
  }
}
