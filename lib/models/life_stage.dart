import 'package:flutter/material.dart';

/// Represents the protagonist's physical and spiritual evolution
/// across the 50-level storyline: from a young boy to an old master.
enum LifeStage {
  boy,
  youth,
  adult,
  veteran,
  oldMaster,
}

extension LifeStageInfo on LifeStage {
  String get title {
    switch (this) {
      case LifeStage.boy:
        return 'The Young Boy';
      case LifeStage.youth:
        return 'The Restless Youth';
      case LifeStage.adult:
        return 'The Prime Warrior';
      case LifeStage.veteran:
        return 'The Scarred Veteran';
      case LifeStage.oldMaster:
        return 'The Old Master';
    }
  }

  String get actName {
    switch (this) {
      case LifeStage.boy:
        return 'Act I: Orphan\'s Spark';
      case LifeStage.youth:
        return 'Act II: Trials of the Mist';
      case LifeStage.adult:
        return 'Act III: The Shadow Blade';
      case LifeStage.veteran:
        return 'Act IV: Weight of the Crown';
      case LifeStage.oldMaster:
        return 'Act V: Twilight of the Legend';
    }
  }

  String get ageRange {
    switch (this) {
      case LifeStage.boy:
        return 'Age 11 – 14';
      case LifeStage.youth:
        return 'Age 17 – 21';
      case LifeStage.adult:
        return 'Age 28 – 36';
      case LifeStage.veteran:
        return 'Age 46 – 55';
      case LifeStage.oldMaster:
        return 'Age 68 – 75';
    }
  }

  String get weaponName {
    switch (this) {
      case LifeStage.boy:
        return 'Wooden Bo Staff';
      case LifeStage.youth:
        return 'Twin Mist Daggers';
      case LifeStage.adult:
        return 'Obsidian Katana';
      case LifeStage.veteran:
        return 'Heavy Odachi';
      case LifeStage.oldMaster:
        return 'Ancestral Chi Cane';
    }
  }

  String get storySummary {
    switch (this) {
      case LifeStage.boy:
        return 'After his village burns, young Kael trains in the Bamboo Dojo with nothing but a wooden staff and unyielding grit.';
      case LifeStage.youth:
        return 'Now a swift teenager, Kael ventures into the Mist Mountains to hunt the mercenaries who shattered his home.';
      case LifeStage.adult:
        return 'At peak strength, Kael masters the forbidden Shadow Arts, becoming a feared warrior against the Crimson Shogunate.';
      case LifeStage.veteran:
        return 'Years of war leave scars and silver hair. Kael fights not for vengeance, but to protect the peace he bled to build.';
      case LifeStage.oldMaster:
        return 'Grey-bearded and serene, the Old Master faces his final ten trials—culminating in a duel against his own Shadow.';
    }
  }

  /// Height scale for the 2D silhouette fighter.
  double get heightScale {
    switch (this) {
      case LifeStage.boy:
        return 0.78;
      case LifeStage.youth:
        return 0.92;
      case LifeStage.adult:
        return 1.04;
      case LifeStage.veteran:
        return 1.02;
      case LifeStage.oldMaster:
        return 0.94;
    }
  }

  /// Shoulder/torso width scale.
  double get bulkScale {
    switch (this) {
      case LifeStage.boy:
        return 0.78;
      case LifeStage.youth:
        return 0.90;
      case LifeStage.adult:
        return 1.10;
      case LifeStage.veteran:
        return 1.14;
      case LifeStage.oldMaster:
        return 0.88;
    }
  }

  /// Movement speed multiplier (boy & youth are nimble, old master is measured).
  double get speedMultiplier {
    switch (this) {
      case LifeStage.boy:
        return 1.14;
      case LifeStage.youth:
        return 1.20;
      case LifeStage.adult:
        return 1.08;
      case LifeStage.veteran:
        return 0.96;
      case LifeStage.oldMaster:
        return 0.92;
    }
  }

  /// Base attack damage multiplier (grows with experience and mastery).
  double get powerMultiplier {
    switch (this) {
      case LifeStage.boy:
        return 0.90;
      case LifeStage.youth:
        return 1.02;
      case LifeStage.adult:
        return 1.18;
      case LifeStage.veteran:
        return 1.28;
      case LifeStage.oldMaster:
        return 1.42;
    }
  }

  /// Chi / Shadow Surge charge rate multiplier.
  double get chiRateMultiplier {
    switch (this) {
      case LifeStage.boy:
        return 0.90;
      case LifeStage.youth:
        return 1.00;
      case LifeStage.adult:
        return 1.15;
      case LifeStage.veteran:
        return 1.25;
      case LifeStage.oldMaster:
        return 1.45;
    }
  }

  Color get accentColor {
    switch (this) {
      case LifeStage.boy:
        return const Color(0xFF4FC3F7);
      case LifeStage.youth:
        return const Color(0xFF26A69A);
      case LifeStage.adult:
        return const Color(0xFFFF7043);
      case LifeStage.veteran:
        return const Color(0xFFEF5350);
      case LifeStage.oldMaster:
        return const Color(0xFFFFD54F);
    }
  }

  List<Color> get skyGradient {
    switch (this) {
      case LifeStage.boy:
        return const [Color(0xFF1A2A3A), Color(0xFF4B79A1), Color(0xFFD7E8BA)];
      case LifeStage.youth:
        return const [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)];
      case LifeStage.adult:
        return const [Color(0xFF2B0A0A), Color(0xFF7B1E1E), Color(0xFFE65100)];
      case LifeStage.veteran:
        return const [Color(0xFF1A1423), Color(0xFF3D314A), Color(0xFF96705B)];
      case LifeStage.oldMaster:
        return const [Color(0xFF0D0B14), Color(0xFF2C1E4A), Color(0xFFF9A825)];
    }
  }

  static LifeStage fromLevel(int level) {
    if (level <= 10) return LifeStage.boy;
    if (level <= 20) return LifeStage.youth;
    if (level <= 30) return LifeStage.adult;
    if (level <= 40) return LifeStage.veteran;
    return LifeStage.oldMaster;
  }
}
