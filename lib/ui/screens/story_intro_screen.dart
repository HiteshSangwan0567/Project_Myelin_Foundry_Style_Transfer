import 'package:flutter/material.dart';
import '../../models/combat_stance.dart';
import '../../models/level_data.dart';
import '../../models/life_stage.dart';
import '../../models/store_item.dart';
import '../../services/progress_repository.dart';
import '../widgets/silhouette_preview.dart';
import 'battle_screen.dart';

class StoryIntroScreen extends StatefulWidget {
  const StoryIntroScreen({
    super.key,
    required this.levelData,
    required this.repository,
  });

  final LevelData levelData;
  final ProgressRepository repository;

  @override
  State<StoryIntroScreen> createState() => _StoryIntroScreenState();
}

class _StoryIntroScreenState extends State<StoryIntroScreen> {
  CombatStance _selectedPower = CombatStance.wind;

  IconData _iconFor(CombatStance power) {
    switch (power) {
      case CombatStance.wind:
        return Icons.air_rounded;
      case CombatStance.air:
        return Icons.cloud_queue_rounded;
      case CombatStance.fire:
        return Icons.local_fire_department_rounded;
      case CombatStance.water:
        return Icons.water_drop_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stage = widget.levelData.stage;
    final dialogue = widget.levelData.introDialogue ??
        '${stage.title} (${stage.ageRange}) faces ${widget.levelData.enemyName} in "${widget.levelData.title}".';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: stage.skyGradient,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              children: [
                SilhouettePreview(
                  stage: stage,
                  auraColor: _selectedPower.color,
                  size: 130,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LEVEL ${widget.levelData.levelNumber} • ${stage.actName.toUpperCase()}',
                        style: TextStyle(
                          color: stage.accentColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.levelData.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Opponent: ${widget.levelData.enemyName} (${widget.levelData.enemyTitle}) • HP ${widget.levelData.enemyMaxHp} • STR ${widget.levelData.enemyDamage}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          dialogue,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            height: 1.35,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'CHOOSE YOUR ELEMENTAL POWER (20s RECHARGE):',
                        style: TextStyle(
                          color: Color(0xFFFFD54F),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: CombatStance.values.map((power) {
                          final selected = _selectedPower == power;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () =>
                                    setState(() => _selectedPower = power),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 120),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? power.color.withValues(alpha: 0.25)
                                        : Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: selected
                                          ? power.color
                                          : Colors.white24,
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        _iconFor(power),
                                        color: power.color,
                                        size: 18,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        power.label,
                                        style: TextStyle(
                                          color: selected
                                              ? Colors.white
                                              : Colors.white70,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                      Text(
                                        power.description,
                                        maxLines: 2,
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white60,
                                          fontSize: 8.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('BACK'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedPower.color,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 12,
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => BattleScreen(
                                    levelData: widget.levelData,
                                    repository: widget.repository,
                                    selectedPower: _selectedPower,
                                  ),
                                ),
                              );
                            },
                            icon: Icon(_iconFor(_selectedPower)),
                            label: Text(
                              'ENTER DUEL (${_selectedPower.label})',
                              style: const TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
