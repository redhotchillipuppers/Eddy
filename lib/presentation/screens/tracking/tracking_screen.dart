import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../data/models/launch_spot.dart';
import '../../../domain/controllers/paddle_session_controller.dart';
import '../../../domain/controllers/settings_controller.dart';
import '../../widgets/glass_panel.dart';
import '../../widgets/route_paint.dart';
import '../../widgets/schematic_map.dart';
import '../summary/trip_summary_screen.dart';

/// Kicks off a session at [spot] and shows the tracking screen.
void startPaddleAt(LaunchSpot spot) {
  final session = Get.find<PaddleSessionController>();
  session.start(spot);
  Get.to(() => TrackingScreen(spot: spot));
}

/// Active paddle: glanceable at arm's length. Oversized elapsed readout,
/// three live stats, huge pause/end controls, route drawing on the map.
class TrackingScreen extends StatelessWidget {
  final LaunchSpot spot;

  const TrackingScreen({super.key, required this.spot});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final session = Get.find<PaddleSessionController>();
    final settings = Get.find<SettingsController>();

    return PopScope(
      // No accidental back-swipe out of a live session; End is the exit.
      canPop: false,
      child: Scaffold(
        backgroundColor: c.land,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Obx(() {
              final pts = normalizeRoute(session.route.toList());
              // Session route drawn over the schematic backdrop, kept to the
              // water region of the artwork.
              final mapped = pts
                  .map((p) => Offset(
                        0.25 + p.dx * 0.55,
                        0.6 + p.dy * 0.28,
                      ))
                  .toList(growable: false);
              return TrackingBackdrop(routePoints: mapped);
            }),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    _LiveCard(
                        spot: spot, session: session, settings: settings),
                    const Spacer(),
                    _Controls(session: session, spot: spot),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveCard extends StatelessWidget {
  final LaunchSpot spot;
  final PaddleSessionController session;
  final SettingsController settings;

  const _LiveCard({
    required this.spot,
    required this.session,
    required this.settings,
  });

  String _elapsed(int seconds) {
    final m = seconds ~/ 60;
    final h = m ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    if (h > 0) return '$h:${(m % 60).toString().padLeft(2, '0')}:$s';
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GlassPanel(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _BlinkDot(color: c.brand),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PADDLING · ${spot.name.toUpperCase()}',
                  style: EddyText.label(c),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Obx(() => Text(
                _elapsed(session.elapsedSeconds.value),
                style: EddyText.statXl(c),
              )),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Obx(() => _Stat(
                      value: (session.distanceMeters.value / 1609.344)
                          .toStringAsFixed(2),
                      label: 'MILES',
                    )),
              ),
              Expanded(
                child: Obx(() => _Stat(
                      value: settings
                          .speed(session.currentSpeedMph.value)
                          .toStringAsFixed(1),
                      label: '${settings.windUnitLabel.toUpperCase()} NOW',
                    )),
              ),
              Expanded(
                child: Obx(() => _Stat(
                      value: settings.windValue(spot.conditions.windMph),
                      label: 'WIND ${spot.conditions.windDirection}',
                    )),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: EddyText.statM(c)),
        const SizedBox(height: 2),
        Text(label, style: EddyText.label(c)),
      ],
    );
  }
}

class _BlinkDot extends StatefulWidget {
  final Color color;

  const _BlinkDot({required this.color});

  @override
  State<_BlinkDot> createState() => _BlinkDotState();
}

class _BlinkDotState extends State<_BlinkDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final opacity = t < 0.5 ? 1 - 1.5 * t : 0.25 + 1.5 * (t - 0.5);
        return Opacity(
          opacity: opacity.clamp(0.25, 1.0),
          child: Container(
            width: 10,
            height: 10,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: widget.color),
          ),
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  final PaddleSessionController session;
  final LaunchSpot spot;

  const _Controls({required this.session, required this.spot});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final settings = Get.find<SettingsController>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 76,
          height: 76,
          child: GlassPanel(
            borderRadius: BorderRadius.circular(38),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _end(context, settings),
              child: Center(
                child: Text('End',
                    style: EddyText.buttonSecondary(c)
                        .copyWith(fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 28),
        SizedBox(
          width: 104,
          height: 104,
          child: Material(
            color: c.brand,
            shape: const CircleBorder(),
            elevation: 4,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: session.togglePause,
              child: Center(
                child: Obx(() => Icon(
                      session.isPaused.value
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      size: 44,
                      color: c.brandInk,
                    )),
              ),
            ),
          ),
        ),
        const SizedBox(width: 28),
        const SizedBox(width: 76),
      ],
    );
  }

  Future<void> _end(BuildContext context, SettingsController settings) async {
    final cond = spot.conditions;
    final tide = cond.tide;
    final gauge = cond.gauge;
    final parts = <String>[
      'Wind ${cond.windDirection} ${settings.wind(cond.windMph)}, '
          'gusting ${settings.wind(cond.gustMph)}',
      if (tide != null)
        '${tide.state.toLowerCase()} through the session, low at ${tide.lowTime}',
      if (gauge != null) 'gauge ${gauge.trend} at ${gauge.levelM} m',
    ];
    final trip = await session.stop('${parts.join(' · ')}.');
    if (trip != null) {
      Get.off(() => TripSummaryScreen(trip: trip));
    }
  }
}
