import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/shadow_fighter_game.dart';
import '../models/level_data.dart';
import '../models/life_stage.dart';
import '../models/player_progress.dart';
import '../models/player_tier.dart';
import '../models/store_item.dart';
import '../models/user_profile.dart';
import 'account_link_service.dart';

class LevelCompletionSummary {
  const LevelCompletionSummary({
    required this.scoreEarned,
    required this.starsEarned,
    required this.isNewHighScore,
    required this.previousTier,
    required this.newTier,
    required this.promoted,
  });

  final int scoreEarned;
  final int starsEarned;
  final bool isNewHighScore;
  final PlayerTier previousTier;
  final PlayerTier newTier;
  final bool promoted;
}

class ProgressRepository extends ChangeNotifier {
  ProgressRepository({AccountLinkService? accountLinkService})
      : _accountLinkService = accountLinkService ?? LocalAccountLinkService();

  static const _keyProfiles = 'sc_profiles_v2';
  static const _keyActiveProfileId = 'sc_active_profile_id';
  static const _keyTelemetry = 'sc_telemetry_events';

  final AccountLinkService _accountLinkService;

  final List<UserProfile> _profiles = [];
  String _activeProfileId = '';
  final List<BattleTelemetryEvent> _telemetry = [];

  List<UserProfile> get profiles => List.unmodifiable(_profiles);
  List<BattleTelemetryEvent> get telemetryEvents => List.unmodifiable(_telemetry);

  UserProfile get activeProfile {
    if (_profiles.isEmpty) {
      return UserProfile(
        id: 'guest_1',
        displayName: 'Guest #1001',
        authProvider: AuthProviderType.guest,
        progress: PlayerProgress.initial(),
        createdAtIso: DateTime.now().toIso8601String(),
      );
    }
    return _profiles.firstWhere(
      (p) => p.id == _activeProfileId,
      orElse: () => _profiles.first,
    );
  }

  PlayerProgress get progress => activeProfile.progress;

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawProfiles = prefs.getString(_keyProfiles);
    _profiles.clear();

