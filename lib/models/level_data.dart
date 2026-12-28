import 'package:flutter/material.dart';
import 'life_stage.dart';

enum EnemyArchetype {
  noviceMonk,
  banditScout,
  mistAssassin,
  ironBrute,
  crimsonSamurai,
  shadowDisciple,
  elderGuardian,
  finalShadow,
}

class LevelData {
  const LevelData({
    required this.levelNumber,
    required this.title,
    required this.stage,
    required this.enemyName,
    required this.enemyTitle,
    required this.archetype,
    required this.enemyMaxHp,
    required this.enemyDamage,
    required this.aiAggression,
    required this.enemyScale,
    required this.enemyColor,
    required this.isBoss,
    required this.targetScore3Star,
    this.introDialogue,
    this.outroDialogue,
  });

  final int levelNumber;
  final String title;
  final LifeStage stage;
  final String enemyName;
  final String enemyTitle;
  final EnemyArchetype archetype;
  final int enemyMaxHp;
  final int enemyDamage;
  final double aiAggression; // 0.25 .. 0.95
  final double enemyScale;
  final Color enemyColor;
  final bool isBoss;
  final int targetScore3Star;
  final String? introDialogue;
  final String? outroDialogue;

  static final List<LevelData> allLevels = _generate50Levels();

  static LevelData getLevel(int levelNumber) {
    final clamped = levelNumber.clamp(1, 50);
    return allLevels[clamped - 1];
  }

  static List<LevelData> _generate50Levels() {
    final levels = <LevelData>[];

    const boyTitles = [
      'First Footsteps',
      'Bamboo Spar',
      'Courtyard Test',
      'Lantern Watch',
      'Master\'s Trial',
      'Rainy Roof',
      'River Crossing',
      'Bandit Ambush',
      'Gatekeeper',
      'Ashes of Home',
    ];
    const youthTitles = [
      'Into the Mist',
      'Twin Fang Duel',
      'Pine Ridge',
      'Bridge of Sighs',
      'The Whispering Blade',
      'Foggy Shrine',
      'Mercenary Camp',
      'Moonlit Cliff',
      'Iron Hound',
      'Vengeance at Dawn',
    ];
    const adultTitles = [
      'Path of Shadow',
      'Crimson Vanguard',
      'Obsidian Hall',
      'Dual Shadows',
      'General Kuro',
      'Burning Pagoda',
      'Blood Moon',
      'Silent Garrison',
      'Shogun\'s Fist',
      'Fall of the Shogun',
    ];
    const veteranTitles = [
      'Silver & Scars',
      'Border Watch',
      'Rogue Ronin',
      'Frozen Pass',
      'The Iron Twin',
      'Sunken Temple',
      'Echoes of War',
      'Storm Citadel',
      'Crown\'s Warden',
      'Peacekeeper\'s Oath',
    ];
    const oldMasterTitles = [
      'Quiet Mountain',
      'Student\'s Challenge',
      'Autumn Wind',
      'Temple of Echoes',
      'The Blind Monk',
      'Starlight Spire',
      'Memory of Youth',
      'Edge of Eternity',
      'Inner Demon',
      'The Final Shadow',
    ];

    const enemyNames = [
      'Ren',
      'Taro',
      'Sora',
      'Koji',
      'Master Lin',
      'Viper',
      'Kurok',
      'Jin',
      'Goro',
      'Captain Haku',
      'Nyx',
      'Kage',
      'Riku',
      'Mantis',
      'Phantom Shin',
      'Dusk',
      'Raiden',
      'Sable',
      'Brute',
      'Commander Vex',
      'Akuma',
      'Yami',
      'Tetsuo',
      'Mirage',
      'General Kuro',
      'Blaze',
      'Kenshin',
      'Draven',
      'Titan',
      'Crimson Shogun',
      'Ash',
      'Frost',
      'Ronin Kai',
      'Glacier',
      'Iron Twin',
      'Onyx',
      'Reaper',
      'Tempest',
      'Warden',
      'Lord Takeshi',
      'Disciple Mei',
      'Young Hawk',
      'Zephyr',
      'Echo',
      'Blind Seer',
      'Astral',
      'Young Kael',
      'Timekeeper',
      'Abyss',
      'The Eternal Shadow',
    ];

    for (int i = 1; i <= 50; i++) {
      final stage = LifeStageInfo.fromLevel(i);
      final idxInAct = (i - 1) % 10;
      final isBoss = i % 5 == 0;

      String title;
      switch (stage) {
        case LifeStage.boy:
          title = boyTitles[idxInAct];
        case LifeStage.youth:
          title = youthTitles[idxInAct];
        case LifeStage.adult:
          title = adultTitles[idxInAct];
        case LifeStage.veteran:
          title = veteranTitles[idxInAct];
        case LifeStage.oldMaster:
          title = oldMasterTitles[idxInAct];
      }

      final archetype = _archetypeFor(i, isBoss);
      final hp = 260 + (i * 28) + (isBoss ? 140 : 0);
      final dmg = 8 + (i ~/ 2) + (isBoss ? 4 : 0);
      final aggression = (0.45 + (i * 0.011)).clamp(0.45, 0.96);
      final scale = archetype == EnemyArchetype.ironBrute
          ? 1.18
          : (isBoss ? 1.08 : 0.96);

      levels.add(
        LevelData(
          levelNumber: i,
          title: title,
          stage: stage,
          enemyName: enemyNames[i - 1],
          enemyTitle: isBoss
              ? (i % 10 == 0 ? 'Act Boss' : 'Mini-Boss')
              : 'Challenger',
          archetype: archetype,
          enemyMaxHp: hp,
          enemyDamage: dmg,
          aiAggression: aggression,
          enemyScale: scale,
          enemyColor: isBoss
              ? const Color(0xFFB71C1C)
              : const Color(0xFF15151E),
          isBoss: isBoss,
          targetScore3Star: 1400 + (i * 95),
          introDialogue: _introFor(i, title, stage),
          outroDialogue: _outroFor(i, stage),
        ),
      );
    }

    return levels;
  }

