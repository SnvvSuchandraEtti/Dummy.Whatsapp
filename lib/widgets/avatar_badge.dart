import 'package:flutter/material.dart';

class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    super.key,
    required this.initials,
    required this.color,
    this.radius = 22,
    this.showOnlineDot = false,
    this.ringColor,
  });

  final String initials;
  final Color color;
  final double radius;
  final bool showOnlineDot;
  final Color? ringColor;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    Widget core = CircleAvatar(
      radius: radius,
      backgroundColor: color,
      foregroundColor: Colors.white,
      child: Text(
        initials,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.68,
          letterSpacing: 0.4,
        ),
      ),
    );

    if (ringColor != null) {
      core = Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ringColor!, width: 2.2),
        ),
        child: core,
      );
    }

    if (!showOnlineDot) return core;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        core,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: radius * 0.52,
            height: radius * 0.52,
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A),
              shape: BoxShape.circle,
              border: Border.all(color: surface, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
