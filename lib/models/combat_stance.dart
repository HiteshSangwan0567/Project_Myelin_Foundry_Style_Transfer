import 'package:flutter/material.dart';

/// Four elemental martial-arts styles switchable mid-battle,
/// each altering movement physics, combat perks, and the arena environment.
enum CombatStance {
  wind,
  air,
  fire,
  water,
}

extension CombatStanceInfo on CombatStance {
  String get label {
    switch (this) {
      case CombatStance.wind:
        return 'WIND';
      case CombatStance.air:
        return 'AIR';
      case CombatStance.fire:
        return 'FIRE';
      case CombatStance.water:
        return 'WATER';
    }
  }

  String get description {
    switch (this) {
      case CombatStance.wind:
        return '+50% Speed for 10s • 20s recharge';
      case CombatStance.air:
        return 'Float in mid-air for 10s • 20s recharge';
      case CombatStance.fire:
        return '+45% Damage & Glowing Red Blade for 10s';
      case CombatStance.water:
        return 'Opponent slips & falls when near • 20s recharge';
    }
  }

  Color get color {
    switch (this) {
      case CombatStance.wind:
        return const Color(0xFF4DD0E1);
      case CombatStance.air:
        return const Color(0xFFE0F7FA);
      case CombatStance.fire:
        return const Color(0xFFFF7043);
      case CombatStance.water:
        return const Color(0xFF29B6F6);
    }
  }

  double get speedMultiplier {
    switch (this) {
      case CombatStance.wind:
        return 1.22;
      case CombatStance.air:
        return 1.12;
      case CombatStance.fire:
        return 1.02;
      case CombatStance.water:
        return 1.06;
    }
  }

  double get gravityMultiplier {
    switch (this) {
      case CombatStance.wind:
        return 0.94;
      case CombatStance.air:
        return 0.72; // Floaty crane-like air hang
      case CombatStance.fire:
        return 1.04;
      case CombatStance.water:
        return 0.98;
    }
  }

  double get damageMultiplier {
    switch (this) {
      case CombatStance.wind:
        return 0.98;
      case CombatStance.air:
        return 1.04;
      case CombatStance.fire:
        return 1.22;
      case CombatStance.water:
        return 1.02;
    }
  }

  double get reachMultiplier {
    switch (this) {
      case CombatStance.wind:
        return 1.05;
      case CombatStance.air:
        return 1.10;
      case CombatStance.fire:
        return 1.08;
      case CombatStance.water:
        return 1.04;
    }
  }

  double get chiGainMultiplier {
    switch (this) {
      case CombatStance.wind:
        return 1.05;
      case CombatStance.air:
        return 1.10;
      case CombatStance.fire:
        return 1.00;
      case CombatStance.water:
        return 1.28;
    }
  }

  double get blockMitigation {
    switch (this) {
      case CombatStance.wind:
        return 0.75;
      case CombatStance.air:
        return 0.76;
      case CombatStance.fire:
        return 0.72;
      case CombatStance.water:
        return 0.90;
    }
  }

  double get parryWindowSeconds {
    switch (this) {
      case CombatStance.wind:
        return 0.24;
      case CombatStance.air:
        return 0.24;
      case CombatStance.fire:
        return 0.22;
      case CombatStance.water:
        return 0.35;
    }
  }

  CombatStance get next {
    switch (this) {
      case CombatStance.wind:
        return CombatStance.air;
      case CombatStance.air:
        return CombatStance.fire;
      case CombatStance.fire:
        return CombatStance.water;
      case CombatStance.water:
        return CombatStance.wind;
    }
  }
}

/// Dynamic mid-battle weapon evolution as the fighter lands hits and parries.
enum WeaponUpgradeTier {
  base,
  tempered,
  shadowForged,
  celestialRelic,
}

extension WeaponUpgradeTierInfo on WeaponUpgradeTier {
  int get tierNumber => index + 1;

  String get title {
    switch (this) {
      case WeaponUpgradeTier.base:
        return 'TIER I';
      case WeaponUpgradeTier.tempered:
        return 'TIER II • TEMPERED';
      case WeaponUpgradeTier.shadowForged:
        return 'TIER III • SHADOW-FORGED';
      case WeaponUpgradeTier.celestialRelic:
        return 'TIER IV • CELESTIAL';
    }
  }

  double get damageMultiplier {
    switch (this) {
      case WeaponUpgradeTier.base:
        return 1.0;
      case WeaponUpgradeTier.tempered:
        return 1.18;
      case WeaponUpgradeTier.shadowForged:
        return 1.35;
      case WeaponUpgradeTier.celestialRelic:
        return 1.55;
    }
  }

  double get reachBonus {
    switch (this) {
      case WeaponUpgradeTier.base:
        return 0.0;
      case WeaponUpgradeTier.tempered:
        return 8.0;
      case WeaponUpgradeTier.shadowForged:
        return 16.0;
      case WeaponUpgradeTier.celestialRelic:
        return 26.0;
    }
  }

  double get bladeThicknessBonus {
    switch (this) {
      case WeaponUpgradeTier.base:
        return 0.0;
      case WeaponUpgradeTier.tempered:
        return 1.0;
      case WeaponUpgradeTier.shadowForged:
        return 2.0;
      case WeaponUpgradeTier.celestialRelic:
        return 3.2;
    }
  }

  Color get glowColor {
    switch (this) {
      case WeaponUpgradeTier.base:
        return const Color(0xFFB0BEC5);
      case WeaponUpgradeTier.tempered:
        return const Color(0xFF4FC3F7);
      case WeaponUpgradeTier.shadowForged:
        return const Color(0xFFAB47BC);
      case WeaponUpgradeTier.celestialRelic:
        return const Color(0xFFFFD54F);
    }
  }

  static WeaponUpgradeTier fromMastery(double mastery) {
    if (mastery >= 100) return WeaponUpgradeTier.celestialRelic;
    if (mastery >= 65) return WeaponUpgradeTier.shadowForged;
    if (mastery >= 30) return WeaponUpgradeTier.tempered;
    return WeaponUpgradeTier.base;
  }
}
