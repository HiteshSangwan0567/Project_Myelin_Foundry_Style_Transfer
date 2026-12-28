import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/combat_stance.dart';

class TouchControls extends StatelessWidget {
  const TouchControls({
    super.key,
    required this.onMoveChanged,
    required this.onJump,
    required this.onBlockChanged,
    required this.onDash,
    required this.onLightAttack,
    required this.onHeavyAttack,
    required this.onKick,
    required this.onThrowShuriken,
    required this.onShadowSurge,
    required this.onSwitchStance,
    required this.stance,
    required this.chiReady,
    required this.accentColor,
    this.lightCooldown = 0,
    this.heavyCooldown = 0,
    this.kickCooldown = 0,
    this.shurikenCooldown = 0,
    this.surgeCooldown = 0,
    this.powerRechargeCooldown = 0,
    this.powerActiveSeconds = 0,
  });

  final void Function(double dir) onMoveChanged;
  final VoidCallback onJump;
  final void Function(bool blocking) onBlockChanged;
  final VoidCallback onDash;
  final VoidCallback onLightAttack;
  final VoidCallback onHeavyAttack;
  final VoidCallback onKick;
  final VoidCallback onThrowShuriken;
  final VoidCallback onShadowSurge;
  final VoidCallback onSwitchStance;
  final CombatStance stance;
  final bool chiReady;
  final Color accentColor;
  final double lightCooldown;
  final double heavyCooldown;
  final double kickCooldown;
  final double shurikenCooldown;
  final double surgeCooldown;
  final double powerRechargeCooldown;
  final double powerActiveSeconds;

