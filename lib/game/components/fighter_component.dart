import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../models/combat_stance.dart';
import '../../models/level_data.dart';
import '../../models/life_stage.dart';

enum FighterState {
  idle,
  walk,
  jump,
  dash,
  lightAttack,
  heavyAttack,
  kick,
  airSlash,
  throwShuriken,
  shadowSurge,
  block,
  hurt,
  staggered,
  ko,
}

/// Randomized Chinese Kung Fu forms for cinematic idle & strike flourishes.
enum KungFuForm {
  crane,
  tiger,
  dragon,
  mantis,
  drunken,
}

class _AfterImage {
  _AfterImage({
    required this.x,
    required this.y,
    required this.facingRight,
    required this.alpha,
    required this.bodyAngle,
  });
  final double x;
  final double y;
  final bool facingRight;
  final double bodyAngle;
  double alpha;
}

class FighterComponent extends PositionComponent {
  FighterComponent({
    required this.isPlayer,
    required this.lifeStage,
    required this.maxHp,
    required this.baseDamage,
    required this.groundY,
    required this.arenaWidth,
    required this.auraColor,
    this.enemyArchetype,
    this.scaleMultiplier = 1.0,
    this.moveSpeed = 185.0,
  }) : super(anchor: Anchor.bottomCenter) {
    hp = maxHp;
  }

  final bool isPlayer;
  final LifeStage lifeStage;
  final EnemyArchetype? enemyArchetype;
  final int maxHp;
  final int baseDamage;
  final double groundY;
  final double arenaWidth;
  final Color auraColor;
  final double scaleMultiplier;
  final double moveSpeed;

  int hp = 100;
  double chi = 0; // 0..100 for Shadow Surge
  CombatStance stance = CombatStance.wind;
  double weaponMastery = 0;
  WeaponUpgradeTier weaponTier = WeaponUpgradeTier.base;

  bool facingRight = true;
  FighterState state = FighterState.idle;
  KungFuForm kungFuForm = KungFuForm.crane;
  int lightComboStep = 0; // 1, 2, 3

  double _vy = 0;
  double _vx = 0;
  double _stateTimer = 0;
  double _animTime = 0;
  double _kungFuTimer = 2.4;
  final math.Random _rng = math.Random();
  double _comboChainWindow = 0;
  bool _attackHasHit = false;
  double _moveInput = 0;
  bool _isBlockingInput = false;
  double _blockHeldDuration = 0;
  double _hurtFlash = 0;
  double _trailSpawnTimer = 0;
  int _jumpsUsed = 0;
  double _flipAngle = 0;
  bool _isFlipping = false;
  double lightAttackCooldown = 0;
  double heavyAttackCooldown = 0;
  double kickCooldown = 0;
  double shurikenCooldown = 0;
  double shadowSurgeCooldown = 0;
  double powerActiveTimer = 0;
  double powerRechargeTimer = 0;
  final List<_AfterImage> _afterImages = [];

  static const double _gravity = 1080.0;
  static const double moveCooldownSeconds = 2.0;
  static const double powerDurationSeconds = 10.0;
  static const double powerRechargeSeconds = 20.0;

  bool get isGrounded => position.y >= groundY - 0.5;
  bool get isDead => hp <= 0 || state == FighterState.ko;
  bool get canThrowShuriken => !isDead && shurikenCooldown <= 0;
  bool get isPowerReady => !isDead && powerRechargeTimer <= 0;
  bool get isAirFloating => stance == CombatStance.air && powerActiveTimer > 0;
  bool get isWindBoosted => stance == CombatStance.wind && powerActiveTimer > 0;
  bool get isFireBlazing => stance == CombatStance.fire && powerActiveTimer > 0;

  /// Effective combat strength displayed in the HUD for both sides.
  int get effectiveStrength {
    final stanceDmg = isPlayer ? stance.damageMultiplier : 1.0;
    final wpnDmg = isPlayer ? weaponTier.damageMultiplier : 1.0;
    final fireBoost = (isPlayer && isFireBlazing) ? 1.45 : 1.0;
    return (baseDamage * stanceDmg * wpnDmg * fireBoost).round();
  }

  /// Power factor (0.2 .. 1.0) driving the arena's elemental intensity.
  double get powerFactor =>
      (0.20 +
              (weaponMastery / 100.0) * 0.45 +
              (chi / 100.0) * 0.25 +
              (powerActiveTimer > 0 ? 0.25 : 0.0))
          .clamp(0.20, 1.0);

  bool get isBusy =>
      state == FighterState.lightAttack ||
      state == FighterState.heavyAttack ||
      state == FighterState.kick ||
      state == FighterState.airSlash ||
      state == FighterState.throwShuriken ||
      state == FighterState.shadowSurge ||
      state == FighterState.dash ||
      state == FighterState.hurt ||
      state == FighterState.staggered ||
      state == FighterState.ko;

