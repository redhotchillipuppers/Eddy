import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../../../core/theme/eddy_colors.dart';
import '../../../core/theme/eddy_text.dart';
import '../../../core/theme/eddy_theme.dart';
import '../../../data/models/launch_spot.dart';
import '../../../data/models/spot_enums.dart';
import '../../../data/services/map_home_store.dart';
import '../../../data/services/spot_repository.dart';
import '../../widgets/eddy_map.dart';
import '../../widgets/glass_panel.dart';
import '../log/trip_log_screen.dart';
import '../spot/spot_sheet.dart';
import '../tracking/tracking_screen.dart';
import 'layers_sheet.dart';
import 'legend_sheet.dart';
import 'search_sheet.dart';
import 'settings_sheet.dart';

/// Home: the map. Pins encode hazard (colour) and freshness (fade + dot).
/// Search, filter, layer, locate-me, pin key, and the two bottom actions —
/// minimal chrome, everything else lives in sheets.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _filters = ['All', 'Sea', 'River', 'Lake'];
  String _filter = 'All';

  final EddyMapController _map = EddyMapController();

  bool _matches(LaunchSpot spot) {
    switch (_filter) {
      case 'Sea':
        return spot.waterType == WaterType.sea;
      case 'River':
        return spot.waterType == WaterType.river;
      case 'Lake':
        return spot.waterType == WaterType.lake;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final spots = SpotRepository.instance.spots.where(_matches).toList();

    return Scaffold(
      backgroundColor: c.land,
      body: Stack(
        fit: StackFit.expand,
        children: [
          EddyMap(
            spots: spots,
            controller: _map,
            onSpotTap: (spot) => showSpotSheet(context, spot),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 6),
                  _searchBar(c),
                  const SizedBox(height: 10),
                  _filterRow(c),
                  const Spacer(),
                  Row(
                    children: [
                      _pinKeyChip(c),
                      const Spacer(),
                      _layersButton(c),
                      const SizedBox(width: 10),
                      _locateButton(c),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _bottomActions(c),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar(EddyColors c) {
    return GlassPanel(
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => showSearchSheet(context, map: _map),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            children: [
              Icon(Icons.search, size: 20, color: c.ink2),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search launch spots',
                  style: EddyText.body(c).copyWith(color: c.ink3),
                ),
              ),
              GestureDetector(
                onTap: () => showSettingsSheet(context),
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration:
                      BoxDecoration(shape: BoxShape.circle, color: c.brand),
                  child: Text(
                    'S',
                    style: TextStyle(
                      fontFamily: EddyText.ui,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.brandInk,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterRow(EddyColors c) {
    return Row(
      children: [
        for (final f in _filters) ...[
          _filterChip(c, f),
          const SizedBox(width: 8),
        ],
      ],
    );
  }

  Widget _filterChip(EddyColors c, String label) {
    final selected = _filter == label;
    if (selected) {
      return Material(
        color: c.brand,
        shape: StadiumBorder(side: BorderSide(color: c.brand)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => setState(() => _filter = label),
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: EddyText.ui,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.brandInk,
              ),
            ),
          ),
        ),
      );
    }
    return GlassPanel(
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => setState(() => _filter = label),
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 15),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: EddyText.ui,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _pinKeyChip(EddyColors c) {
    return GlassPanel(
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => showLegendSheet(context),
        child: Container(
          height: kEddyMinHit,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.hazardOk,
                  border: Border.all(color: c.surfaceRaised, width: 2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Pin key',
                style: TextStyle(
                  fontFamily: EddyText.ui,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.ink2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _layersButton(EddyColors c) {
    return SizedBox(
      width: 52,
      height: 52,
      child: GlassPanel(
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => showLayersSheet(context),
          child: Semantics(
            label: 'Map layer',
            button: true,
            child: Icon(Icons.layers_outlined, size: 22, color: c.brand),
          ),
        ),
      ),
    );
  }

  Widget _locateButton(EddyColors c) {
    return SizedBox(
      width: 52,
      height: 52,
      child: GlassPanel(
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _locateMe,
          child: Semantics(
            label: 'Centre on my location',
            button: true,
            child: Icon(Icons.my_location, size: 22, color: c.brand),
          ),
        ),
      ),
    );
  }

  Future<void> _locateMe() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (!mounted) return;
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Location permission is needed to find you.')),
      );
      return;
    }

    // The schematic fallback has no camera to move, so say so rather than
    // silently doing nothing.
    if (!_map.isLive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Map is unavailable in this build.')),
      );
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      await _map.flyTo(position.latitude, position.longitude, zoom: 13.5);
      // Remember it, so the next cold start opens here instead of the seeded
      // demo region.
      await MapHomeStore.save(position.latitude, position.longitude);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not get a location fix yet.')),
      );
    }
  }

  Widget _bottomActions(EddyColors c) {
    return Row(
      children: [
        Expanded(
          flex: 10,
          child: SizedBox(
            height: 56,
            child: GlassPanel(
              borderRadius: BorderRadius.circular(EddyRadius.lg),
              child: InkWell(
                borderRadius: BorderRadius.circular(EddyRadius.lg),
                onTap: () => Get.to(() => const TripLogScreen()),
                child: Center(
                  child: Text(
                    'Trip log',
                    style: EddyText.buttonSecondary(c, size: 16),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 14,
          child: SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: () =>
                  startPaddleAt(SpotRepository.instance.spots.first),
              style: FilledButton.styleFrom(
                backgroundColor: c.brand,
                foregroundColor: c.brandInk,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(EddyRadius.lg),
                ),
                textStyle: EddyText.buttonPrimary(c),
              ),
              child: const Text('Start paddle'),
            ),
          ),
        ),
      ],
    );
  }
}