  IconData _powerIcon(CombatStance power) {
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Left: Virtual Joystick (Move + Flick Up to Jump) + Parry & Power
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _VirtualJoystick(
                accentColor: accentColor,
                onMoveChanged: onMoveChanged,
                onJump: onJump,
                onDash: onDash,
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HoldButton(
                    label: powerActiveSeconds > 0
                        ? '${powerActiveSeconds.toStringAsFixed(0)}s'
                        : stance.label,
                    icon: _powerIcon(stance),
                    color: stance.color,
                    size: 48,
                    glow: powerRechargeCooldown <= 0 || powerActiveSeconds > 0,
                    cooldownSeconds:
                        powerActiveSeconds > 0 ? 0 : powerRechargeCooldown,
                    onTap: powerRechargeCooldown <= 0 ? onSwitchStance : null,
                  ),
                  const SizedBox(height: 8),
                  _HoldButton(
                    label: 'PARRY',
                    icon: Icons.shield_outlined,
                    color: Colors.lightBlueAccent,
                    size: 50,
                    onHoldChanged: onBlockChanged,
                  ),
                ],
              ),
            ],
          ),

          // Right: Compact Translucent Combat Cluster
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  _HoldButton(
                    label: 'STAR',
                    icon: Icons.star_rate_rounded,
                    color: Colors.white,
                    size: 46,
                    cooldownSeconds: shurikenCooldown,
                    onTap: shurikenCooldown <= 0 ? onThrowShuriken : null,
                  ),
                  const SizedBox(width: 8),
                  _HoldButton(
                    label: 'KICK',
                    icon: Icons.sports_martial_arts_rounded,
                    color: const Color(0xFFFFB74D),
                    size: 48,
                    cooldownSeconds: kickCooldown,
                    onTap: kickCooldown <= 0 ? onKick : null,
                  ),
                  const SizedBox(width: 8),
                  if (chiReady || surgeCooldown > 0)
                    _HoldButton(
                      label: 'SURGE',
                      icon: Icons.auto_awesome,
                      color: (chiReady && surgeCooldown <= 0)
                          ? const Color(0xFFFFD54F)
                          : Colors.white24,
                      glow: chiReady && surgeCooldown <= 0,
                      size: 50,
                      cooldownSeconds: surgeCooldown,
                      onTap: (chiReady && surgeCooldown <= 0)
                          ? onShadowSurge
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _HoldButton(
                    label: 'STRIKE',
                    icon: Icons.flash_on_rounded,
                    color: accentColor,
                    size: 56,
                    cooldownSeconds: lightCooldown,
                    onTap: lightCooldown <= 0 ? onLightAttack : null,
                  ),
                  const SizedBox(width: 10),
                  _HoldButton(
                    label: 'HEAVY',
                    icon: Icons.gavel_rounded,
                    color: const Color(0xFFFF7043),
                    size: 60,
                    cooldownSeconds: heavyCooldown,
                    onTap: heavyCooldown <= 0 ? onHeavyAttack : null,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VirtualJoystick extends StatefulWidget {
  const _VirtualJoystick({
    required this.accentColor,
    required this.onMoveChanged,
    required this.onJump,
    required this.onDash,
  });

  final Color accentColor;
  final void Function(double dir) onMoveChanged;
  final VoidCallback onJump;
  final VoidCallback onDash;

  @override
  State<_VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<_VirtualJoystick> {
  Offset _knobOffset = Offset.zero;
  bool _jumpTriggered = false;
  DateTime? _lastTap;
  static const double _radius = 44.0;

  void _updateFromLocal(Offset localPos) {
    final center = const Offset(_radius, _radius);
    var delta = localPos - center;
    final dist = delta.distance;
    if (dist > _radius) {
      delta = delta * (_radius / dist);
    }

    setState(() => _knobOffset = delta);

    final normX = (delta.dx / _radius).clamp(-1.0, 1.0);
    widget.onMoveChanged(normX.abs() < 0.18 ? 0.0 : normX);

    final normY = delta.dy / _radius;
    if (normY < -0.58 && !_jumpTriggered) {
      _jumpTriggered = true;
      widget.onJump();
    } else if (normY > -0.25) {
      _jumpTriggered = false;
    }
  }

  void _reset() {
    setState(() {
      _knobOffset = Offset.zero;
      _jumpTriggered = false;
    });
    widget.onMoveChanged(0.0);
  }

  @override
  Widget build(BuildContext context) {
    final active = _knobOffset != Offset.zero;
    return GestureDetector(
      onPanStart: (d) {
        final now = DateTime.now();
        if (_lastTap != null &&
            now.difference(_lastTap!).inMilliseconds < 260) {
          widget.onDash();
        }
        _lastTap = now;
        _updateFromLocal(d.localPosition);
      },
      onPanUpdate: (d) => _updateFromLocal(d.localPosition),
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: Container(
        width: _radius * 2,
        height: _radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: active ? 0.45 : 0.25),
          border: Border.all(
            color: widget.accentColor.withValues(alpha: active ? 0.85 : 0.35),
            width: 1.8,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 5,
              child: Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 14,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
            Transform.translate(
              offset: Offset(
                _knobOffset.dx.clamp(-_radius * 0.65, _radius * 0.65),
                _knobOffset.dy.clamp(-_radius * 0.65, _radius * 0.65),
              ),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.accentColor.withValues(alpha: active ? 0.85 : 0.45),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: widget.accentColor.withValues(alpha: 0.45),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  Icons.control_camera_rounded,
                  size: 18,
                  color: Colors.black.withValues(alpha: math.min(1, 0.75)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoldButton extends StatefulWidget {
  const _HoldButton({
    required this.icon,
    required this.color,
    required this.size,
    this.label,
    this.onTap,
    this.onHoldChanged,
    this.glow = false,
    this.cooldownSeconds = 0,
  });

  final IconData icon;
  final Color color;
  final double size;
  final String? label;
  final VoidCallback? onTap;
  final void Function(bool held)? onHoldChanged;
  final bool glow;
  final double cooldownSeconds;

  @override
  State<_HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<_HoldButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final onCooldown = widget.cooldownSeconds > 0;
    final activeColor = onCooldown ? Colors.white24 : widget.color;

    return GestureDetector(
      onTapDown: (_) {
        if (onCooldown) return;
        setState(() => _pressed = true);
        widget.onHoldChanged?.call(true);
        widget.onTap?.call();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onHoldChanged?.call(false);
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        widget.onHoldChanged?.call(false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onCooldown
              ? Colors.black.withValues(alpha: 0.65)
              : (_pressed
                  ? activeColor.withValues(alpha: 0.42)
                  : Colors.black.withValues(alpha: 0.36)),
          border: Border.all(
            color: activeColor.withValues(alpha: _pressed ? 1.0 : 0.58),
            width: widget.glow && !onCooldown ? 2.2 : 1.5,
          ),
          boxShadow: widget.glow && !onCooldown
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.40),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: onCooldown
              ? Text(
                  '${widget.cooldownSeconds.toStringAsFixed(1)}s',
                  style: const TextStyle(
                    color: Color(0xFFFFD54F),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.icon,
                      color: activeColor,
                      size: widget.size * 0.40,
                    ),
                    if (widget.label != null)
                      Text(
                        widget.label!,
                        style: TextStyle(
                          color: activeColor,
                          fontSize: 7.8,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
