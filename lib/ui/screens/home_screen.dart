import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/level_data.dart';
import '../../models/life_stage.dart';
import '../../models/store_item.dart';
import '../../models/user_profile.dart';
import '../../services/iap_service.dart';
import '../../services/progress_repository.dart';
import '../widgets/silhouette_preview.dart';
import 'armory_screen.dart';
import 'chapter_map_screen.dart';
import 'profile_screen.dart';
import 'story_intro_screen.dart';
import 'tiers_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.iapService,
  });

  final ProgressRepository repository;
  final IapService iapService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final profile = widget.repository.activeProfile;
        final progress = profile.progress;
        final currentLevel = LevelData.getLevel(progress.highestUnlockedLevel);
        final stage = currentLevel.stage;
        final tier = progress.currentTier;
        final equippedAura = StoreItem.catalog.firstWhere(
          (i) => i.id == progress.equippedAuraId,
          orElse: () => StoreItem.catalog.first,
        );

        return Scaffold(
          backgroundColor: const Color(0xFF07070C),
          body: Stack(
            children: [
              // Full-screen animated Samurai Dojo backdrop (Blood Moon, Torii Gate, Pagoda, Sakura Petals)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _animController,
                  builder: (_, _) => CustomPaint(
                    painter: _SamuraiDojoBackdropPainter(
                      progress: _animController.value,
                      accentColor: stage.accentColor,
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      // Top Bar: Bushido Rank Pill + Profile Switcher
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: tier.badgeColor.withValues(alpha: 0.85),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.shield_moon_rounded,
                                  color: tier.badgeColor,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'BUSHIDO TIER ${tier.index + 1}: ${tier.name.toUpperCase()}',
                                  style: TextStyle(
                                    color: tier.badgeColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProfileScreen(
                                    repository: widget.repository,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    profile.authProvider ==
                                            AuthProviderType.googlePlay
                                        ? Icons.sports_esports_rounded
                                        : (profile.authProvider ==
                                                AuthProviderType.apple
                                            ? Icons.apple_rounded
                                            : Icons.person_outline_rounded),
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${profile.displayName} (${profile.authProvider.label})',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.swap_horiz_rounded,
                                    color: Colors.white54,
                                    size: 15,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Main Samurai Hero + Easy Animated Controls
                      Expanded(
                        child: Row(
                          children: [
                            // Left: Samurai Title & Breathing Warrior
                            Expanded(
                              flex: 5,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'SHADOW\nCHRONICLES',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 34,
                                      height: 0.94,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2.4,
                                      shadows: [
                                        Shadow(
                                          color: Color(0xFFB71C1C),
                                          blurRadius: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'PATH OF THE SAMURAI • 50 TRIALS',
                                    style: TextStyle(
                                      color: stage.accentColor,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: stage.accentColor
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        AnimatedBuilder(
                                          animation: _animController,
                                          builder: (_, child) =>
                                              Transform.translate(
                                            offset: Offset(
                                              0,
                                              math.sin(_animController.value *
                                                      math.pi *
                                                      2) *
                                                  3.5,
                                            ),
                                            child: child,
                                          ),
                                          child: SilhouettePreview(
                                            stage: stage,
                                            auraColor:
                                                equippedAura.previewColor,
                                            size: 86,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                stage.title,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              Text(
                                                '${stage.ageRange} • ${stage.weaponName}',
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 11.5,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                'Score: ${progress.totalScore}  •  ★ ${progress.totalStars}/150',
                                                style: const TextStyle(
                                                  color: Color(0xFFFFD54F),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 22),

                            // Right: Easy & Animated Samurai Controls
                            Expanded(
                              flex: 4,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Pulsing Animated Primary Battle CTA
                                  AnimatedBuilder(
                                    animation: _animController,
                                    builder: (_, child) {
                                      final scale = 1.0 +
                                          0.022 *
                                              math.sin(_animController.value *
                                                  math.pi *
                                                  4);
                                      return Transform.scale(
                                        scale: scale,
                                        child: child,
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFD32F2F),
                                            Color(0xFFFF7043),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFFF5722)
                                                .withValues(alpha: 0.45),
                                            blurRadius: 16,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => StoryIntroScreen(
                                                levelData: currentLevel,
                                                repository: widget.repository,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.sports_kabaddi_rounded,
                                          size: 26,
                                        ),
                                        label: Text(
                                          'PLAY LEVEL ${currentLevel.levelNumber}',
                                          style: const TextStyle(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Easy 2x2 Animated Samurai Quick-Access Tiles
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _SamuraiTile(
                                          icon: Icons.map_rounded,
                                          title: '50-Level Story Map',
                                          subtitle:
                                              '${progress.completedLevelsCount}/50 Done',
                                          accent: const Color(0xFF4DD0E1),
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => ChapterMapScreen(
                                                  repository: widget.repository,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _SamuraiTile(
                                          icon: Icons.military_tech_rounded,
                                          title: 'Tier Promotion Ladder',
                                          subtitle: tier.nextTier == null
                                              ? 'Max Rank!'
                                              : tier.nextTier!.name,
                                          accent: const Color(0xFFFFD54F),
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => TiersScreen(
                                                  repository: widget.repository,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _SamuraiTile(
                                          icon: Icons.auto_awesome_rounded,
                                          title: 'Armory & Future Store',
                                          subtitle: '100% Free-For-All',
                                          accent: const Color(0xFFFF7043),
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => ArmoryScreen(
                                                  repository: widget.repository,
                                                  iapService: widget.iapService,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _SamuraiTile(
                                          icon: Icons.manage_accounts_rounded,
                                          title: 'Samurai Profiles',
                                          subtitle: profile.authProvider.label,
                                          accent: const Color(0xFF66BB6A),
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => ProfileScreen(
                                                  repository: widget.repository,
                                                ),
                                              ),
                                            );
                                          },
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
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SamuraiTile extends StatefulWidget {
  const _SamuraiTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<_SamuraiTile> createState() => _SamuraiTileState();
}

class _SamuraiTileState extends State<_SamuraiTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.52),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.accent.withValues(alpha: _pressed ? 0.95 : 0.45),
              width: 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(widget.icon, color: widget.accent, size: 22),
              const SizedBox(height: 6),
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              Text(
                widget.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SamuraiDojoBackdropPainter extends CustomPainter {
  _SamuraiDojoBackdropPainter({
    required this.progress,
    required this.accentColor,
  });

  final double progress;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pulse = 0.5 + 0.5 * math.sin(progress * math.pi * 2);

    // 1. Deep Crimson-Night Samurai Sky
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0A060B),
            Color.lerp(const Color(0xFF280B12), accentColor, 0.14)!,
            const Color(0xFF07070C),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 2. Giant Crimson Blood Moon behind Torii Gate
    final moonCenter = Offset(w * 0.34, h * 0.44);
    final moonR = math.min(w, h) * 0.34;
    canvas.drawCircle(
      moonCenter,
      moonR * (1.25 + pulse * 0.08),
      Paint()
        ..color = const Color(0xFFD32F2F).withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 45),
    );
    canvas.drawCircle(
      moonCenter,
      moonR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFF8A65).withValues(alpha: 0.85),
            const Color(0xFFB71C1C).withValues(alpha: 0.75),
          ],
        ).createShader(Rect.fromCircle(center: moonCenter, radius: moonR)),
    );

    // 3. Distant Mt. Fuji / Mountain Ridge Silhouette
    final ridge = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.76)
      ..lineTo(w * 0.18, h * 0.58)
      ..lineTo(w * 0.30, h * 0.54)
      ..lineTo(w * 0.46, h * 0.72)
      ..lineTo(w * 0.68, h * 0.62)
      ..lineTo(w, h * 0.78)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      ridge,
      Paint()..color = const Color(0xFF0D0B10).withValues(alpha: 0.75),
    );

    // 4. Torii Gate Silhouette
    final sil = Paint()..color = const Color(0xFF07060A);
    final gx = w * 0.34;
    final gy = h * 0.84;
    canvas.drawRect(Rect.fromLTWH(gx - 56, gy - 110, 12, 110), sil);
    canvas.drawRect(Rect.fromLTWH(gx + 44, gy - 110, 12, 110), sil);
    canvas.drawRect(Rect.fromLTWH(gx - 78, gy - 120, 156, 13), sil);
    canvas.drawRect(Rect.fromLTWH(gx - 64, gy - 94, 128, 9), sil);

    // 5. Drifting Sakura (Cherry Blossom) Petals
    for (int i = 0; i < 22; i++) {
      final px = ((i * 73.0 + progress * w * (1.2 + (i % 3) * 0.25)) %
              (w + 60)) -
          30;
      final py = ((i * 41.0 + progress * h * (0.9 + (i % 4) * 0.2)) %
              (h + 40)) -
          20;
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(progress * math.pi * 4 + i);
      canvas.drawOval(
        const Rect.fromLTWH(-4, -2, 8, 4),
        Paint()
          ..color = const Color(0xFFFFB7C5).withValues(alpha: 0.55),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SamuraiDojoBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
}