    if (rawProfiles != null && rawProfiles.isNotEmpty) {
      final list = jsonDecode(rawProfiles) as List<dynamic>;
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          _profiles.add(_profileFromJson(item));
        }
      }
    }

    if (_profiles.isEmpty) {
      _profiles.add(
        UserProfile(
          id: 'guest_1',
          displayName: 'Guest #1001',
          authProvider: AuthProviderType.guest,
          progress: PlayerProgress.initial(),
          createdAtIso: DateTime.now().toIso8601String(),
        ),
      );
    }

    _activeProfileId =
        prefs.getString(_keyActiveProfileId) ?? _profiles.first.id;
    if (!_profiles.any((p) => p.id == _activeProfileId)) {
      _activeProfileId = _profiles.first.id;
    }

    final rawTelemetry = prefs.getString(_keyTelemetry);
    _telemetry.clear();
    if (rawTelemetry != null && rawTelemetry.isNotEmpty) {
      final list = jsonDecode(rawTelemetry) as List<dynamic>;
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          _telemetry.add(_telemetryFromJson(item));
        }
      }
    }

    _syncFreeTierUnlocks();
    _loaded = true;
    notifyListeners();
  }

  Future<UserProfile> createGuestProfile({String? customName}) async {
    final num = 1000 + _profiles.length + math.Random().nextInt(899);
    final profile = UserProfile(
      id: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      displayName: (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : 'Guest #$num',
      authProvider: AuthProviderType.guest,
      progress: PlayerProgress.initial(),
      createdAtIso: DateTime.now().toIso8601String(),
    );
    _profiles.add(profile);
    _activeProfileId = profile.id;
    await _save();
    notifyListeners();
    return profile;
  }

  Future<void> switchProfile(String profileId) async {
    if (!_profiles.any((p) => p.id == profileId)) return;
    _activeProfileId = profileId;
    _syncFreeTierUnlocks();
    await _save();
    notifyListeners();
  }

  Future<AccountLinkResult> linkActiveProfile(AuthProviderType provider) async {
    final current = activeProfile;
    final res = provider == AuthProviderType.googlePlay
        ? await _accountLinkService.linkGooglePlay(
            currentName: current.displayName,
          )
        : await _accountLinkService.linkApple(
            currentName: current.displayName,
          );

    if (res.success) {
      _replaceActiveProfile(
        current.copyWith(
          authProvider: res.provider,
          displayName: res.displayName,
          linkedEmail: res.linkedEmail,
        ),
      );
      await _save();
      notifyListeners();
    }
    return res;
  }

  int calculateScore(LevelData level, BattleResult result, PlayerTier tier) {
    if (!result.victory) return 0;
    final base = 600 + level.levelNumber * 45;
    final hpBonus = (result.remainingHpRatio * 500).round();
    final speedBonus = ((60 - result.elapsedSeconds).clamp(0, 60) * 12).round();
    final comboBonus = result.maxCombo * 40;
    final bossBonus = level.isBoss ? 300 : 0;
    final raw = base + hpBonus + speedBonus + comboBonus + bossBonus;
    return (raw * tier.scoreMultiplier).round();
  }

  int calculateStars(LevelData level, int score, double remainingHpRatio) {
    if (score <= 0) return 0;
    if (score >= level.targetScore3Star || remainingHpRatio >= 0.78) return 3;
    if (score >= (level.targetScore3Star * 0.62).round()) return 2;
    return 1;
  }

  Future<LevelCompletionSummary> recordBattleResult({
    required LevelData level,
    required BattleResult result,
    String selectedPower = 'WIND',
    int weaponTierReached = 1,
  }) async {
    final current = activeProfile;
    final previousTier = current.progress.currentTier;

    final score =
        result.victory ? calculateScore(level, result, previousTier) : 0;
    final stars = result.victory
        ? calculateStars(level, score, result.remainingHpRatio)
        : 0;

    // Log telemetry event for owner dashboard
    _telemetry.add(
      BattleTelemetryEvent(
        profileId: current.id,
        authProvider: current.authProvider.label,
        levelNumber: level.levelNumber,
        stageName: level.stage.title,
        selectedPower: selectedPower,
        victory: result.victory,
        scoreEarned: score,
        starsEarned: stars,
        durationSeconds: result.elapsedSeconds,
        maxCombo: result.maxCombo,
        weaponTierReached: weaponTierReached,
        timestampIso: DateTime.now().toIso8601String(),
      ),
    );
    if (_telemetry.length > 250) {
      _telemetry.removeAt(0);
    }

    if (!result.victory) {
      await _save();
      return LevelCompletionSummary(
        scoreEarned: 0,
        starsEarned: 0,
        isNewHighScore: false,
        previousTier: previousTier,
        newTier: previousTier,
        promoted: false,
      );
    }

    final existing = current.progress.levelRecords[level.levelNumber];
    final isNewHigh = existing == null || score > existing.highScore;

    final updatedRecords =
        Map<int, LevelRecord>.from(current.progress.levelRecords);
    updatedRecords[level.levelNumber] = LevelRecord(
      highScore: math.max(existing?.highScore ?? 0, score),
      stars: math.max(existing?.stars ?? 0, stars),
      completed: true,
    );

    final nextLevel = (level.levelNumber + 1).clamp(1, 50);
    final newHighest =
        math.max(current.progress.highestUnlockedLevel, nextLevel).clamp(1, 50);

    final xpGain = existing == null ? score : (score * 0.35).round();
    final newTotalScore = current.progress.totalScore + xpGain;

    _replaceActiveProfile(
      current.copyWith(
        progress: current.progress.copyWith(
          highestUnlockedLevel: newHighest,
          totalScore: newTotalScore,
          levelRecords: updatedRecords,
        ),
      ),
    );
    _syncFreeTierUnlocks();

    final newTier = activeProfile.progress.currentTier;
    await _save();
    notifyListeners();

    return LevelCompletionSummary(
      scoreEarned: score,
      starsEarned: stars,
      isNewHighScore: isNewHigh,
      previousTier: previousTier,
      newTier: newTier,
      promoted: newTier.index > previousTier.index,
    );
  }

  void _replaceActiveProfile(UserProfile updated) {
    final idx = _profiles.indexWhere((p) => p.id == updated.id);
    if (idx >= 0) {
      _profiles[idx] = updated;
    } else {
      _profiles.add(updated);
      _activeProfileId = updated.id;
    }
  }

  void _syncFreeTierUnlocks() {
    if (_profiles.isEmpty) return;
    final current = activeProfile;
    final tierIndex = current.progress.currentTier.index;
    final unlocked = Set<String>.from(current.progress.unlockedItemIds);
    for (final item in StoreItem.catalog) {
      if (item.isFreeForAll && tierIndex >= item.requiredTierIndex) {
        unlocked.add(item.id);
      }
    }
    _replaceActiveProfile(
      current.copyWith(
        progress: current.progress.copyWith(unlockedItemIds: unlocked),
      ),
    );
  }

  Future<void> equipAura(String itemId) async {
    final current = activeProfile;
    if (!current.progress.unlockedItemIds.contains(itemId)) return;
    _replaceActiveProfile(
      current.copyWith(
        progress: current.progress.copyWith(equippedAuraId: itemId),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> resetProgress() async {
    final current = activeProfile;
    _replaceActiveProfile(
      current.copyWith(progress: PlayerProgress.initial()),
    );
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyActiveProfileId, _activeProfileId);
    await prefs.setString(
      _keyProfiles,
      jsonEncode(_profiles.map(_profileToJson).toList()),
    );
    await prefs.setString(
      _keyTelemetry,
      jsonEncode(_telemetry.map((e) => e.toJson()).toList()),
    );
  }

  Map<String, dynamic> _profileToJson(UserProfile p) {
    final encodedRecords = <String, dynamic>{};
    for (final entry in p.progress.levelRecords.entries) {
      encodedRecords[entry.key.toString()] = entry.value.toJson();
    }
    return {
      'id': p.id,
      'displayName': p.displayName,
      'authProvider': p.authProvider.name,
      'linkedEmail': p.linkedEmail,
      'createdAtIso': p.createdAtIso,
      'highestUnlockedLevel': p.progress.highestUnlockedLevel,
      'totalScore': p.progress.totalScore,
      'equippedAuraId': p.progress.equippedAuraId,
      'unlockedItemIds': p.progress.unlockedItemIds.toList(),
      'levelRecords': encodedRecords,
    };
  }

  UserProfile _profileFromJson(Map<String, dynamic> json) {
    final providerName = (json['authProvider'] as String?) ?? 'guest';
    final provider = AuthProviderType.values.firstWhere(
      (e) => e.name == providerName,
      orElse: () => AuthProviderType.guest,
    );

    final records = <int, LevelRecord>{};
    final rawRecords = json['levelRecords'];
    if (rawRecords is Map<String, dynamic>) {
      for (final entry in rawRecords.entries) {
        final lvl = int.tryParse(entry.key);
        if (lvl != null && entry.value is Map<String, dynamic>) {
          records[lvl] =
              LevelRecord.fromJson(entry.value as Map<String, dynamic>);
        }
      }
    }

    final unlocked = (json['unlockedItemIds'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
        {'aura_default'};

    return UserProfile(
      id: (json['id'] as String?) ?? 'guest_1',
      displayName: (json['displayName'] as String?) ?? 'Guest #1001',
      authProvider: provider,
      linkedEmail: json['linkedEmail'] as String?,
      createdAtIso:
          (json['createdAtIso'] as String?) ?? DateTime.now().toIso8601String(),
      progress: PlayerProgress(
        highestUnlockedLevel:
            ((json['highestUnlockedLevel'] as num?)?.toInt() ?? 1).clamp(1, 50),
        totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
        levelRecords: records,
        equippedAuraId:
            (json['equippedAuraId'] as String?) ?? 'aura_default',
        unlockedItemIds: unlocked,
      ),
    );
  }

  BattleTelemetryEvent _telemetryFromJson(Map<String, dynamic> json) {
    return BattleTelemetryEvent(
      profileId: (json['profileId'] as String?) ?? '',
      authProvider: (json['authProvider'] as String?) ?? 'Guest',
      levelNumber: (json['levelNumber'] as num?)?.toInt() ?? 1,
      stageName: (json['stageName'] as String?) ?? '',
      selectedPower: (json['selectedPower'] as String?) ?? 'WIND',
      victory: (json['victory'] as bool?) ?? false,
      scoreEarned: (json['scoreEarned'] as num?)?.toInt() ?? 0,
      starsEarned: (json['starsEarned'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['durationSeconds'] as num?)?.toDouble() ?? 0.0,
      maxCombo: (json['maxCombo'] as num?)?.toInt() ?? 0,
      weaponTierReached: (json['weaponTierReached'] as num?)?.toInt() ?? 1,
      timestampIso: (json['timestampIso'] as String?) ?? '',
    );
  }
}
