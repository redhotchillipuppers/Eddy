import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../data/models/launch_spot.dart';
import '../../../data/services/spot_repository.dart';
import '../../widgets/eddy_map.dart';
import '../../widgets/eddy_pin.dart';
import '../spot/spot_sheet.dart';

/// Search launch spots by name or area; picking one flies the map there and
/// opens its detail sheet.
Future<void> showSearchSheet(BuildContext context, {EddyMapController? map}) async {
  final spot = await showModalBottomSheet<LaunchSpot>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.scrim,
    useSafeArea: true,
    builder: (_) => const SearchSheet(),
  );
  if (spot != null && context.mounted) {
    // Fly while the spot sheet is up, so closing it lands on the spot rather
    // than wherever the camera happened to be.
    if (map != null && map.isLive) {
      unawaited(map.flyToSpot(spot));
    }
    await showSpotSheet(context, spot);
  }
}

class SearchSheet extends StatefulWidget {
  const SearchSheet({super.key});

  @override
  State<SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<SearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = _query.toLowerCase();
    final results = SpotRepository.instance.spots
        .where((s) =>
            q.isEmpty ||
            s.name.toLowerCase().contains(q) ||
            s.area.toLowerCase().contains(q))
        .toList();
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.72),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(EddyRadius.sheet)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              style: EddyText.body(c),
              decoration: InputDecoration(
                hintText: 'Search launch spots',
                hintStyle: EddyText.body(c).copyWith(color: c.ink3),
                prefixIcon: Icon(Icons.search, size: 20, color: c.ink2),
                filled: true,
                fillColor: c.surfaceRaised,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide(color: c.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide(color: c.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide(color: c.brand, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: results.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        'No spots match "$_query"',
                        style: EddyText.body(c).copyWith(color: c.ink3),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: results.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: c.line),
                      itemBuilder: (context, i) => _row(context, results[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, LaunchSpot spot) {
    final c = context.colors;
    return InkWell(
      onTap: () => Navigator.of(context).pop(spot),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            EddyPin(hazard: spot.hazardState, freshness: spot.freshness, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(spot.name, style: EddyText.bodyStrong(c)),
                  const SizedBox(height: 2),
                  Text(spot.area, style: EddyText.small(c)),
                ],
              ),
            ),
            Text('${spot.distanceMiles} mi', style: EddyText.dataM(c)),
          ],
        ),
      ),
    );
  }
}
