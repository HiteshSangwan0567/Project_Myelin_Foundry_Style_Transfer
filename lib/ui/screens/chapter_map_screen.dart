import 'package:flutter/material.dart';
import '../../models/level_data.dart';
import '../../models/life_stage.dart';
import '../../services/progress_repository.dart';
import 'story_intro_screen.dart';

class ChapterMapScreen extends StatelessWidget {
  const ChapterMapScreen({super.key, required this.repository});

  final ProgressRepository repository;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: LifeStage.values.length,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0F17),
        appBar: AppBar(
          backgroundColor: const Color(0xFF141824),
          foregroundColor: Colors.white,
          title: const Text(
            '50 Trials — Life Journey',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: const Color(0xFFFFD54F),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: LifeStage.values
                .map(
                  (s) => Tab(
                    text: '${s.actName} (${s.ageRange})',
                  ),
                )
                .toList(),
          ),
        ),
        body: ListenableBuilder(
          listenable: repository,
          builder: (context, _) {
            final progress = repository.progress;
            return TabBarView(
              children: LifeStage.values.map((stage) {
                final stageLevels = LevelData.allLevels
                    .where((l) => l.stage == stage)
                    .toList();

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: stage.accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: stage.accentColor.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          '${stage.title} (${stage.ageRange}) — ${stage.storySummary}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.25,
                          ),
                          itemCount: stageLevels.length,
                          itemBuilder: (context, index) {
                            final level = stageLevels[index];
                            final unlocked =
                                level.levelNumber <= progress.highestUnlockedLevel;
                            final record =
                                progress.levelRecords[level.levelNumber];
                            final stars = record?.stars ?? 0;

                            return Material(
                              color: unlocked
                                  ? (level.isBoss
                                      ? const Color(0xFF2B1216)
                                      : const Color(0xFF1A2030))
                                  : const Color(0xFF12141C),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: unlocked
                                    ? () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => StoryIntroScreen(
                                              levelData: level,
                                              repository: repository,
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: unlocked
                                          ? (level.isBoss
                                              ? const Color(0xFFEF5350)
                                              : stage.accentColor
                                                  .withValues(alpha: 0.5))
                                          : Colors.white12,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Lv ${level.levelNumber}',
                                            style: TextStyle(
                                              color: unlocked
                                                  ? Colors.white
                                                  : Colors.white38,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13,
                                            ),
                                          ),
                                          if (level.isBoss) ...[
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.whatshot,
                                              color: Color(0xFFEF5350),
                                              size: 14,
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        level.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: unlocked
                                              ? Colors.white70
                                              : Colors.white24,
                                          fontSize: 10,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      if (!unlocked)
                                        const Icon(
                                          Icons.lock_outline,
                                          color: Colors.white24,
                                          size: 15,
                                        )
                                      else
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: List.generate(
                                            3,
                                            (i) => Icon(
                                              i < stars
                                                  ? Icons.star_rounded
                                                  : Icons.star_border_rounded,
                                              color: i < stars
                                                  ? const Color(0xFFFFD54F)
                                                  : Colors.white24,
                                              size: 14,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}
