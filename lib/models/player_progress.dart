import 'player_tier.dart';

class LevelRecord {
  const LevelRecord({
    required this.highScore,
    required this.stars,
    required this.completed,
  });

  final int highScore;
  final int stars; // 0..3
  final bool completed;

  Map<String, dynamic> toJson() => {
        'highScore': highScore,
        'stars': stars,
        'completed': completed,
      };

  factory LevelRecord.fromJson(Map<String, dynamic> json) => LevelRecord(
        highScore: (json['highScore'] as num?)?.toInt() ?? 0,
        stars: (json['stars'] as num?)?.toInt() ?? 0,
        completed: (json['completed'] as bool?) ?? false,
      );
}

class PlayerProgress {
  const PlayerProgress({
    required this.highestUnlockedLevel,
    required this.totalScore,
    required this.levelRecords,
    required this.equippedAuraId,
    required this.unlockedItemIds,
  });

  final int highestUnlockedLevel;
  final int totalScore;
  final Map<int, LevelRecord> levelRecords;
  final String equippedAuraId;
  final Set<String> unlockedItemIds;

  PlayerTier get currentTier => PlayerTier.fromTotalScore(totalScore);

  int get totalStars =>
      levelRecords.values.fold<int>(0, (sum, r) => sum + r.stars);

  int get completedLevelsCount =>
      levelRecords.values.where((r) => r.completed).length;

  factory PlayerProgress.initial() => const PlayerProgress(
        highestUnlockedLevel: 1,
        totalScore: 0,
        levelRecords: {},
        equippedAuraId: 'aura_default',
        unlockedItemIds: {'aura_default'},
      );

  PlayerProgress copyWith({
    int? highestUnlockedLevel,
    int? totalScore,
    Map<int, LevelRecord>? levelRecords,
    String? equippedAuraId,
    Set<String>? unlockedItemIds,
  }) {
    return PlayerProgress(
      highestUnlockedLevel: highestUnlockedLevel ?? this.highestUnlockedLevel,
      totalScore: totalScore ?? this.totalScore,
      levelRecords: levelRecords ?? this.levelRecords,
      equippedAuraId: equippedAuraId ?? this.equippedAuraId,
      unlockedItemIds: unlockedItemIds ?? this.unlockedItemIds,
    );
  }
}
