import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../game/shadow_fighter_game.dart';
import '../../models/combat_stance.dart';
import '../../models/level_data.dart';
import '../../models/life_stage.dart';
import '../../models/store_item.dart';
import '../../services/progress_repository.dart';
import '../widgets/touch_controls.dart';
import 'story_intro_screen.dart';

class BattleScreen extends StatefulWidget {
  const BattleScreen({
    super.key,
    required this.levelData,
    required this.repository,
    this.selectedPower = CombatStance.wind,
  });

  final LevelData levelData;
  final ProgressRepository repository;
  final CombatStance selectedPower;

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  late ShadowFighterGame _game;
  BattleResult? _result;
  LevelCompletionSummary? _summary;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    final equippedAura = StoreItem.catalog.firstWhere(
      (i) => i.id == widget.repository.progress.equippedAuraId,
      orElse: () => StoreItem.catalog.first,
    );

    _game = ShadowFighterGame(
      levelData: widget.levelData,
      playerTier: widget.repository.progress.currentTier,
      auraColor: equippedAura.previewColor,
      selectedPower: widget.selectedPower,
      onBattleFinished: _handleBattleFinished,
    );
  }

  Future<void> _handleBattleFinished(BattleResult result) async {
    final summary = await widget.repository.recordBattleResult(
      level: widget.levelData,
      result: result,
      selectedPower: widget.selectedPower.label,
      weaponTierReached: _game.weaponTierNotifier.value.tierNumber,
    );
    if (!mounted) return;
    setState(() {
      _result = result;
      _summary = summary;
    });
  }

  void _retry() {
    setState(() {
      _result = null;
      _summary = null;
      _paused = false;
      _initGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    final stage = widget.levelData.stage;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          GameWidget(game: _game),

          // Top HUD
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<int>(
                          valueListenable: _game.playerHpNotifier,
                          builder: (_, hp, _) {
                            final maxHp = _game.isLoaded ? _game.player.maxHp : 320;
                            return ValueListenableBuilder<int>(
                              valueListenable: _game.playerStrengthNotifier,
                              builder: (_, str, _) => _FighterHudSide(
                                label: 'KAEL (${stage.ageRange})',
                                hp: hp,
                                maxHp: maxHp,
                                strength: str,
                                color: stage.accentColor,
                                alignRight: false,
                                roleTag: 'NINJA',
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        children: [
                          ValueListenableBuilder<int>(
                            valueListenable: _game.timeRemainingNotifier,
                            builder: (_, sec, _) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Text(
                                '$sec',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              setState(() {
                                _paused = true;
                                _game.pauseEngine();
                              });
                            },
                            icon: const Icon(
                              Icons.pause_circle_outline,
                              color: Colors.white70,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ValueListenableBuilder<int>(
                          valueListenable: _game.enemyHpNotifier,
                          builder: (_, hp, _) => ValueListenableBuilder<int>(
                            valueListenable: _game.enemyStrengthNotifier,
                            builder: (_, eStr, _) => _FighterHudSide(
                              label: widget.levelData.enemyName.toUpperCase(),
                              hp: hp,
                              maxHp: widget.levelData.enemyMaxHp,
                              strength: eStr,
                              color: const Color(0xFFEF5350),
                              alignRight: true,
                              roleTag: widget.levelData.isBoss
                                  ? 'BOSS 1.25X'
                                  : 'FOE 1.25X',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Compact Power + Weapon Tier + Combo row
                  Row(
                    children: [
                      ValueListenableBuilder<double>(
                        valueListenable: _game.playerChiNotifier,
                        builder: (_, chi, _) => SizedBox(
                          width: 105,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (chi / 100).clamp(0.0, 1.0),
                              minHeight: 5,
                              backgroundColor: Colors.white12,
                              valueColor: AlwaysStoppedAnimation(
                                chi >= 100
                                    ? const Color(0xFFFFD54F)
                                    : stage.accentColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ValueListenableBuilder<({double active, double recharge})>(
                        valueListenable: _game.powerStatusNotifier,
                        builder: (_, pwr, _) {
                          final p = widget.selectedPower;
                          final text = pwr.active > 0
                              ? '${p.label} ${pwr.active.toStringAsFixed(0)}s'
                              : (pwr.recharge > 0
                                  ? '${p.label} ${pwr.recharge.toStringAsFixed(0)}s'
                                  : p.label);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: p.color.withValues(
                                alpha: pwr.active > 0 ? 0.35 : 0.14,
                              ),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: p.color.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Text(
                              text,
                              style: TextStyle(
                                color: p.color,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      ValueListenableBuilder<WeaponUpgradeTier>(
                        valueListenable: _game.weaponTierNotifier,
                        builder: (_, wpnTier, _) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: wpnTier.glowColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: wpnTier.glowColor.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Text(
                            'WPN T${wpnTier.tierNumber}',
                            style: TextStyle(
                              color: wpnTier.glowColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      ValueListenableBuilder<int>(
                        valueListenable: _game.comboNotifier,
                        builder: (_, combo, _) {
                          if (combo < 2) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Text(
                              '$combo HIT COMBO!',
                              style: const TextStyle(
                                color: Color(0xFFFFD54F),
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          );
                        },
                      ),
                      ValueListenableBuilder<double>(
                        valueListenable: _game.enemyChiNotifier,
                        builder: (_, eChi, _) => SizedBox(
                          width: 90,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (eChi / 100).clamp(0.0, 1.0),
                              minHeight: 5,
                              backgroundColor: Colors.white12,
                              valueColor: const AlwaysStoppedAnimation(
                                Color(0xFFEF5350),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Touch Controls
          if (_result == null && !_paused)
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: ValueListenableBuilder<double>(
                  valueListenable: _game.playerChiNotifier,
                  builder: (_, chi, _) =>
                      ValueListenableBuilder<({double active, double recharge})>(
                    valueListenable: _game.powerStatusNotifier,
                    builder: (_, pwr, _) => ValueListenableBuilder<({
                      double light,
                      double heavy,
                      double kick,
                      double shuriken,
                      double surge,
                    })>(
                      valueListenable: _game.cooldownsNotifier,
                      builder: (_, cd, _) => TouchControls(
                        onMoveChanged: _game.setPlayerMove,
                        onJump: _game.playerJump,
                        onBlockChanged: _game.setPlayerBlock,
                        onDash: _game.playerDash,
                        onLightAttack: _game.playerLightAttack,
                        onHeavyAttack: _game.playerHeavyAttack,
                        onKick: _game.playerKick,
                        onThrowShuriken: _game.playerThrowShuriken,
                        onShadowSurge: _game.playerShadowSurge,
                        onSwitchStance: _game.activateSelectedPower,
                        stance: widget.selectedPower,
                        chiReady: chi >= 100,
                        accentColor: stage.accentColor,
                        lightCooldown: cd.light,
                        heavyCooldown: cd.heavy,
                        kickCooldown: cd.kick,
                        shurikenCooldown: cd.shuriken,
                        surgeCooldown: cd.surge,
                        powerRechargeCooldown: pwr.recharge,
                        powerActiveSeconds: pwr.active,
                      ),
                    ),
                  ),
                ),
              ),
            ),

          if (_paused && _result == null)
            _OverlayBackdrop(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'PAUSED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _paused = false);
                      _game.resumeEngine();
                    },
                    child: const Text('RESUME'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'EXIT TO MENU',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),

          if (_result != null && _summary != null)
            _ResultOverlay(
              levelData: widget.levelData,
              result: _result!,
              summary: _summary!,
              onRetry: _retry,
              onExit: () => Navigator.of(context).pop(),
              onNextLevel: widget.levelData.levelNumber < 50
                  ? () {
                      final next =
                          LevelData.getLevel(widget.levelData.levelNumber + 1);
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => StoryIntroScreen(
                            levelData: next,
                            repository: widget.repository,
                          ),
                        ),
                      );
                    }
                  : null,
            ),
        ],
      ),
    );
  }
}

class _FighterHudSide extends StatelessWidget {
  const _FighterHudSide({
    required this.label,
    required this.hp,
    required this.maxHp,
    required this.strength,
    required this.color,
    required this.alignRight,
    required this.roleTag,
  });

  final String label;
  final int hp;
  final int maxHp;
  final int strength;
  final Color color;
  final bool alignRight;
  final String roleTag;

  @override
  Widget build(BuildContext context) {
    final ratio = maxHp > 0 ? (hp / maxHp).clamp(0.0, 1.0) : 0.0;
    final strRatio = (strength / 70.0).clamp(0.15, 1.0);

    final strBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.85)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, color: color, size: 12),
          const SizedBox(width: 2),
          Text(
            'STR $strength',
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment:
          alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment:
              alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (alignRight) ...[
              strBadge,
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                '$label  ($hp/$maxHp)',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (!alignRight) ...[
              const SizedBox(width: 6),
              strBadge,
            ],
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 13,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 3),
        // Strength power meter bar
        Row(
          mainAxisAlignment:
              alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            Text(
              '$roleTag POWER',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 85,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: strRatio,
                  minHeight: 4,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation(
                    color.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OverlayBackdrop extends StatelessWidget {
  const _OverlayBackdrop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.78),
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF161925),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white24),
        ),
        child: child,
      ),
    );
  }
}

class _ResultOverlay extends StatelessWidget {
  const _ResultOverlay({
    required this.levelData,
    required this.result,
    required this.summary,
    required this.onRetry,
    required this.onExit,
    this.onNextLevel,
  });

  final LevelData levelData;
  final BattleResult result;
  final LevelCompletionSummary summary;
  final VoidCallback onRetry;
  final VoidCallback onExit;
  final VoidCallback? onNextLevel;

  @override
  Widget build(BuildContext context) {
    return _OverlayBackdrop(
      child: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              result.victory ? 'VICTORY!' : 'DEFEATED',
              style: TextStyle(
                color: result.victory
                    ? const Color(0xFFFFD54F)
                    : const Color(0xFFEF5350),
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            if (result.victory) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => Icon(
                    i < summary.starsEarned
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: i < summary.starsEarned
                        ? const Color(0xFFFFD54F)
                        : Colors.white24,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Level Score: ${summary.scoreEarned}${summary.isNewHighScore ? ' (NEW BEST!)' : ''}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Max Combo: ${result.maxCombo}  •  Time: ${result.elapsedSeconds.toStringAsFixed(1)}s',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              if (summary.promoted) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: summary.newTier.badgeColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: summary.newTier.badgeColor),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'TIER PROMOTION: ${summary.newTier.name.toUpperCase()}!',
                        style: TextStyle(
                          color: summary.newTier.badgeColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        summary.newTier.perkDescription,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (levelData.outroDialogue != null) ...[
                const SizedBox(height: 10),
                Text(
                  levelData.outroDialogue!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ] else
              const Text(
                'Rise again, shadow warrior. Time your PARRY and switch stances.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: onExit,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white24),
                  ),
                  child: const Text('MENU'),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: onRetry,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                  ),
                  child: const Text('RETRY'),
                ),
                if (result.victory && onNextLevel != null) ...[
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: onNextLevel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD54F),
                      foregroundColor: Colors.black,
                    ),
                    child: const Text(
                      'NEXT LEVEL',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