  double get effectiveHeight =>
      118.0 * (isPlayer ? lifeStage.heightScale : scaleMultiplier);

  double get effectiveBulk =>
      isPlayer ? lifeStage.bulkScale : scaleMultiplier;

  Color get activeAuraColor => isPlayer
      ? (isFireBlazing
          ? const Color(0xFFFF1744)
          : (weaponTier != WeaponUpgradeTier.base
              ? weaponTier.glowColor
              : stance.color))
      : auraColor;

  /// Activates the chosen elemental power (10s duration, 20s recharge).
  bool activateElementalPower() {
    if (!isPowerReady) return false;
    powerRechargeTimer = powerRechargeSeconds;
    if (stance != CombatStance.water) {
      powerActiveTimer = powerDurationSeconds;
    }
    if (stance == CombatStance.air) {
      position.y = math.min(position.y, groundY - 78);
      _vy = 0;
      state = FighterState.jump;
    }
    return true;
  }

  /// Causes the fighter to slip and fall (Water power effect).
  void slipAndFall({double duration = 1.4}) {
    if (isDead) return;
    state = FighterState.staggered;
    _stateTimer = duration;
    _vx = (facingRight ? -1 : 1) * 180.0;
    hp = math.max(1, hp - 10);
  }

  void switchStance() {
    if (isDead) return;
    stance = stance.next;
  }

  void setMoveInput(double dir) {
    _moveInput = dir.clamp(-1.0, 1.0);
  }

  void setBlocking(bool blocking) {
    if (blocking && !_isBlockingInput) {
      _blockHeldDuration = 0;
    }
    _isBlockingInput = blocking;
  }

  /// Supports fluid Double-Jump with a 360-degree ninja somersault!
  void jump() {
    if (isDead || state == FighterState.hurt || state == FighterState.staggered) {
      return;
    }
    if (isGrounded) {
      _vy = -480.0;
      _jumpsUsed = 1;
      _isFlipping = false;
      _flipAngle = 0;
      state = FighterState.jump;
    } else if (_jumpsUsed < 2) {
      _vy = -435.0;
      _jumpsUsed = 2;
      _isFlipping = true;
      _flipAngle = 0;
      state = FighterState.jump;
    }
  }

  /// Fluid Dash that can cancel out of light attacks or throws!
  void dash(double dir) {
    if (isDead ||
        state == FighterState.hurt ||
        state == FighterState.staggered ||
        state == FighterState.shadowSurge) {
      return;
    }
    final d = dir == 0 ? (facingRight ? 1.0 : -1.0) : dir.sign;
    _vx = d * 430.0 * (isPlayer ? stance.speedMultiplier : 1.0);
    state = FighterState.dash;
    _stateTimer = 0.28;
    _isFlipping = false;
  }

  bool startLightAttack() {
    if (isDead || lightAttackCooldown > 0) return false;
    if (!isGrounded &&
        state != FighterState.hurt &&
        state != FighterState.staggered &&
        state != FighterState.airSlash) {
      lightAttackCooldown = moveCooldownSeconds;
      state = FighterState.airSlash;
      _stateTimer = 0.44;
      _attackHasHit = false;
      return true;
    }
    if (isBusy) return false;

    lightAttackCooldown = moveCooldownSeconds;
    lightComboStep = _comboChainWindow > 0 ? (lightComboStep % 3) + 1 : 1;
    _comboChainWindow = 0.85;
    state = FighterState.lightAttack;
    _stateTimer = lightComboStep == 3 ? 0.48 : 0.40;
    _attackHasHit = false;
    _vx = (facingRight ? 1 : -1) * (lightComboStep == 3 ? 140.0 : 80.0);
    return true;
  }

  bool startHeavyAttack() {
    if (isDead || isBusy || heavyAttackCooldown > 0) return false;
    heavyAttackCooldown = moveCooldownSeconds;
    if (!isGrounded) {
      state = FighterState.airSlash;
      _stateTimer = 0.46;
      _attackHasHit = false;
      return true;
    }
    state = FighterState.heavyAttack;
    _stateTimer = 0.62;
    _attackHasHit = false;
    _vx = (facingRight ? 1 : -1) * 105.0;
    return true;
  }

  bool startKick() {
    if (isDead || isBusy || kickCooldown > 0) return false;
    kickCooldown = moveCooldownSeconds;
    state = FighterState.kick;
    _stateTimer = 0.46;
    _attackHasHit = false;
    _vx = (facingRight ? 1 : -1) * 145.0;
    return true;
  }

