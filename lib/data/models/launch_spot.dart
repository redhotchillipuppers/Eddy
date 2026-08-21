import 'spot_enums.dart';

class KeyValueRow {
  final String k;
  final String v;
  const KeyValueRow(this.k, this.v);
}

/// Live conditions for a spot. Tide and gauge are nullable — most spots only
/// have a wind forecast, and the sparse sheet says so explicitly.
class Conditions {
  final double windMph;
  final double gustMph;
  final String windDirection;
  final bool windIsForecastOnly;
  final TideInfo? tide;
  final GaugeInfo? gauge;

  const Conditions({
    required this.windMph,
    required this.gustMph,
    required this.windDirection,
    this.windIsForecastOnly = false,
    this.tide,
    this.gauge,
  });
}

class TideInfo {
  final String state; // e.g. "Tide falling"
  final String lowTime;
  final double lowHeightM;
  final String highTime;
  final double highHeightM;

  /// 0..1 position of "now" along the displayed tide curve.
  final double nowT;

  const TideInfo({
    required this.state,
    required this.lowTime,
    required this.lowHeightM,
    required this.highTime,
    required this.highHeightM,
    required this.nowT,
  });
}

class GaugeInfo {
  final double levelM;
  final String trend; // "steady", "rising", "falling"
  final String station;
  final String normalRange;

  const GaugeInfo({
    required this.levelM,
    required this.trend,
    required this.station,
    required this.normalRange,
  });
}

/// A launch spot. Sparse spots simply have most of this unset — the sheet
/// renders the sparse layout when [isRich] is false.
class LaunchSpot {
  final String id;
  final String name;
  final String area; // "Camel Estuary · Cornwall"
  final double distanceMiles;
  final WaterType waterType;
  final HazardState hazardState;
  final Freshness freshness;
  final String updatedLabel; // "updated 2 h ago" / "last note 3 wks ago"

  /// Real-world position, WGS84 decimal degrees. This is what the map draws
  /// from, and what a "spots near me" query will filter on.
  final double lat;
  final double lng;

  /// Fractional position on the schematic region map (0..1 of 393x852).
  ///
  /// Only used by the schematic fallback, which renders when no Mapbox token is
  /// configured — token-less checkouts and widget tests. Real builds ignore it.
  final double mapX;
  final double mapY;

  final List<String> photoLabels;
  final List<KeyValueRow> accessRows;
  final List<String> hazardNotes;
  final String? licensing;
  final List<KeyValueRow> facilityRows;
  final Conditions conditions;

  /// Of the 9 recordable things (parking, carry, surface, height barrier,
  /// hazards, licensing, toilets, café, rinse tap), how many are recorded.
  final int recordedCount;
  static const int recordableTotal = 9;

  const LaunchSpot({
    required this.id,
    required this.name,
    required this.area,
    required this.distanceMiles,
    required this.waterType,
    required this.hazardState,
    required this.freshness,
    required this.updatedLabel,
    required this.lat,
    required this.lng,
    required this.mapX,
    required this.mapY,
    required this.conditions,
    this.photoLabels = const [],
    this.accessRows = const [],
    this.hazardNotes = const [],
    this.licensing,
    this.facilityRows = const [],
    this.recordedCount = 2,
  });

  bool get isRich => accessRows.isNotEmpty;
}
