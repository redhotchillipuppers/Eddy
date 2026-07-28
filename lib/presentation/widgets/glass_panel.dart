import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';

/// Frosted surface used for controls floating over the map — search bar,
/// locate button, pin-key chip, bottom actions, live-session card.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;

  const GlassPanel({
    super.key,
    required this.child,
    required this.borderRadius,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: c.shadow,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: c.glass,
              borderRadius: borderRadius,
              border: Border.all(color: c.line),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