  bool startShurikenThrow() {
    if (!canThrowShuriken ||
        state == FighterState.hurt ||
        state == FighterState.staggered ||
        state == FighterState.shadowSurge) {
      return false;
    }
    shurikenCooldown = moveCooldownSeconds;
    state = FighterState.throwShuriken;
    _stateTimer = 0.28;
    if (!isGrounded && _vy > 0) {
      _vy *= 0.4; // brief ninja air-hang on throw!
    }
    return true;
  }

  bool startShadowSurge() {
    if (isDead || isBusy || chi < 100 || shadowSurgeCooldown > 0) return false;
    chi = 0;
    shadowSurgeCooldown = moveCooldownSeconds;
    state = FighterState.shadowSurge;
    _stateTimer = 0.76;
    _attackHasHit = false;
    _vx = (facingRight ? 1 : -1) * 260.0;
    return true;
  }

  bool get isAttackActive {
    if (_attackHasHit) return false;
    switch (state) {
      case FighterState.lightAttack:
        return _stateTimer <= 0.28 && _stateTimer >= 0.10;
      case FighterState.kick:
      case FighterState.airSlash:
        return _stateTimer <= 0.32 && _stateTimer >= 0.12;
      case FighterState.heavyAttack:
        return _stateTimer <= 0.38 && _stateTimer >= 0.14;
      case FighterState.shadowSurge:
        return _stateTimer <= 0.56 && _stateTimer >= 0.14;
      default:
        return false;
    }
  }

  double get attackReach {
    final stanceReach = isPlayer ? stance.reachMultiplier : 1.0;
    final wpnReach = isPlayer ? weaponTier.reachBonus : 0.0;
    switch (state) {
      case FighterState.lightAttack:
        return (86.0 + (lightComboStep == 3 ? 16 : 0)) *
                effectiveBulk *
                stanceReach +
            wpnReach;
      case FighterState.kick:
        return 94.0 * effectiveBulk * stanceReach;
      case FighterState.airSlash:
        return 98.0 * effectiveBulk * stanceReach + wpnReach;
      case FighterState.heavyAttack:
        return 110.0 * effectiveBulk * stanceReach + wpnReach;
      case FighterState.shadowSurge:
        return 148.0 * effectiveBulk * stanceReach + wpnReach;
      default:
        return 0;
    }
  }

  int get currentAttackDamage {
    final stanceDmg = isPlayer ? stance.damageMultiplier : 1.0;
    final wpnDmg = isPlayer ? weaponTier.damageMultiplier : 1.0;
    final fireBoost = (isPlayer && isFireBlazing) ? 1.45 : 1.0;
    final raw = switch (state) {
      FighterState.lightAttack =>
        baseDamage * (lightComboStep == 3 ? 1.35 : 1.0),
      FighterState.kick => baseDamage * 1.25,
      FighterState.airSlash => baseDamage * 1.40,
      FighterState.heavyAttack => baseDamage * 1.85,
      FighterState.shadowSurge => baseDamage * 2.95,
      _ => 0.0,
    };
    return (raw * stanceDmg * wpnDmg * fireBoost).round();
  }

  void markAttackLanded() {
    _attackHasHit = true;
  }

  bool gainWeaponMastery(double amount) {
    if (!isPlayer) return false;
    weaponMastery = math.min(100, weaponMastery + amount);
    final nextTier = WeaponUpgradeTierInfo.fromMastery(weaponMastery);
    if (nextTier.index > weaponTier.index) {
      weaponTier = nextTier;
      return true;
    }
    return false;
  }

  void stagger({double duration = 0.65}) {
    if (isDead) return;
    state = FighterState.staggered;
    _stateTimer = duration;
    _vx = (facingRight ? -1 : 1) * 140.0;
  }

  ({int damage, bool blocked, bool perfectParry}) takeDamage(
    int rawDamage, {
    required bool fromRight,
    bool unblockable = false,
  }) {
    if (isDead) return (damage: 0, blocked: false, perfectParry: false);

    final facingAttacker = facingRight == fromRight;
    final isBlocking =
        !unblockable && state == FighterState.block && facingAttacker;

    if (isBlocking && _blockHeldDuration <= stance.parryWindowSeconds) {
      gainChi(28);
      _vx = (fromRight ? -1 : 1) * 35.0;
      return (damage: 0, blocked: true, perfectParry: true);
    }

    final mitigation = isPlayer ? stance.blockMitigation : 0.75;
    final actual = isBlocking
        ? math.max(1, (rawDamage * (1.0 - mitigation)).round())
        : rawDamage;
    hp = math.max(0, hp - actual);
    _hurtFlash = 0.15;

    if (!isBlocking) {
      _vx = (fromRight ? -1 : 1) * 175.0;
      if (hp <= 0) {
        state = FighterState.ko;
        _stateTimer = 1.0;
      } else if (state != FighterState.shadowSurge) {
        state = FighterState.hurt;
        _stateTimer = 0.16;
      }
    } else {
      _vx = (fromRight ? -1 : 1) * 65.0;
    }

    gainChi(isBlocking ? 14 : 18);
    return (damage: actual, blocked: isBlocking, perfectParry: false);
  }

