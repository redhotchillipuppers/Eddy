import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../data/models/paddle_trip.dart';
import '../../../data/services/spot_repository.dart';
import '../../../domain/controllers/settings_controller.dart';
import '../../widgets/eddy_buttons.dart';
import '../../widgets/route_paint.dart';
import '../log/trip_log_screen.dart';
import '../report/report_composer_screen.dart';

/// Post-paddle summary: route map, stats, the conditions at the time, and
/// the bridge from private trip to public report.
class TripSummaryScreen extends StatelessWidget {
  final PaddleTrip trip;

  const TripSummaryScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final settings = Get.find<SettingsController>();
    final isToday = DateUtils.isSameDay(trip.date, DateTime.now());
    final when = isToday
        ? 'today, ${DateFormat('HH:mm').format(trip.date)}'
        : DateFormat('EEE d MMM, HH:mm').format(trip.date);

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  EddyCircleButton.close(
                      onPressed: () => Get.until((r) => r.isFirst)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Paddle complete',
                            style: EddyText.screenTitle(c)),
                        Text('${trip.spotName} · $when',
                            style: EddyText.small(c)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  RouteSummaryMap(route: trip.route),
                  const SizedBox(height: EddySpace.x4),
                  Obx(() {
                    final unit = settings.windUnitLabel;
                    return GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.2,
                      children: [
                        _StatTile(v: trip.durationLabel, k: 'TIME'),
                        _StatTile(
                          v: '${trip.distanceMiles.toStringAsFixed(1)} mi',
                          k: 'DISTANCE',
                        ),
                        _StatTile(
                          v: settings
                              .speed(trip.avgSpeedMph)
                              .toStringAsFixed(1),
                          k: 'AVG ${unit.toUpperCase()}',
                        ),
                        _StatTile(
                          v: settings
                              .speed(trip.topSpeedMph)
                              .toStringAsFixed(1),
                          k: 'TOP ${unit.toUpperCase()}',
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: EddySpace.x4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: c.surfaceRaised,
                      borderRadius: BorderRadius.circular(EddyRadius.lg),
                      border: Border.all(color: c.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CONDITIONS DURING YOUR PADDLE',
                            style: EddyText.label(c)),
                        const SizedBox(height: 8),
                        Text(
                          trip.conditionsSummary,
                          style: EddyText.secondary(c)
                              .copyWith(color: c.ink, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: EddySpace.x4),
                  EddyPrimaryButton(
                    label: 'Turn this into a report',
                    height: 58,
                    fontSize: 16,
                    radius: EddyRadius.lg,
                    onPressed: () {
                      final spot =
                          SpotRepository.instance.byId(trip.spotId);
                      Get.to(() => ReportComposerScreen(
                            spot: spot,
                            initialNote: trip.conditionsSummary,
                          ));
                    },
                  ),
                  const SizedBox(height: 10),
                  EddySecondaryButton(
                    label: 'Save to trip log',
                    onPressed: () => Get.off(() => const TripLogScreen()),
                  ),
                  const SizedBox(height: EddySpace.x4),
                  Text(
                    'Your trips are private. Only reports you post are shared.',
                    style: EddyText.caption(c),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String v;
  final String k;

  const _StatTile({required this.v, required this.k});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(EddyRadius.md),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(v, style: EddyText.statS(c), maxLines: 1),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(k, style: EddyText.label(c), maxLines: 1),
          ),
        ],
      ),
    );
  }
}
