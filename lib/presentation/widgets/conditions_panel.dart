import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../core/theme/eddy_colors.dart';
import '../../core/theme/eddy_text.dart';
import '../../core/theme/eddy_theme.dart';
import '../../data/models/launch_spot.dart';
import '../../domain/controllers/settings_controller.dart';
import 'advisory_line.dart';

/// Core component: live conditions panel. Tide state + curve, wind, nearest
/// river gauge, and the advisory line pinned to the bottom. Degrades to a
/// wind-forecast-only body when the spot has no tide or gauge source.
class ConditionsPanel extends StatelessWidget {
  final Conditions conditions;

  const ConditionsPanel({super.key, required this.conditions});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final settings = Get.find<SettingsController>();
    final tide = conditions.tide;
    final gauge = conditions.gauge;

    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(EddyRadius.lg),
        border: Border.all(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('CONDITIONS NOW', style: EddyText.label(c)),
                const Spacer(),
                Text(
                  DateFormat('HH:mm').format(DateTime.now()),
                  style: EddyText.data(c).copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          if (tide != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 8,
                    children: [
                      Text(tide.state, style: EddyText.heading(c)),
                      Text(
                        'low ${tide.lowTime} (${tide.lowHeightM} m) · '
                        'high ${tide.highTime} (${tide.highHeightM} m)',
                        style: EddyText.small(c),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 72,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _TideCurvePainter(
                        curve: c.brand,
                        baseline: c.line,
                        dotRing: c.surfaceRaised,
                        label: c.ink3,
                        nowT: tide.nowT,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _windGaugeGrid(c, settings, gauge),
          ] else
            _forecastOnlyBody(c, settings),
          const AdvisoryLine(),
        ],
      ),
    );
  }

  Widget _windGaugeGrid(
      EddyColors c, SettingsController settings, GaugeInfo? gauge) {
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16).copyWith(top: 12, bottom: 12),
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: c.line)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('WIND', style: EddyText.label(c)),
                    const SizedBox(height: 6),
                    Obx(() => Row(
                          children: [
                            WindArrow(color: c.ink),
                            const SizedBox(width: 8),
                            Text(
                              settings.wind(conditions.windMph),
                              style: EddyText.heading(c),
                            ),
                          ],
                        )),
                    const SizedBox(height: 3),
                    Obx(() => Text(
                          '${conditions.windDirection} · gusting '
                          '${settings.wind(conditions.gustMph)}',
                          style: EddyText.small(c),
                        )),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16).copyWith(top: 12, bottom: 12),
                child: gauge == null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('RIVER GAUGE', style: EddyText.label(c)),
                          const SizedBox(height: 6),
                          Text('No gauge nearby', style: EddyText.small(c)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('RIVER GAUGE', style: EddyText.label(c)),
                          const SizedBox(height: 6),
                          Text.rich(
                            TextSpan(
                              text: '${gauge.levelM} m ',
                              style: EddyText.heading(c),
                              children: [
                                TextSpan(
                                  text: gauge.trend,
                                  style: EddyText.small(c),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${gauge.station} · ${gauge.normalRange}',
                            style: EddyText.small(c),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _forecastOnlyBody(EddyColors c, SettingsController settings) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Row(
                children: [
                  WindArrow(color: c.ink),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${settings.wind(conditions.windMph)}, light',
                      style: EddyText.heading(c),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text('${conditions.windDirection} · forecast',
                        style: EddyText.small(c),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              )),
          const SizedBox(height: 6),
          Text(
            'Forecast only — no tide or river gauge at this spot.',
            style: EddyText.small(c),
          ),
        ],
      ),
    );
  }
}

/// Wind direction arrow (SW as designed — rotated 45°).
class WindArrow extends StatelessWidget {
  final Color color;
  final double size;

  const WindArrow({super.key, required this.color, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 45 * 3.14159265 / 180,
      child: CustomPaint(
        size: Size.square(size),
        painter: _ArrowPainter(color: color),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  final Color color;
  _ArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 20;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(10 * s, 17 * s), Offset(10 * s, 5 * s), paint);
    final head = Path()
      ..moveTo(5.5 * s, 9.5 * s)
      ..lineTo(10 * s, 4 * s)
      ..lineTo(14.5 * s, 9.5 * s);
    canvas.drawPath(head, paint);
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}

class _TideCurvePainter extends CustomPainter {
  final Color curve;
  final Color baseline;
  final Color dotRing;
  final Color label;
  final double nowT;

  _TideCurvePainter({
    required this.curve,
    required this.baseline,
    required this.dotRing,
    required this.label,
    required this.nowT,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 320;
    final sy = size.height / 72;

    canvas.drawLine(
      Offset(0, 62 * sy),
      Offset(size.width, 62 * sy),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );

    final path = Path()
      ..moveTo(0, 54 * sy)
      ..cubicTo(36 * sx, 16 * sy, 70 * sx, 8 * sy, 108 * sx, 22 * sy)
      ..cubicTo(146 * sx, 36 * sy, 184 * sx, 66 * sy, 222 * sx, 58 * sy)
      ..cubicTo(260 * sx, 50 * sy, 288 * sx, 24 * sy, 320 * sx, 14 * sy);
    canvas.drawPath(
      path,
      Paint()
        ..color = curve
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // "Now" marker sits on the curve at nowT along its length.
    final metrics = path.computeMetrics().toList();
    if (metrics.isNotEmpty) {
      final m = metrics.first;
      final pos = m.getTangentForOffset(m.length * nowT)?.position;
      if (pos != null) {
        canvas.drawCircle(
          pos,
          5,
          Paint()..color = curve,
        );
        canvas.drawCircle(
          pos,
          5,
          Paint()
            ..color = dotRing
            ..strokeWidth = 2.5
            ..style = PaintingStyle.stroke,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: 'now',
            style: TextStyle(
              fontFamily: EddyText.mono,
              fontSize: 10,
              color: label,
            ),
          ),
          textDirection: ui.TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(pos.dx - tp.width / 2, 4 * sy));
      }
    }
  }

  @override
  bool shouldRepaint(_TideCurvePainter old) =>
      old.curve != curve || old.nowT != nowT || old.baseline != baseline;
}