  void gainChi(double amount) {
    final mult =
        isPlayer ? lifeStage.chiRateMultiplier * stance.chiGainMultiplier : 1.0;
    chi = math.min(100, chi + amount * mult);
  }

  double _currentBodyTilt() {
    if (state == FighterState.ko) return -math.pi * 0.46;
    if (state == FighterState.staggered) return math.sin(_animTime * 18) * 0.15;
    if (_isFlipping) return _flipAngle;
    if (state == FighterState.dash) return 0.42;
    if (state == FighterState.walk) return 0.28;
    if (state == FighterState.lightAttack || state == FighterState.heavyAttack) {
      return 0.22;
    }
    if (state == FighterState.kick) return -0.18;
    if (state == FighterState.throwShuriken) return 0.18;
    return 0.08;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
    if (_hurtFlash > 0) _hurtFlash = math.max(0, _hurtFlash - dt);
    if (_comboChainWindow > 0) {
      _comboChainWindow = math.max(0, _comboChainWindow - dt);
    }
    if (lightAttackCooldown > 0) {
      lightAttackCooldown = math.max(0, lightAttackCooldown - dt);
    }
    if (heavyAttackCooldown > 0) {
      heavyAttackCooldown = math.max(0, heavyAttackCooldown - dt);
    }
    if (kickCooldown > 0) {
      kickCooldown = math.max(0, kickCooldown - dt);
    }
    if (shurikenCooldown > 0) {
      shurikenCooldown = math.max(0, shurikenCooldown - dt);
    }
    if (shadowSurgeCooldown > 0) {
      shadowSurgeCooldown = math.max(0, shadowSurgeCooldown - dt);
    }
    if (powerActiveTimer > 0) {
      powerActiveTimer = math.max(0, powerActiveTimer - dt);
    }
    if (powerRechargeTimer > 0) {
      powerRechargeTimer = math.max(0, powerRechargeTimer - dt);
    }

    if (_isFlipping) {
      _flipAngle += dt * 16.5;
      if (_flipAngle >= math.pi * 2) {
        _isFlipping = false;
        _flipAngle = 0;
      }
    }

    for (final img in _afterImages) {
      img.alpha -= dt * 4.5;
    }
    _afterImages.removeWhere((img) => img.alpha <= 0);

    final shouldTrail = state == FighterState.dash ||
        state == FighterState.shadowSurge ||
        isWindBoosted ||
        isFireBlazing ||
        _isFlipping ||
        (isPlayer &&
            weaponTier.index >= 2 &&
            (state == FighterState.lightAttack ||
                state == FighterState.heavyAttack ||
                state == FighterState.kick));
    if (shouldTrail) {
      _trailSpawnTimer -= dt;
      if (_trailSpawnTimer <= 0) {
        _trailSpawnTimer = 0.04;
        _afterImages.add(
          _AfterImage(
            x: position.x,
            y: position.y,
            facingRight: facingRight,
            alpha: 0.48,
            bodyAngle: _currentBodyTilt(),
          ),
        );
      }
    }

    if (_stateTimer > 0) {
      _stateTimer -= dt;
      if (_stateTimer <= 0 && state != FighterState.ko) {
        state = isGrounded ? FighterState.idle : FighterState.jump;
        if (isGrounded) _vx = 0;
      }
    }

    // Fluid ground & air steering!
    if (!isBusy) {
      if (_isBlockingInput && isGrounded) {
        state = FighterState.block;
        _blockHeldDuration += dt;
        _vx = 0;
      } else {
        if (isGrounded) {
          state = _moveInput.abs() > 0.05
              ? FighterState.walk
              : FighterState.idle;
        }
        final windBoost = (isPlayer && isWindBoosted) ? 1.50 : 1.0;
        final speed = moveSpeed *
            windBoost *
            (isPlayer
                ? lifeStage.speedMultiplier * stance.speedMultiplier
                : 1.0);
        final targetVx = _moveInput * speed;
        _vx += (targetVx - _vx) * math.min(1.0, dt * 16.0);
      }
    } else if (!isGrounded &&
        state != FighterState.dash &&
        state != FighterState.shadowSurge &&
        _moveInput.abs() > 0.05) {
      _vx += _moveInput * 360.0 * dt;
    }

    if (_kungFuTimer > 0) {
      _kungFuTimer -= dt;
      if (_kungFuTimer <= 0) {
        _kungFuTimer = 1.8 + _rng.nextDouble() * 1.8;
        kungFuForm =
            KungFuForm.values[_rng.nextInt(KungFuForm.values.length)];
      }
    }

    position.x = (position.x + _vx * dt).clamp(44.0, arenaWidth - 44.0);

    if (isAirFloating) {
      // Float smoothly in mid-air for 10 seconds
      final targetY = groundY - 78 + math.sin(_animTime * 3.8) * 7;
      position.y += (targetY - position.y) * math.min(1.0, dt * 5.0);
      _vy = 0;
    } else if (!isGrounded || _vy < 0) {
      final gravScale = isPlayer ? stance.gravityMultiplier : 1.0;
      _vy += _gravity * gravScale * dt;
      position.y += _vy * dt;
      if (position.y >= groundY) {
        position.y = groundY;
        _vy = 0;
        _jumpsUsed = 0;
        _isFlipping = false;
        _flipAngle = 0;
        if (state == FighterState.jump || state == FighterState.airSlash) {
          state = FighterState.idle;
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    for (final img in _afterImages) {
      canvas.save();
      canvas.translate(img.x - position.x, img.y - position.y);
      _drawNinjaSilhouette(
        canvas,
        facingRight: img.facingRight,
        bodyColor: activeAuraColor.withValues(alpha: img.alpha * 0.55),
        outlineAlpha: 0,
        isAfterImage: true,
        tiltOverride: img.bodyAngle,
      );
      canvas.restore();
    }

    _drawNinjaSilhouette(
      canvas,
      facingRight: facingRight,
      bodyColor: _hurtFlash > 0
          ? Colors.white
          : (isPlayer ? const Color(0xFF090A10) : _enemyBodyColor()),
      outlineAlpha: isPlayer ? 0.72 : 0.45,
      isAfterImage: false,
    );
  }

  void _drawNinjaSilhouette(
    Canvas canvas, {
    required bool facingRight,
    required Color bodyColor,
    required double outlineAlpha,
    required bool isAfterImage,
    double? tiltOverride,
  }) {
    canvas.save();
    if (!facingRight) {
      canvas.scale(-1, 1);
    }

    final h = effectiveHeight;
    final b = effectiveBulk;
    final accent = activeAuraColor;

    if (!isAfterImage && isGrounded) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 2), width: 60 * b, height: 11),
        Paint()..color = Colors.black.withValues(alpha: 0.48),
      );
    }

