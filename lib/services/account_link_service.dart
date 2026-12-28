import '../models/user_profile.dart';

class AccountLinkResult {
  const AccountLinkResult({
    required this.success,
    required this.provider,
    required this.displayName,
    this.linkedEmail,
    required this.message,
  });

  final bool success;
  final AuthProviderType provider;
  final String displayName;
  final String? linkedEmail;
  final String message;
}

/// Abstract account linking service for Google Play Games & Sign in with Apple.
/// In production, swap [LocalAccountLinkService] with native
/// `games_services` / `sign_in_with_apple` / `firebase_auth` adapters.
abstract class AccountLinkService {
  Future<AccountLinkResult> linkGooglePlay({required String currentName});
  Future<AccountLinkResult> linkApple({required String currentName});
}

class LocalAccountLinkService implements AccountLinkService {
  @override
  Future<AccountLinkResult> linkGooglePlay({required String currentName}) async {
    return AccountLinkResult(
      success: true,
      provider: AuthProviderType.googlePlay,
      displayName: currentName.startsWith('Guest') ? 'PlayWarrior' : currentName,
      linkedEmail: 'player@playgames.local',
      message: 'Linked to Google Play Games! Progress preserved.',
    );
  }

  @override
  Future<AccountLinkResult> linkApple({required String currentName}) async {
    return AccountLinkResult(
      success: true,
      provider: AuthProviderType.apple,
      displayName: currentName.startsWith('Guest') ? 'ShadowApple' : currentName,
      linkedEmail: 'player@privaterelay.appleid.local',
      message: 'Linked to Apple ID! Progress preserved.',
    );
  }
}