  static EnemyArchetype _archetypeFor(int level, bool isBoss) {
    if (level == 50) return EnemyArchetype.finalShadow;
    if (level <= 10) {
      return isBoss ? EnemyArchetype.elderGuardian : EnemyArchetype.noviceMonk;
    }
    if (level <= 20) {
      return isBoss ? EnemyArchetype.ironBrute : EnemyArchetype.mistAssassin;
    }
    if (level <= 30) {
      return isBoss
          ? EnemyArchetype.crimsonSamurai
          : EnemyArchetype.shadowDisciple;
    }
    if (level <= 40) {
      return isBoss
          ? EnemyArchetype.crimsonSamurai
          : EnemyArchetype.banditScout;
    }
    return isBoss
        ? EnemyArchetype.shadowDisciple
        : EnemyArchetype.elderGuardian;
  }

  static String? _introFor(int level, String title, LifeStage stage) {
    switch (level) {
      case 1:
        return 'Age 11 — Your village lies in embers. Pick up the wooden staff, young Kael. Every legend begins with a single stance.';
      case 10:
        return 'Age 14 — Captain Haku, the raider who burned your home, blocks the village gate. Prove your boyish resolve!';
      case 11:
        return 'Age 17 — Three years later, Kael is taller, faster, and armed with Twin Mist Daggers. The Mist Mountains await.';
      case 20:
        return 'Age 21 — Commander Vex commands the mountain mercenaries. Defeat him to uncover the Crimson Shogunate.';
      case 21:
        return 'Age 28 — In his prime, Kael wields the Obsidian Katana. The Shadow Arts now course through his veins.';
      case 30:
        return 'Age 36 — The Crimson Shogun himself stands atop the burning pagoda. Strike true, Shadow Blade!';
      case 31:
        return 'Age 46 — Ten years of peace are threatened. Scarred and greying at the temples, Kael lifts his Heavy Odachi once more.';
      case 40:
        return 'Age 55 — Lord Takeshi seeks to usurp the realm. Show him the weight of a veteran\'s oath.';
      case 41:
        return 'Age 68 — Decades have passed. With a flowing white beard and Ancestral Chi Cane, the Old Master ascends the Quiet Mountain.';
      case 50:
        return 'Age 75 — At the summit of eternity, you face your own Eternal Shadow. Complete the circle of your life.';
      default:
        if (level % 5 == 0) {
          return '${stage.actName} • A formidable guardian stands in your path.';
        }
        return null;
    }
  }

  static String? _outroFor(int level, LifeStage stage) {
    switch (level) {
      case 10:
        return 'The boy has outgrown his village. Ahead lie the Mist Mountains and a new chapter of youth.';
      case 20:
        return 'Vengeance alone is hollow. Kael steps into adulthood to master the Shadow Blade.';
      case 30:
        return 'The Shogun falls! Yet peace demands vigilance—years of duty await the Veteran.';
      case 40:
        return 'The realm is safe, and Kael retreats to the Quiet Mountain to grow old in wisdom.';
      case 50:
        return 'Your shadow bows and dissolves into golden light. From boy to Old Master, your legend is eternal.';
      default:
        return null;
    }
  }
}