    if (!isAfterImage &&
        (chi >= 100 ||
            state == FighterState.shadowSurge ||
            (isPlayer && weaponTier != WeaponUpgradeTier.base))) {
      canvas.drawCircle(
        Offset(0, -h * 0.52),
        h * (chi >= 100 ? 0.48 : 0.34),
        Paint()
          ..color = accent.withValues(alpha: 0.22 + 0.10 * math.sin(_animTime * 8))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }

    final outlinePaint = Paint()
      ..color = accent.withValues(alpha: outlineAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9;

    final bodyPaint = Paint()..color = bodyColor;
    final limbPaint = Paint()
      ..color = bodyColor
      ..strokeWidth = 9.5 * b
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    // Coiled crouch & agile body tilt around hip/center
    final crouch = state == FighterState.dash
        ? 18.0
        : (state == FighterState.walk ? 9.0 : 6.0);
    final breathe = math.sin(_animTime * 4.2) * 2.2;
    final tilt = tiltOverride ?? _currentBodyTilt();

    // Rotate upper body / full body smoothly for flips & sprints
    final pivotY = -h * 0.46;
    canvas.translate(0, pivotY);
    canvas.rotate(tilt);
    canvas.translate(0, -pivotY);

    final hip = Offset(0, -h * 0.40 + crouch + breathe * 0.4);
    final hunch = isPlayer && lifeStage == LifeStage.oldMaster ? 6.0 : 0.0;
    final shoulder = Offset(hunch + 2, -h * 0.72 + crouch + breathe);
    final headCenter = Offset(hunch + 4, -h * 0.87 + crouch + breathe);

    // Dynamic articulated legs (knees bent in agile stance or tucked in flip!)
    final runPhase = _animTime * 14.0;
    late Offset leftFoot;
    late Offset rightFoot;
    late Offset leftKnee;
    late Offset rightKnee;

    if (_isFlipping) {
      // Tucked somersault legs
      leftFoot = Offset(-10 * b, -h * 0.24);
      rightFoot = Offset(8 * b, -h * 0.22);
      leftKnee = Offset(10 * b, -h * 0.36);
      rightKnee = Offset(14 * b, -h * 0.34);
    } else if (state == FighterState.kick) {
      // High flying ninja kick
      leftFoot = Offset(-14 * b, 0);
      leftKnee = Offset(-4 * b, -h * 0.20);
      rightKnee = Offset(22 * b, -h * 0.44);
      rightFoot = Offset(48 * b, -h * 0.48);
    } else if (state == FighterState.walk || state == FighterState.dash) {
      final stride = state == FighterState.dash ? 28.0 : 22.0;
      final s1 = math.sin(runPhase);
      final s2 = math.sin(runPhase + math.pi);
      leftFoot = Offset(s1 * stride * b, -math.max(0.0, s1) * 14);
      rightFoot = Offset(s2 * stride * b, -math.max(0.0, s2) * 14);
      leftKnee = Offset((hip.dx + leftFoot.dx) * 0.5 + 10 * b, -h * 0.22);
      rightKnee = Offset((hip.dx + rightFoot.dx) * 0.5 + 10 * b, -h * 0.22);
    } else {
      // Randomized Chinese Kung Fu idle stances
      switch (kungFuForm) {
        case KungFuForm.crane:
          // Crane one-legged poised balance
          leftFoot = Offset(-10 * b, 0);
          leftKnee = Offset(-4 * b, -h * 0.21);
          rightKnee = Offset(18 * b, -h * 0.34);
          rightFoot = Offset(10 * b, -h * 0.16);
          break;
        case KungFuForm.tiger:
          // Low wide Tiger horse-stance
          leftFoot = Offset(-24 * b, 0);
          rightFoot = Offset(24 * b, 0);
          leftKnee = Offset(-16 * b, -h * 0.19 + crouch * 0.5);
          rightKnee = Offset(24 * b, -h * 0.19 + crouch * 0.5);
          break;
        case KungFuForm.drunken:
          // Flowing Drunken sway
          final sway = math.sin(_animTime * 3.2) * 8 * b;
          leftFoot = Offset(-16 * b + sway, 0);
          rightFoot = Offset(18 * b - sway, 0);
          leftKnee = Offset(-8 * b + sway, -h * 0.21);
          rightKnee = Offset(20 * b, -h * 0.22);
          break;
        case KungFuForm.dragon:
        case KungFuForm.mantis:
          // Coiled Dragon / Mantis forward-weighted stance
          leftFoot = Offset(-19 * b, 0);
          rightFoot = Offset(20 * b, 0);
          leftKnee = Offset(-10 * b, -h * 0.21 + crouch * 0.4);
          rightKnee = Offset(22 * b, -h * 0.21 + crouch * 0.4);
          break;
      }
    }

    canvas.drawPath(
      Path()
        ..moveTo(hip.dx, hip.dy)
        ..lineTo(leftKnee.dx, leftKnee.dy)
        ..lineTo(leftFoot.dx, leftFoot.dy),
      limbPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(hip.dx, hip.dy)
        ..lineTo(rightKnee.dx, rightKnee.dy)
        ..lineTo(rightFoot.dx, rightFoot.dy),
      limbPaint,
    );

    // Flowing Ninja Scarf / Sash (every player stage has a sleek flowing ninja scarf!)
    if (!isAfterImage && isPlayer) {
      final wave1 = math.sin(_animTime * 9.0) * 6;
      final wave2 = math.cos(_animTime * 7.5) * 9;
      final scarfLen = (state == FighterState.walk || state == FighterState.dash)
          ? 38.0
          : 26.0;
      final scarf = Path()
        ..moveTo(shoulder.dx - 4, shoulder.dy + 2)
        ..quadraticBezierTo(
          shoulder.dx - scarfLen * 0.55,
          shoulder.dy + wave1,
          shoulder.dx - scarfLen,
          shoulder.dy + 6 + wave2,
        )
        ..lineTo(shoulder.dx - scarfLen + 4, shoulder.dy + 12 + wave2)
        ..quadraticBezierTo(
          shoulder.dx - scarfLen * 0.5,
          shoulder.dy + 6 + wave1,
          shoulder.dx - 2,
          shoulder.dy + 7,
        )
        ..close();
      canvas.drawPath(scarf, Paint()..color = accent.withValues(alpha: 0.85));
    }

    // Tapered athletic torso
    final torsoPath = Path()
      ..moveTo(shoulder.dx - 11 * b, shoulder.dy)
      ..lineTo(shoulder.dx + 12 * b, shoulder.dy)
      ..lineTo(hip.dx + 7 * b, hip.dy)
      ..lineTo(hip.dx - 7 * b, hip.dy)
      ..close();
    canvas.drawPath(torsoPath, bodyPaint);
    if (!isAfterImage) canvas.drawPath(torsoPath, outlinePaint);

    // Back arm (swept back during ninja sprint, or poised for balance)
    final backHand = (state == FighterState.walk || state == FighterState.dash)
        ? Offset(shoulder.dx - 26 * b, shoulder.dy + 14)
        : Offset(shoulder.dx - 16 * b, shoulder.dy + 18);
    canvas.drawLine(
      shoulder,
      backHand,
      limbPaint..strokeWidth = 7.5 * b,
    );

    // Head with Ninja Hood/Mask silhouette
    final headRadius = 11.0 * b.clamp(0.85, 1.15);
    canvas.drawCircle(headCenter, headRadius, bodyPaint);
    if (!isAfterImage) {
      canvas.drawCircle(headCenter, headRadius, outlinePaint);
      // Sharp ninja eye slit
      canvas.drawLine(
        Offset(headCenter.dx + 2, headCenter.dy - 1),
        Offset(headCenter.dx + headRadius * 0.72, headCenter.dy - 2),
        Paint()
          ..color = isPlayer ? accent : const Color(0xFFFF5252)
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );
    }

    // Age details
    if (!isAfterImage && isPlayer) {
      if (lifeStage == LifeStage.veteran) {
        final beard = Path()
          ..moveTo(headCenter.dx + 2, headCenter.dy + headRadius * 0.4)
          ..lineTo(headCenter.dx + headRadius * 0.9, headCenter.dy + headRadius * 1.1)
          ..lineTo(headCenter.dx - 3, headCenter.dy + headRadius * 1.0)
          ..close();
        canvas.drawPath(beard, Paint()..color = const Color(0xFFCFD8DC));
      } else if (lifeStage == LifeStage.oldMaster) {
        final beard = Path()
          ..moveTo(headCenter.dx + 3, headCenter.dy + headRadius * 0.4)
          ..lineTo(headCenter.dx + 12, headCenter.dy + 28)
          ..lineTo(headCenter.dx - 2, headCenter.dy + 24)
          ..close();
        canvas.drawPath(beard, Paint()..color = const Color(0xFFECEFF1));
      }
    }

    // Front Weapon Arm (2-segment shoulder -> elbow -> hand) with expressive move animations
    double armAngle = stance == CombatStance.water
        ? 0.50
        : (kungFuForm == KungFuForm.crane ? -0.35 : 0.22);
    if (state == FighterState.walk || state == FighterState.dash) {
      armAngle = 2.4; // Ninja-run swept weapon back!
    } else if (state == FighterState.lightAttack) {
      final p = (1 - (_stateTimer / 0.44)).clamp(0.0, 1.0);
      if (lightComboStep == 1) {
        armAngle = -0.6 + p * 1.4; // Quick forward slash
      } else if (lightComboStep == 2) {
        armAngle = 0.9 - p * 1.7; // Reverse upward cut
      } else {
        armAngle = -1.1 + p * 2.4; // Spinning lunge finisher
      }
    } else if (state == FighterState.heavyAttack) {
      final p = (1 - (_stateTimer / 0.62)).clamp(0.0, 1.0);
      // Overhead windup then crushing slam
      armAngle = p < 0.38 ? -2.0 + p * 0.8 : -1.7 + (p - 0.38) * 3.8;
    } else if (state == FighterState.airSlash ||
        state == FighterState.shadowSurge) {
      final p = (1 - (_stateTimer / 0.56)).clamp(0.0, 1.0);
      armAngle = -1.4 + p * 2.6;
    } else if (state == FighterState.throwShuriken) {
      armAngle = -0.15;
    } else if (state == FighterState.block) {
      armAngle = -0.9;
    }

    final elbow = Offset(
      shoulder.dx + math.cos(armAngle + 0.25) * 14 * b,
      shoulder.dy + math.sin(armAngle + 0.25) * 14 * b,
    );
    final hand = Offset(
      elbow.dx + math.cos(armAngle) * 15 * b,
      elbow.dy + math.sin(armAngle) * 15 * b,
    );
    canvas.drawPath(
      Path()
        ..moveTo(shoulder.dx, shoulder.dy)
        ..lineTo(elbow.dx, elbow.dy)
        ..lineTo(hand.dx, hand.dy),
      limbPaint..strokeWidth = 7.8 * b,
    );

    // Telegraphed red glint during enemy heavy attack windup so player can Perfect Parry!
    if (!isAfterImage &&
        !isPlayer &&
        state == FighterState.heavyAttack &&
        _stateTimer > 0.38) {
      canvas.drawCircle(
        hand,
        10,
        Paint()
          ..color = const Color(0xFFFF1744).withValues(alpha: 0.75)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawCircle(hand, 4, Paint()..color = Colors.white);
    }

    if (!isAfterImage && state != FighterState.throwShuriken) {
      _drawWeapon(canvas, hand, armAngle);
    }

    // Block / Parry shield shimmer
    if (!isAfterImage && state == FighterState.block) {
      final isParryWindow =
          isPlayer && _blockHeldDuration <= stance.parryWindowSeconds;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(18 * b, -h * 0.50), width: 28, height: 74),
        -math.pi * 0.45,
        math.pi * 0.9,
        false,
        Paint()
          ..color = (isParryWindow ? const Color(0xFFFFD54F) : accent)
              .withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isParryWindow ? 4.5 : 3.0,
      );
    }

    canvas.restore();
  }

