import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';
import '../../data/models/spot_enums.dart';

/// The launch-spot pin. Encodes two things at once:
/// colour = hazard state; fade + the small corner dot = freshness.
/// Solid dot: checked < 12 h. Hollow dot: this week. Faded, no dot: older.
class EddyPin extends StatelessWidget {
  final HazardState hazard;
  final Freshness freshness;
  final double size;

  const EddyPin({
    super.key,
    required this.hazard,
    required this.freshness,
    this.size = 30,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = _hazardColor(c);
    final dotSize = size * 11 / 30;

    return Opacity(
      opacity: freshness.pinOpacity,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: c.surfaceRaised, width: 3),
                boxShadow: c.shadow,
              ),
            ),
            if (freshness != Freshness.older)
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: freshness == Freshness.fresh
                        ? c.ink
                        : c.surfaceRaised,
                    border: Border.all(
                      color: freshness == Freshness.fresh
                          ? c.surfaceRaised
                          : c.ink,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _hazardColor(EddyColors c) {
    switch (hazard) {
      case HazardState.ok:
        return c.hazardOk;
      case HazardState.caution:
        return c.hazardWarn;
      case HazardState.warning:
        return c.hazardAlert;
      case HazardState.noData:
        return c.hazardNone;
    }
  }
}
