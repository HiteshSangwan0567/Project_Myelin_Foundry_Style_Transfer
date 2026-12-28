import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../../services/progress_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.repository});

  final ProgressRepository repository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Color _badgeColor(AuthProviderType type) {
    switch (type) {
      case AuthProviderType.guest:
        return Colors.white70;
      case AuthProviderType.googlePlay:
        return const Color(0xFF66BB6A);
      case AuthProviderType.apple:
        return const Color(0xFF90CAF9);
    }
  }

  IconData _badgeIcon(AuthProviderType type) {
    switch (type) {
      case AuthProviderType.guest:
        return Icons.person_outline_rounded;
      case AuthProviderType.googlePlay:
        return Icons.sports_esports_rounded;
      case AuthProviderType.apple:
        return Icons.apple_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141824),
        foregroundColor: Colors.white,
        title: const Text(
          'Player Profiles & Account Linking',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.repository,
        builder: (context, _) {
          final active = widget.repository.activeProfile;
          final profiles = widget.repository.profiles;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Left: Active Profile & Account Linking (Google Play / Apple)
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B28),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _badgeColor(active.authProvider)
                            .withValues(alpha: 0.6),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: _badgeColor(active.authProvider)
                                  .withValues(alpha: 0.2),
                              child: Icon(
                                _badgeIcon(active.authProvider),
                                color: _badgeColor(active.authProvider),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    active.displayName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    '${active.authProvider.badgeText} • ${active.progress.currentTier.name}',
                                    style: TextStyle(
                                      color: _badgeColor(active.authProvider),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Level ${active.progress.highestUnlockedLevel}/50 • ★ ${active.progress.totalStars}/150 • Score ${active.progress.totalScore}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'LINK PROFILE TO SAVE ACROSS DEVICES:',
                          style: TextStyle(
                            color: Color(0xFFFFD54F),
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (active.isGuest) ...[
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(42),
                            ),
                            onPressed: () async {
                              final res = await widget.repository
                                  .linkActiveProfile(AuthProviderType.googlePlay);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(res.message)),
                              );
                            },
                            icon: const Icon(Icons.sports_esports_rounded),
                            label: const Text('Link with Google Play Games'),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              minimumSize: const Size.fromHeight(42),
                            ),
                            onPressed: () async {
                              final res = await widget.repository
                                  .linkActiveProfile(AuthProviderType.apple);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(res.message)),
                              );
                            },
                            icon: const Icon(Icons.apple_rounded),
                            label: const Text('Link with Apple ID'),
                          ),
                        ] else
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.greenAccent),
                            ),
                            child: Text(
                              'Linked via ${active.authProvider.label}${active.linkedEmail != null ? ' (${active.linkedEmail})' : ''}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _nameController,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'New Guest Name (optional)',
                                  hintStyle: TextStyle(color: Colors.white38),
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () async {
                                await widget.repository.createGuestProfile(
                                  customName: _nameController.text,
                                );
                                _nameController.clear();
                              },
                              child: const Text('+ GUEST'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Right: Switch Between Profiles
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ALL PROFILES (${profiles.length})',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          itemCount: profiles.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final p = profiles[index];
                            final isCurrent = p.id == active.id;
                            return Material(
                              color: isCurrent
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFF141824),
                              borderRadius: BorderRadius.circular(12),
                              child: ListTile(
                                onTap: () =>
                                    widget.repository.switchProfile(p.id),
                                leading: Icon(
                                  _badgeIcon(p.authProvider),
                                  color: _badgeColor(p.authProvider),
                                ),
                                title: Text(
                                  p.displayName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${p.authProvider.label} • Lv ${p.progress.highestUnlockedLevel} • ★ ${p.progress.totalStars}',
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 11.5,
                                  ),
                                ),
                                trailing: isCurrent
                                    ? const Chip(
                                        label: Text(
                                          'ACTIVE',
                                          style: TextStyle(fontSize: 10),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.login_rounded,
                                        color: Colors.white54,
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