  Color _enemyBodyColor() {
    switch (enemyArchetype) {
      case EnemyArchetype.crimsonSamurai:
        return const Color(0xFF280B0B);
      case EnemyArchetype.finalShadow:
        return const Color(0xFF1A0B2E);
      default:
        return const Color(0xFF14161F);
    }
  }

  void _drawWeapon(Canvas canvas, Offset hand, double armAngle) {
    final fireActive = isPlayer && isFireBlazing;
    final thickness = 3.2 +
        (isPlayer ? weaponTier.bladeThicknessBonus : 0.0) +
        (fireActive ? 2.2 : 0.0);
    final reachAdd = isPlayer ? weaponTier.reachBonus * 0.55 : 0.0;
    final weaponColor = fireActive
        ? const Color(0xFFFF1744)
        : (isPlayer ? activeAuraColor : const Color(0xFFFF5252));

    final weaponPaint = Paint()
      ..color = weaponColor
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;

    if (fireActive || (isPlayer && weaponTier.index >= 1)) {
      final glowPaint = Paint()
        ..color = weaponColor.withValues(alpha: fireActive ? 0.85 : 0.55)
        ..strokeWidth = thickness + (fireActive ? 9 : 5)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, fireActive ? 10 : 6)
        ..strokeCap = StrokeCap.round;
      final tip = Offset(
        hand.dx + math.cos(armAngle - 0.35) * (42 + reachAdd),
        hand.dy + math.sin(armAngle - 0.35) * (42 + reachAdd),
      );
      canvas.drawLine(hand, tip, glowPaint);
    }

