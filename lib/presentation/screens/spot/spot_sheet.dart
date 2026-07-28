import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../data/models/launch_spot.dart';
import '../../../data/models/spot_enums.dart';
import '../../../data/models/spot_report.dart';
import '../../../data/services/spot_repository.dart';
import '../../widgets/conditions_panel.dart';
import '../../widgets/dashed_border.dart';
import '../../widgets/eddy_buttons.dart';
import '../../widgets/photo_placeholder.dart';
import '../../widgets/report_card.dart';
import '../../widgets/section_block.dart';
import '../report/report_composer_screen.dart';
import '../tracking/tracking_screen.dart';

/// Opens the spot detail sheet. One component for both states: a
/// well-documented spot gets the rich layout, a barely-known one gets the
/// sparse layout with a completeness ring and prompts to fill the gaps.
Future<void> showSpotSheet(BuildContext context, LaunchSpot spot) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    useSafeArea: true,
    builder: (_) => SpotSheet(spot: spot),
  );
}

class SpotSheet extends StatelessWidget {
  final LaunchSpot spot;

  const SpotSheet({super.key, required this.spot});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final media = MediaQuery.of(context);
    final maxHeight =
        media.size.height - (spot.isRich ? 96 : 180) + media.padding.bottom;

    return ClipRRect(
      borderRadius:
          const BorderRadius.vertical(top: Radius.circular(EddyRadius.sheet)),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        color: c.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetHeader(spot: spot),
            Flexible(
              child: ListView(
                shrinkWrap: !spot.isRich,
                padding: EdgeInsets.fromLTRB(
                    20, 16, 20, 32 + media.padding.bottom),
                children: [
                  if (spot.isRich)
                    ..._richBody(context)
                  else
                    ..._sparseBody(context),
                  const SizedBox(height: EddySpace.x1),
                  Row(
                    children: [
                      Expanded(
                        child: EddySecondaryButton(
                          label: 'Post a report',
                          onPressed: () => _openReport(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: EddyPrimaryButton(
                          label: 'Paddle here',
                          onPressed: () => _startPaddle(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _richBody(BuildContext context) {
    final c = context.colors;
    return [
      Row(
        children: [
          Expanded(
            flex: 16,
            child: PhotoPlaceholder(
                label: 'photo — ${spot.photoLabels.first}', height: 120),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 10,
            child: PhotoPlaceholder(
                label: spot.photoLabels.length > 1
                    ? spot.photoLabels[1]
                    : 'photos',
                height: 120),
          ),
        ],
      ),
      const SizedBox(height: EddySpace.x4),
      ConditionsPanel(conditions: spot.conditions),
      const SizedBox(height: EddySpace.x4),
      SectionBlock(
        label: 'Access',
        children: [
          for (final row in spot.accessRows) SectionRow.from(row),
        ],
      ),
      const SizedBox(height: EddySpace.x4),
      Container(
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(EddyRadius.lg),
          border: Border.all(color: c.line),
        ),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Text('HAZARDS TO KNOW', style: EddyText.label(c)),
            ),
            for (final note in spot.hazardNotes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(note,
                    style: EddyText.rowValue(c).copyWith(height: 1.5)),
              ),
            const SizedBox(height: 6),
            Text(
              'Durable, community-maintained. Live warnings appear in the '
              'status bar above.',
              style: EddyText.caption(c),
            ),
          ],
        ),
      ),
      const SizedBox(height: EddySpace.x4),
      if (spot.licensing != null) ...[
        SectionBlock(
          label: 'Licensing',
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(spot.licensing!,
                  style: EddyText.rowValue(c).copyWith(height: 1.5)),
            ),
          ],
        ),
        const SizedBox(height: EddySpace.x4),
      ],
      SectionBlock(
        label: 'Facilities',
        children: [
          for (final row in spot.facilityRows) SectionRow.from(row),
        ],
      ),
      const SizedBox(height: EddySpace.x4),
      _ReportsSection(spot: spot),
      const SizedBox(height: EddySpace.x1),
    ];
  }

  List<Widget> _sparseBody(BuildContext context) {
    return [
      PhotoPlaceholder(
        label: 'the one photo — ${spot.photoLabels.firstOrNull ?? 'launch area'}',
        height: 140,
      ),
      const SizedBox(height: EddySpace.x4),
      _CompletenessCard(spot: spot),
      const SizedBox(height: EddySpace.x4),
      SectionBlock(
        label: 'Help fill the gaps',
        children: [
          for (final (q, hint) in SpotRepository.gapPrompts)
            _GapRow(question: q, hint: hint),
        ],
      ),
      const SizedBox(height: EddySpace.x4),
      ConditionsPanel(conditions: spot.conditions),
      const SizedBox(height: EddySpace.x4),
      _NoReportsYet(spot: spot),
      const SizedBox(height: EddySpace.x1),
    ];
  }

  void _openReport(BuildContext context) {
    Navigator.of(context).pop();
    Get.to(() => ReportComposerScreen(spot: spot));
  }

  void _startPaddle(BuildContext context) {
    Navigator.of(context).pop();
    startPaddleAt(spot);
  }
}

class _SheetHeader extends StatelessWidget {
  final LaunchSpot spot;

  const _SheetHeader({required this.spot});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: c.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(spot.name, style: EddyText.title(c)),
                    const SizedBox(height: 4),
                    Text(
                      '${spot.area} · ${spot.distanceMiles} mi away',
                      style: EddyText.secondary(c),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              EddyCircleButton.close(
                  onPressed: () => Navigator.of(context).pop()),
            ],
          ),
          const SizedBox(height: 12),
          _StatusLine(spot: spot),
        ],
      ),
    );
  }
}

