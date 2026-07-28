import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';

/// Stylised schematic region map — flat land/water shapes in calm muted
/// tones, drawn to read clearly in sun and at dawn. Shapes reproduce the
/// design's 393x852 artwork, scaled to fill.
class SchematicRegionMap extends StatelessWidget {
  const SchematicRegionMap({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      size: Size.infinite,
      painter: _RegionPainter(
        land: c.land,
        water: c.water,
        green: c.green,
      ),
    );
  }
}

class _RegionPainter extends CustomPainter {
  final Color land;
  final Color water;
  final Color green;

  _RegionPainter({required this.land, required this.water, required this.green});

  static const _w = 393.0;
  static const _h = 852.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _w, size.height / _h);

    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), Paint()..color = land);

    final greenPaint = Paint()..color = green;
    // Woodland patches.
    final g1 = Path()
      ..moveTo(40, 300)
      ..cubicTo(90, 280, 130, 310, 128, 360)
      ..cubicTo(126, 406, 80, 428, 46, 410)
      ..cubicTo(14, 393, -4, 318, 40, 300)
      ..close();
    canvas.drawPath(g1, greenPaint);

    final g2 = Path()
      ..moveTo(290, 420)
      ..cubicTo(340, 400, 393, 430, 393, 480)
      ..lineTo(393, 560)
      ..cubicTo(340, 570, 290, 540, 282, 492)
      ..cubicTo(276, 456, 270, 430, 290, 420)
      ..close();
    canvas.drawPath(g2, greenPaint);

    final waterPaint = Paint()..color = water;
    // Estuary mouth / open sea, bottom left.
    final sea = Path()
      ..moveTo(0, 852)
      ..lineTo(0, 560)
      ..cubicTo(40, 556, 70, 585, 95, 612)
      ..cubicTo(130, 650, 118, 700, 170, 735)
      ..cubicTo(230, 775, 310, 772, 393, 745)
      ..lineTo(393, 852)
      ..close();
    canvas.drawPath(sea, waterPaint);

    // The river winding down to the estuary.
    final river = Path()
      ..moveTo(95, 612)
      ..cubicTo(120, 560, 150, 540, 163, 470)
      ..cubicTo(176, 415, 158, 370, 183, 320)
      ..cubicTo(203, 282, 230, 262, 236, 210)
      ..cubicTo(241, 170, 230, 120, 244, 60)
      ..cubicTo(250, 30, 256, 10, 258, 0)
      ..lineTo(226, 0)
      ..cubicTo(222, 60, 212, 120, 208, 175)
      ..cubicTo(204, 230, 184, 262, 168, 305)
      ..cubicTo(148, 355, 166, 405, 150, 455)
      ..cubicTo(136, 500, 106, 545, 78, 590)
      ..close();
    canvas.drawPath(river, waterPaint);

    // The lake, top right.
    final lake = Path()
      ..moveTo(300, 118)
      ..cubicTo(330, 103, 368, 116, 378, 148)
      ..cubicTo(388, 180, 372, 213, 340, 220)
      ..cubicTo(308, 227, 282, 206, 280, 176)
      ..cubicTo(278, 148, 278, 130, 300, 118)
      ..close();
    canvas.drawPath(lake, waterPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RegionPainter old) =>
      old.land != land || old.water != water || old.green != green;
}

/// The tracking screen's water backdrop with the paddled route overlaid.
class TrackingBackdrop extends StatelessWidget {
  /// Route in normalised design coordinates (0..1 of 393x852). The live
  /// screen converts GPS points into this space around the launch point.
  final List<Offset> routePoints;

  const TrackingBackdrop({super.key, required this.routePoints});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      size: Size.infinite,
      painter: _TrackingPainter(
        land: c.land,
        water: c.water,
        route: c.route,
        routePoints: routePoints,
      ),
    );
  }
}

class _TrackingPainter extends CustomPainter {
  final Color land;
  final Color water;
  final Color route;
  final List<Offset> routePoints;

  _TrackingPainter({
    required this.land,
    required this.water,
    required this.route,
    required this.routePoints,
  });

  static const _w = 393.0;
  static const _h = 852.0;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / _w;
    final sy = size.height / _h;
    canvas.save();
    canvas.scale(sx, sy);

    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), Paint()..color = land);

    final waterPath = Path()
      ..moveTo(0, 852)
      ..lineTo(0, 460)
      ..cubicTo(60, 450, 110, 490, 140, 540)
      ..cubicTo(180, 606, 160, 690, 220, 740)
      ..cubicTo(280, 790, 340, 780, 393, 750)
      ..lineTo(393, 852)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = water);
    canvas.restore();

    if (routePoints.length >= 2) {
      final paint = Paint()
        ..color = route
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      // Dotted route, as designed: 1px dash, 9px gap along the path.
      final path = Path()
        ..moveTo(routePoints.first.dx * size.width,
            routePoints.first.dy * size.height);
      for (final p in routePoints.skip(1)) {
        path.lineTo(p.dx * size.width, p.dy * size.height);
      }
      for (final metric in path.computeMetrics()) {
        double d = 0;
        while (d < metric.length) {
          final pos = metric.getTangentForOffset(d);
          if (pos != null) canvas.drawCircle(pos.position, 2.5, paint);
          d += 10;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_TrackingPainter old) =>
      old.routePoints != routePoints ||
      old.land != land ||
      old.water != water ||
      old.route != route;
}
