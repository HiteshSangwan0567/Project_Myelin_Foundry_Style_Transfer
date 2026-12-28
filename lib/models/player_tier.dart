import 'package:flutter/material.dart';

/// Player Tier Promotion system driven by total score / XP earned across levels.
class PlayerTier {
  const PlayerTier({
    required this.index,
    required this.name,
    required this.minScore,
    required this.badgeColor,
    required this.perkDescription,
    required this.bonusHp,
    required this.bonusDamagePct,
    required this.scoreMultiplier,
  });

  final int index;
  final String name;
  final int minScore;
  final Color badgeColor;
  final String perkDescription;
  final int bonusHp;
  final double bonusDamagePct;
  final double scoreMultiplier;

  static const List<PlayerTier> allTiers = [
    PlayerTier(
      index: 0,
      name: 'Dojo Initiate',
      minScore: 0,
      badgeColor: Color(0xFF90A4AE),
      perkDescription: 'Base stance. Begin your path in the shadows.',
      bonusHp: 0,
      bonusDamagePct: 0.0,
      scoreMultiplier: 1.0,
    ),
    PlayerTier(
      index: 1,
      name: 'Bamboo Apprentice',
      minScore: 4500,
      badgeColor: Color(0xFF66BB6A),
      perkDescription: '+15 Max HP • +5% Attack • 1.05x Score',
      bonusHp: 15,
      bonusDamagePct: 0.05,
      scoreMultiplier: 1.05,
    ),
    PlayerTier(
      index: 2,
      name: 'Mist Disciple',
      minScore: 15000,
      badgeColor: Color(0xFF29B6F6),
      perkDescription: '+30 Max HP • +10% Attack • 1.12x Score',
      bonusHp: 30,
      bonusDamagePct: 0.10,
      scoreMultiplier: 1.12,
    ),
    PlayerTier(
      index: 3,
      name: 'Shadow Blade',
      minScore: 35000,
      badgeColor: Color(0xFFAB47BC),
      perkDescription: '+50 Max HP • +16% Attack • 1.20x Score',
      bonusHp: 50,
      bonusDamagePct: 0.16,
      scoreMultiplier: 1.20,
    ),
    PlayerTier(
      index: 4,
      name: 'Crimson Master',
      minScore: 65000,
      badgeColor: Color(0xFFEF5350),
      perkDescription: '+75 Max HP • +22% Attack • 1.30x Score',
      bonusHp: 75,
      bonusDamagePct: 0.22,
      scoreMultiplier: 1.30,
    ),
    PlayerTier(
      index: 5,
      name: 'Grandmaster',
      minScore: 105000,
      badgeColor: Color(0xFFFFA726),
      perkDescription: '+105 Max HP • +30% Attack • 1.45x Score',
      bonusHp: 105,
      bonusDamagePct: 0.30,
      scoreMultiplier: 1.45,
    ),
    PlayerTier(
      index: 6,
      name: 'Eternal Legend',
      minScore: 160000,
      badgeColor: Color(0xFFFFD54F),
      perkDescription: '+140 Max HP • +40% Attack • 1.65x Score',
      bonusHp: 140,
      bonusDamagePct: 0.40,
      scoreMultiplier: 1.65,
    ),
  ];

  static PlayerTier fromTotalScore(int totalScore) {
    PlayerTier current = allTiers.first;
    for (final tier in allTiers) {
      if (totalScore >= tier.minScore) {
        current = tier;
      }
    }
    return current;
  }

  PlayerTier? get nextTier {
    if (index + 1 >= allTiers.length) return null;
    return allTiers[index + 1];
  }
}
