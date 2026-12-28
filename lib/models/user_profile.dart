import 'player_progress.dart';

enum AuthProviderType {
  guest,
  googlePlay,
  apple,
}

extension AuthProviderTypeInfo on AuthProviderType {
  String get label {
    switch (this) {
      case AuthProviderType.guest:
        return 'Guest';
      case AuthProviderType.googlePlay:
        return 'Google Play';
      case AuthProviderType.apple:
        return 'Apple';
    }
  }

  String get badgeText {
    switch (this) {
      case AuthProviderType.guest:
        return 'GUEST';
      case AuthProviderType.googlePlay:
        return 'GOOGLE PLAY';
      case AuthProviderType.apple:
        return 'APPLE ID';
    }
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.authProvider,
    required this.progress,
    this.linkedEmail,
    required this.createdAtIso,
  });

  final String id;
  final String displayName;
  final AuthProviderType authProvider;
  final PlayerProgress progress;
  final String? linkedEmail;
  final String createdAtIso;

  bool get isGuest => authProvider == AuthProviderType.guest;

  UserProfile copyWith({
    String? displayName,
    AuthProviderType? authProvider,
    PlayerProgress? progress,
    String? linkedEmail,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      authProvider: authProvider ?? this.authProvider,
      progress: progress ?? this.progress,
      linkedEmail: linkedEmail ?? this.linkedEmail,
      createdAtIso: createdAtIso,
    );
  }
}

class BattleTelemetryEvent {
  const BattleTelemetryEvent({
    required this.profileId,
    required this.authProvider,
    required this.levelNumber,
    required this.stageName,
    required this.selectedPower,
    required this.victory,
    required this.scoreEarned,
    required this.starsEarned,
    required this.durationSeconds,
    required this.maxCombo,
    required this.weaponTierReached,
    required this.timestampIso,
  });

  final String profileId;
  final String authProvider;
  final int levelNumber;
  final String stageName;
  final String selectedPower;
  final bool victory;
  final int scoreEarned;
  final int starsEarned;
  final double durationSeconds;
  final int maxCombo;
  final int weaponTierReached;
  final String timestampIso;

  Map<String, dynamic> toJson() => {
        'profileId': profileId,
        'authProvider': authProvider,
        'levelNumber': levelNumber,
        'stageName': stageName,
        'selectedPower': selectedPower,
        'victory': victory,
        'scoreEarned': scoreEarned,
        'starsEarned': starsEarned,
        'durationSeconds': durationSeconds,
        'maxCombo': maxCombo,
        'weaponTierReached': weaponTierReached,
        'timestampIso': timestampIso,
      };
}