/// The live hazard status line: dot in the hazard colour + state + age.
class _StatusLine extends StatelessWidget {
  final LaunchSpot spot;

  const _StatusLine({required this.spot});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (spot.hazardState) {
      HazardState.ok => c.hazardOk,
      HazardState.caution => c.hazardWarn,
      HazardState.warning => c.hazardAlert,
      HazardState.noData => c.hazardNone,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(EddyRadius.sm),
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              spot.hazardState.statusLabel,
              style: EddyText.rowValue(c)
                  .copyWith(fontWeight: FontWeight.w600, height: 1.0),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(spot.updatedLabel,
              style: EddyText.data(c), maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _CompletenessCard extends StatelessWidget {
  final LaunchSpot spot;

  const _CompletenessCard({required this.spot});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(EddyRadius.lg),
        border: Border.all(color: c.line),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: CustomPaint(
              painter: _RingPainter(
                track: c.line,
                fill: c.brand,
                fraction: spot.recordedCount / LaunchSpot.recordableTotal,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${spot.recordedCount} of ${LaunchSpot.recordableTotal} '
                  'things recorded',
                  style: EddyText.bodyStrong(c),
                ),
                const SizedBox(height: 2),
                Text(
                  'You know this water? A minute of your knowledge helps the '
                  'next paddler.',
                  style: EddyText.small(c),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final Color track;
  final Color fill;
  final double fraction;

  _RingPainter({required this.track, required this.fill, required this.fraction});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 4;
    final trackPaint = Paint()
      ..color = track
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, trackPaint);
    final fillPaint = Paint()
      ..color = fill
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159265 / 2,
      2 * 3.14159265 * fraction,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.fill != fill || old.track != track;
}

class _GapRow extends StatelessWidget {
  final String question;
  final String hint;

  const _GapRow({required this.question, required this.hint});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Contribution flow coming soon — thank you!')),
        );
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: c.brand, width: 1.5),
              ),
              child: Text(
                '+',
                style: TextStyle(
                  fontFamily: EddyText.ui,
                  fontSize: 16,
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  color: c.brand,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(question,
                  style: EddyText.bodyStrong(c)
                      .copyWith(fontWeight: FontWeight.w500)),
            ),
            Text(hint, style: EddyText.small(c).copyWith(color: c.ink3)),
          ],
        ),
      ),
    );
  }
}

class _NoReportsYet extends StatelessWidget {
  final LaunchSpot spot;

  const _NoReportsYet({required this.spot});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ValueListenableBuilder<Box<SpotReport>>(
      valueListenable: Hive.box<SpotReport>('reportBox').listenable(),
      builder: (context, box, _) {
        final posted = box.values
            .where((r) => r.spotId == spot.id)
            .toList()
          ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
        if (posted.isNotEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final r in posted)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ReportCard(report: r),
                ),
            ],
          );
        }
        return DashedBorderBox(
          color: c.line,
          radius: EddyRadius.lg,
          strokeWidth: 1,
          child: Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Column(
              children: [
                Text('No reports yet', style: EddyText.bodyStrong(c)),
                const SizedBox(height: 4),
                Text('Paddled here? Leave the first one.',
                    style: EddyText.small(c)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReportsSection extends StatelessWidget {
  final LaunchSpot spot;

  const _ReportsSection({required this.spot});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ValueListenableBuilder<Box<SpotReport>>(
      valueListenable: Hive.box<SpotReport>('reportBox').listenable(),
      builder: (context, box, _) {
        final posted = box.values
            .where((r) => r.spotId == spot.id)
            .toList()
          ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
        final all = [...posted, ...SpotRepository.instance.seedReports(spot.id)];
        final thisWeek = all
            .where((r) =>
                DateTime.now().difference(r.postedAt) <
                const Duration(days: 7))
            .length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 4, 2, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('RECENT REPORTS', style: EddyText.label(c)),
                  const Spacer(),
                  Text('$thisWeek this week', style: EddyText.caption(c)),
                ],
              ),
            ),
            for (final r in all)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ReportCard(report: r),
              ),
          ],
        );
      },
    );
  }
}
