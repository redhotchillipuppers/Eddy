import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../data/models/paddle_trip.dart';
import '../../widgets/eddy_buttons.dart';
import '../../widgets/route_paint.dart';
import '../summary/trip_summary_screen.dart';

/// Private trip log, grouped by month with per-month totals.
class TripLogScreen extends StatelessWidget {
  const TripLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Row(
                children: [
                  EddyCircleButton(
                    semanticLabel: 'Back',
                    onPressed: Get.back,
                    child: const BackGlyph(),
                  ),
                  const SizedBox(width: 12),
                  Text('Trip log', style: EddyText.screenTitle(c)),
                ],
              ),
            ),
            Expanded(
              child: ValueListenableBuilder<Box<PaddleTrip>>(
                valueListenable:
                    Hive.box<PaddleTrip>('tripBox').listenable(),
                builder: (context, box, _) {
                  final trips = box.values.toList()
                    ..sort((a, b) => b.date.compareTo(a.date));
                  if (trips.isEmpty) return _empty(c);

                  final groups = <String, List<PaddleTrip>>{};
                  for (final t in trips) {
                    final key = DateFormat('MMMM yyyy').format(t.date);
                    groups.putIfAbsent(key, () => []).add(t);
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [
                      for (final entry in groups.entries) ...[
                        _monthHeader(c, entry.key, entry.value),
                        for (final trip in entry.value)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _TripRow(trip: trip),
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _monthHeader(EddyColors c, String month, List<PaddleTrip> trips) {
    final totalMiles =
        trips.fold<double>(0, (sum, t) => sum + t.distanceMiles);
    final n = trips.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 8, 2, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            month.split(' ').first.toUpperCase(),
            style: EddyText.label(c),
          ),
          const Spacer(),
          Text(
            '$n paddle${n == 1 ? '' : 's'} · '
            '${totalMiles.toStringAsFixed(1)} mi',
            style: EddyText.data(c),
          ),
        ],
      ),
    );
  }

  Widget _empty(EddyColors c) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('No paddles yet', style: EddyText.bodyStrong(c)),
            const SizedBox(height: 4),
            Text(
              'Start a paddle from the map and it will land here. '
              'Trips are private to you.',
              style: EddyText.small(c),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  final PaddleTrip trip;

  const _TripRow({required this.trip});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isToday = DateUtils.isSameDay(trip.date, DateTime.now());
    final when = isToday
        ? 'Today, ${DateFormat('HH:mm').format(trip.date)}'
        : DateFormat('EEE d MMM, HH:mm').format(trip.date);

    return Material(
      color: c.surfaceRaised,
      borderRadius: BorderRadius.circular(EddyRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(EddyRadius.md),
        onTap: () => Get.to(() => TripSummaryScreen(trip: trip)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(EddyRadius.md),
            border: Border.all(color: c.line),
          ),
          child: Row(
            children: [
              RouteSparkline(route: trip.route),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.spotName, style: EddyText.bodyStrong(c)),
                    const SizedBox(height: 2),
                    Text(when, style: EddyText.small(c)),
                  ],
                ),
              ),
              Text(
                '${trip.distanceMiles.toStringAsFixed(1)} mi\n'
                '${trip.durationLabel}',
                style: EddyText.dataM(c),
                textAlign: TextAlign.right,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
