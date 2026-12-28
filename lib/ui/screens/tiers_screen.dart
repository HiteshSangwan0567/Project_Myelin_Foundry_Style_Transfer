import 'package:flutter/material.dart';
import '../../models/player_tier.dart';
import '../../services/progress_repository.dart';

class TiersScreen extends StatelessWidget {
  const TiersScreen({super.key, required this.repository});

  final ProgressRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141824),
        foregroundColor: Colors.white,
        title: const Text(
          'Player Tier Promotion',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListenableBuilder(
        listenable: repository,
        builder: (context, _) {
          final progress = repository.progress;
          final currentTier = progress.currentTier;
          final nextTier = currentTier.nextTier;
          final ratio = nextTier == null
              ? 1.0
              : ((progress.totalScore - currentTier.minScore) /
                      (nextTier.minScore - currentTier.minScore))
                  .clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B28),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: currentTier.badgeColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.military_tech,
                            color: currentTier.badgeColor,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Current Tier: ${currentTier.name}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            'Total Score: ${progress.totalScore}',
                            style: const TextStyle(
                              color: Color(0xFFFFD54F),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(currentTier.badgeColor),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        nextTier == null
                            ? 'Maximum Eternal Legend tier achieved!'
                            : '${nextTier.minScore - progress.totalScore} score needed for ${nextTier.name}',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: PlayerTier.allTiers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final tier = PlayerTier.allTiers[index];
                      final unlocked = currentTier.index >= tier.index;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: unlocked
                              ? const Color(0xFF1A2232)
                              : const Color(0xFF12151E),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: unlocked
                                ? tier.badgeColor.withValues(alpha: 0.7)
                                : Colors.white12,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor:
                                  tier.badgeColor.withValues(alpha: 0.2),
                              child: Text(
                                '${tier.index + 1}',
                                style: TextStyle(
                                  color: tier.badgeColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tier.name,
                                    style: TextStyle(
                                      color: unlocked
                                          ? Colors.white
                                          : Colors.white54,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    tier.perkDescription,
                                    style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${tier.minScore} XP',
                              style: TextStyle(
                                color: unlocked
                                    ? tier.badgeColor
                                    : Colors.white38,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
