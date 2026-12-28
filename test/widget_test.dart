import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shadow_chronicles/app.dart';
import 'package:shadow_chronicles/game/components/fighter_component.dart';
import 'package:shadow_chronicles/game/shadow_fighter_game.dart';
import 'package:shadow_chronicles/models/combat_stance.dart';
import 'package:shadow_chronicles/models/level_data.dart';
import 'package:shadow_chronicles/models/life_stage.dart';
import 'package:shadow_chronicles/models/player_tier.dart';
import 'package:shadow_chronicles/models/user_profile.dart';
import 'package:shadow_chronicles/services/progress_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('50 levels span all 5 life stages from Boy to Old Master', () {
    expect(LevelData.allLevels.length, 50);
    expect(LevelData.getLevel(1).stage, LifeStage.boy);
    expect(LevelData.getLevel(10).stage, LifeStage.boy);
    expect(LevelData.getLevel(11).stage, LifeStage.youth);
    expect(LevelData.getLevel(21).stage, LifeStage.adult);
    expect(LevelData.getLevel(31).stage, LifeStage.veteran);
    expect(LevelData.getLevel(41).stage, LifeStage.oldMaster);
    expect(LevelData.getLevel(50).stage, LifeStage.oldMaster);
    expect(LevelData.getLevel(50).isBoss, isTrue);
  });

  test('Level scoring, star rating, and tier promotion work accurately', () async {
    final repo = ProgressRepository();
    await repo.load();

    expect(repo.progress.currentTier.index, 0);
    expect(repo.progress.highestUnlockedLevel, 1);

    // Record several high-scoring victories to trigger tier promotion
    for (int i = 1; i <= 4; i++) {
      final level = LevelData.getLevel(i);
      final summary = await repo.recordBattleResult(
        level: level,
        result: const BattleResult(
          victory: true,
          remainingHpRatio: 0.9,
          elapsedSeconds: 15,
          maxCombo: 6,
          damageDealt: 180,
        ),
      );
      expect(summary.starsEarned, 3);
      expect(summary.scoreEarned, greaterThan(1000));
    }

    expect(repo.progress.highestUnlockedLevel, 5);
    expect(repo.progress.currentTier.index, greaterThanOrEqualTo(1));
    expect(repo.progress.currentTier.name, isNot(PlayerTier.allTiers.first.name));
  });

  testWidgets('HomeScreen renders Shadow Chronicles title and navigation',
      (tester) async {
    final repo = ProgressRepository();
    await repo.load();

    await tester.pumpWidget(ShadowChroniclesApp(repository: repo));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('SHADOW\nCHRONICLES'), findsOneWidget);
    expect(find.text('PLAY LEVEL 1'), findsOneWidget);
    expect(find.text('50-Level Story Map'), findsOneWidget);
    expect(find.text('Tier Promotion Ladder'), findsOneWidget);
    expect(find.text('Armory & Future Store'), findsOneWidget);
  });

  test('Combat stances, mid-battle weapon upgrades, and perfect parry work', () {
    final fighter = FighterComponent(
      isPlayer: true,
      lifeStage: LifeStage.adult,
      maxHp: 150,
      baseDamage: 20,
      groundY: 300,
      arenaWidth: 800,
      auraColor: const Color(0xFFFF7043),
    );

    expect(fighter.stance, CombatStance.wind);
    fighter.switchStance();
    expect(fighter.stance, CombatStance.air);
    fighter.switchStance();
    expect(fighter.stance, CombatStance.fire);
    fighter.switchStance();
    expect(fighter.stance, CombatStance.water);

    // Weapon upgrades while fighting
    expect(fighter.weaponTier, WeaponUpgradeTier.base);
    expect(fighter.gainWeaponMastery(35), isTrue);
    expect(fighter.weaponTier, WeaponUpgradeTier.tempered);
    expect(fighter.gainWeaponMastery(70), isTrue);
    expect(fighter.weaponTier, WeaponUpgradeTier.celestialRelic);

    // Timed Perfect Parry
    fighter.facingRight = true;
    fighter.setBlocking(true);
    fighter.state = FighterState.block;
    final parry = fighter.takeDamage(30, fromRight: true);
    expect(parry.perfectParry, isTrue);
    expect(parry.damage, 0);
  });

  test('Both player and enemy cannot reuse a strike for 2 seconds', () {
    for (final isPlayer in [true, false]) {
      final f = FighterComponent(
        isPlayer: isPlayer,
        lifeStage: LifeStage.boy,
        maxHp: 120,
        baseDamage: 14,
        groundY: 300,
        arenaWidth: 800,
        auraColor: const Color(0xFF4FC3F7),
      );

      expect(f.startLightAttack(), isTrue);
      expect(f.lightAttackCooldown, 2.0);
      // Finish attack animation (0.5s) — still locked by 2s cooldown
      f.update(0.5);
      expect(f.startLightAttack(), isFalse);
      // Other strike features remain usable
      expect(f.startKick(), isTrue);
      expect(f.kickCooldown, 2.0);

      // After 2.1 seconds total, light attack is usable again
      f.update(1.6);
      expect(f.startLightAttack(), isTrue);
    }
  });

  test('Elemental powers last 10s and recharge after 20s', () {
    final f = FighterComponent(
      isPlayer: true,
      lifeStage: LifeStage.adult,
      maxHp: 150,
      baseDamage: 20,
      groundY: 300,
      arenaWidth: 800,
      auraColor: const Color(0xFF4DD0E1),
    )..position = Vector2(200, 300);

    // Air float for 10s, 20s recharge
    f.stance = CombatStance.air;
    expect(f.activateElementalPower(), isTrue);
    expect(f.isAirFloating, isTrue);
    expect(f.powerActiveTimer, 10.0);
    expect(f.powerRechargeTimer, 20.0);
    expect(f.activateElementalPower(), isFalse);

    // After 10.1s, active buff ends, still recharging
    f.update(10.1);
    expect(f.isAirFloating, isFalse);
    expect(f.activateElementalPower(), isFalse);

    // After another 10s (20.1s total), recharged!
    f.update(10.0);
    expect(f.isPowerReady, isTrue);

    // Fire boosts effectiveStrength (+45%)
    f.stance = CombatStance.fire;
    final baseStr = f.effectiveStrength;
    expect(f.activateElementalPower(), isTrue);
    expect(f.isFireBlazing, isTrue);
    expect(f.effectiveStrength, greaterThan(baseStr));

    // Water slipAndFall staggers opponent
    final enemy = FighterComponent(
      isPlayer: false,
      lifeStage: LifeStage.adult,
      maxHp: 150,
      baseDamage: 15,
      groundY: 300,
      arenaWidth: 800,
      auraColor: Colors.red,
    );
    enemy.slipAndFall();
    expect(enemy.state, FighterState.staggered);
  });

  test('Multi-user Guest profiles, Google Play/Apple linking, and telemetry work',
      () async {
    final repo = ProgressRepository();
    await repo.load();

    expect(repo.profiles.length, 1);
    expect(repo.activeProfile.authProvider, AuthProviderType.guest);

    // Link Guest -> Google Play
    final linkRes = await repo.linkActiveProfile(AuthProviderType.googlePlay);
    expect(linkRes.success, isTrue);
    expect(repo.activeProfile.authProvider, AuthProviderType.googlePlay);

    // Create second Guest profile & link to Apple
    final guest2 = await repo.createGuestProfile(customName: 'NinjaTwo');
    expect(repo.profiles.length, 2);
    expect(repo.activeProfile.id, guest2.id);

    final appleRes = await repo.linkActiveProfile(AuthProviderType.apple);
    expect(appleRes.success, isTrue);
    expect(repo.activeProfile.authProvider, AuthProviderType.apple);

    // Record battle logs telemetry
    await repo.recordBattleResult(
      level: LevelData.getLevel(1),
      result: const BattleResult(
        victory: true,
        remainingHpRatio: 0.85,
        elapsedSeconds: 32,
        maxCombo: 4,
        damageDealt: 290,
      ),
      selectedPower: 'FIRE',
      weaponTierReached: 2,
    );
    expect(repo.telemetryEvents.length, 1);
    expect(repo.telemetryEvents.first.selectedPower, 'FIRE');
  });
}