    if (!isPlayer) {
      final tip = Offset(
        hand.dx + math.cos(armAngle - 0.3) * 38,
        hand.dy + math.sin(armAngle - 0.3) * 38,
      );
      canvas.drawLine(hand, tip, weaponPaint);
      return;
    }

    switch (lifeStage) {
      case LifeStage.boy:
        final p1 = Offset(
          hand.dx - math.cos(armAngle - 0.5) * 22,
          hand.dy - math.sin(armAngle - 0.5) * 22,
        );
        final p2 = Offset(
          hand.dx + math.cos(armAngle - 0.5) * (36 + reachAdd),
          hand.dy + math.sin(armAngle - 0.5) * (36 + reachAdd),
        );
        canvas.drawLine(
          p1,
          p2,
          weaponPaint
            ..color = weaponTier == WeaponUpgradeTier.base
                ? const Color(0xFFBCAAA4)
                : weaponColor,
        );
        break;
      case LifeStage.youth:
        final tip = Offset(
          hand.dx + math.cos(armAngle - 0.2) * (28 + reachAdd),
          hand.dy + math.sin(armAngle - 0.2) * (28 + reachAdd),
        );
        canvas.drawLine(hand, tip, weaponPaint);
        break;
      case LifeStage.adult:
        final tip = Offset(
          hand.dx + math.cos(armAngle - 0.35) * (44 + reachAdd),
          hand.dy + math.sin(armAngle - 0.35) * (44 + reachAdd),
        );
        canvas.drawLine(hand, tip, weaponPaint);
        break;
      case LifeStage.veteran:
        final tip = Offset(
          hand.dx + math.cos(armAngle - 0.4) * (52 + reachAdd),
          hand.dy + math.sin(armAngle - 0.4) * (52 + reachAdd),
        );
        canvas.drawLine(hand, tip, weaponPaint..strokeWidth = thickness + 1.2);
        break;
      case LifeStage.oldMaster:
        final tip = Offset(
          hand.dx + math.cos(armAngle - 0.25) * (42 + reachAdd),
          hand.dy + math.sin(armAngle - 0.25) * (42 + reachAdd),
        );
        canvas.drawLine(hand, tip, weaponPaint);
        canvas.drawCircle(
          tip,
          5.0 + weaponTier.index * 1.5,
          Paint()..color = const Color(0xFFFFD54F),
        );
        break;
    }
  }
}
