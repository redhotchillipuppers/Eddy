import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';
import '../../data/models/paddle_trip.dart';

/// Projects a GPS route into unit space (0..1, aspect-preserving, padded).
List<Offset> normalizeRoute(List<TripPoint> route, {double pad = 0.12}) {
  if (route.isEmpty) return const [];
  if (route.length == 1) return const [Offset(0.5, 0.5)];
  double minLat = route.first.lat, maxLat = route.first.lat;
  double minLng = route.first.lng, maxLng = route.first.lng;
  for (final p in route) {
    if (p.lat < minLat) minLat = p.lat;
    if (p.lat > maxLat) maxLat = p.lat;
    if (p.lng < minLng) minLng = p.lng;
    if (p.lng > maxLng) maxLng = p.lng;
  }
  final latSpan = (maxLat - minLat).clamp(1e-6, double.infinity);
  final lngSpan = (maxLng - minLng).clamp(1e-6, double.infinity);
  final span = latSpan > lngSpan ? latSpan : lngSpan;
  final usable = 1 - 2 * pad;
  return route
      .map((p) => Offset(
            pad + usable * ((p.lng - minLng) / span),
            // Lat grows north; screen y grows down.
            pad + usable * (1 - (p.lat - minLat) / span),
          ))
      .toList(growable: false);
}

/// Mini route sparkline for trip-log rows.
class RouteSparkline extends StatelessWidget {
  final List<TripPoint> route;
  final double width;
  final double height;

  const RouteSparkline({
    super.key,
    required this.route,
    this.width = 44,
    this.height = 30,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      size: Size(width, height),
      painter: _SparklinePainter(
        points: normalizeRoute(route, pad: 0.08),
        color: c.route,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<Offset> points;
  final Color color;

  _SparklinePainter({required this.points, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(points.first.dx * size.width, points.first.dy * size.height);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx * size.width, p.dy * size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.points != points || old.color != color;
}

/// Route map card for the trip summary: schematic water backdrop, the route
/// as a solid line, start dot filled and end dot hollow.
class RouteSummaryMap extends StatelessWidget {
  final List<TripPoint> route;
  final double height;

  const RouteSummaryMap({super.key, required this.route, this.height = 190});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: c.land,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        size: Size.infinite,
        painter: _SummaryPainter(
          points: normalizeRoute(route),
          water: c.water,
          route: c.route,
          ring: c.surfaceRaised,
        ),
      ),
    );
  }
}

class _SummaryPainter extends CustomPainter {
  final List<Offset> points;
  final Color water;
  final Color route;
  final Color ring;

  _SummaryPainter({
    required this.points,
    required this.water,
    required this.route,
    required this.ring,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Stylised shoreline, as the design's summary artwork.
    final w = size.width, h = size.height;
    final waterPath = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.42)
      ..cubicTo(w * 0.14, h * 0.38, w * 0.28, h * 0.5, w * 0.37, h * 0.67)
      ..cubicTo(w * 0.45, h * 0.84, w * 0.62, h * 0.96, w * 0.79, h * 0.93)
      ..cubicTo(w * 0.88, h * 0.91, w * 0.95, h * 0.84, w, h * 0.78)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = water);

    if (points.length < 2) return;
    final paint = Paint()
      ..color = route
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(points.first.dx * w, points.first.dy * h);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx * w, p.dy * h);
    }
    canvas.drawPath(path, paint);

    final start = Offset(points.first.dx * w, points.first.dy * h);
    final end = Offset(points.last.dx * w, points.last.dy * h);
    canvas.drawCircle(start, 6, Paint()..color = route);
    canvas.drawCircle(
      start,
      6,
      Paint()
        ..color = ring
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(end, 6, Paint()..color = ring);
    canvas.drawCircle(
      end,
      6,
      Paint()
        ..color = route
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_SummaryPainter old) =>
      old.points != points || old.water != water || old.route != route;
}
