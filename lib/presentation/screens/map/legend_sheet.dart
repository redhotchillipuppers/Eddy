import 'package:flutter/material.dart';

import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../data/models/spot_enums.dart';
import '../../widgets/eddy_buttons.dart';
import '../../widgets/eddy_pin.dart';

/// The pin key: every combination of hazard state and freshness.
Future<void> showLegendSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    builder: (_) => const LegendSheet(),
  );
}

class LegendSheet extends StatelessWidget {
  const LegendSheet({super.key});

  static const _rows = [
    (HazardState.ok, 'No known hazards'),
    (HazardState.caution, 'Caution'),
    (HazardState.warning, 'Warning'),
    (HazardState.noData, 'No data'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(EddyRadius.sheet)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 24 + bottomPad),
      child: SingleChildScrollView(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text('Reading the pins',
                    style: EddyText.sheetTitle(c),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              EddyCircleButton.close(
                  onPressed: () => Navigator.of(context).pop()),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Colour is the hazard state. Fade and the small dot show how '
            'fresh that information is.',
            style: EddyText.small(c),
          ),
          const SizedBox(height: 16),
          Table(
            columnWidths: const {
              0: FixedColumnWidth(96),
              1: FlexColumnWidth(),
              2: FlexColumnWidth(),
              3: FlexColumnWidth(),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  _colHeader(c, '< 12 H'),
                  _colHeader(c, 'THIS WEEK'),
                  _colHeader(c, 'OLDER'),
                ],
              ),
              for (final (hazard, label) in _rows)
                TableRow(
                  children: [
                    Text(
                      label,
                      style: EddyText.small(c)
                          .copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    for (final fr in Freshness.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Center(
                          child: EddyPin(hazard: hazard, freshness: fr),
                        ),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Solid dot — someone checked in the last 12 hours. Hollow dot — '
            'this week. Faded, no dot — older; treat it as background '
            'knowledge, not news.',
            style: EddyText.caption(c),
          ),
        ],
      )),
    );
  }

  Widget _colHeader(EddyColors c, String label) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: EddyText.ui,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.08 * 10,
            color: c.ink3,
          ),
          maxLines: 1,
        ),
      ),
    );
  }
}
