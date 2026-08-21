import '../models/launch_spot.dart';
import '../models/spot_enums.dart';
import '../models/spot_report.dart';

/// Seeded spot data for the Cornwall demo region.
///
/// [LaunchSpot.lat]/[LaunchSpot.lng] are what the real map draws from. These
/// seeded values are approximate — good enough to land the pin on the right
/// stretch of water, not surveyed. Verify each one against aerial or OS imagery
/// before this region ships, and replace this whole class with Firestore.
///
/// `mapX`/`mapY` are fractions of the schematic map's 393x852 design space, and
/// only matter for the token-less schematic fallback.
class SpotRepository {
  SpotRepository._();
  static final SpotRepository instance = SpotRepository._();

  static const _designW = 393.0;
  static const _designH = 852.0;

  final List<LaunchSpot> spots = [
    LaunchSpot(
      id: 'wadebridge',
      name: 'Wadebridge Slipway',
      area: 'Camel Estuary · Cornwall',
      distanceMiles: 1.2,
      waterType: WaterType.sea,
      hazardState: HazardState.ok,
      freshness: Freshness.fresh,
      updatedLabel: 'updated 2 h ago',
      lat: 50.5157,
      lng: -4.8330,
      mapX: 168 / _designW,
      mapY: 560 / _designH,
      photoLabels: ['slip at half tide', '+4 photos'],
      accessRows: const [
        KeyValueRow('Parking', 'Free car park, 80 m (Egloshayle Rd)'),
        KeyValueRow('Carry', '80 m on a firm path'),
        KeyValueRow('Launch surface', 'Concrete slip, algae below half tide'),
        KeyValueRow('Height barrier', 'None'),
      ],
      hazardNotes: const [
        'Strong ebb stream under the old bridge on spring tides',
        'Moored boats midstream through summer — keep to the edges',
      ],
      licensing: 'Tidal water — no licence needed below Polbrock Bridge.',
      facilityRows: const [
        KeyValueRow('Toilets', 'Yes — 24 h, by the car park'),
        KeyValueRow('Café', 'Seasonal, Mar–Oct'),
        KeyValueRow('Rinse tap', 'No'),
      ],
      recordedCount: 9,
      conditions: const Conditions(
        windMph: 12,
        gustMph: 18,
        windDirection: 'SW',
        tide: TideInfo(
          state: 'Tide falling',
          lowTime: '15:42',
          lowHeightM: 0.8,
          highTime: '21:58',
          highHeightM: 6.9,
          nowT: 0.47,
        ),
        gauge: GaugeInfo(
          levelM: 0.42,
          trend: 'steady',
          station: 'Camel at Denby',
          normalRange: 'normal 0.3–0.7',
        ),
      ),
    ),
    LaunchSpot(
      id: 'padstow',
      name: 'Padstow Harbour',
      area: 'Camel Estuary · Cornwall',
      distanceMiles: 5.6,
      waterType: WaterType.sea,
      hazardState: HazardState.caution,
      freshness: Freshness.thisWeek,
      updatedLabel: 'updated 3 days ago',
      lat: 50.5407,
      lng: -4.9366,
      mapX: 88 / _designW,
      mapY: 636 / _designH,
      photoLabels: ['harbour steps'],
      recordedCount: 3,
      conditions: const Conditions(
        windMph: 9,
        gustMph: 14,
        windDirection: 'SW',
        windIsForecastOnly: true,
      ),
    ),
    LaunchSpot(
      id: 'rock-ferry',
      name: 'Rock Ferry Slip',
      area: 'Camel Estuary · Cornwall',
      distanceMiles: 6.1,
      waterType: WaterType.sea,
      hazardState: HazardState.ok,
      freshness: Freshness.fresh,
      updatedLabel: 'updated 5 h ago',
      lat: 50.5375,
      lng: -4.9280,
      mapX: 128 / _designW,
      mapY: 664 / _designH,
      photoLabels: ['slip at low water'],
      recordedCount: 4,
      conditions: const Conditions(
        windMph: 9,
        gustMph: 14,
        windDirection: 'SW',
        windIsForecastOnly: true,
      ),
    ),
    LaunchSpot(
      id: 'tregunna',
      name: 'Tregunna Bank',
      area: 'Camel Estuary · Cornwall',
      distanceMiles: 3.4,
      waterType: WaterType.sea,
      hazardState: HazardState.noData,
      freshness: Freshness.older,
      updatedLabel: 'last note 3 wks ago',
      lat: 50.5262,
      lng: -4.8737,
      mapX: 150 / _designW,
      mapY: 610 / _designH,
      photoLabels: ['muddy foreshore'],
      recordedCount: 2,
      conditions: const Conditions(
        windMph: 9,
        gustMph: 14,
        windDirection: 'SW',
        windIsForecastOnly: true,
      ),
    ),
    LaunchSpot(
      id: 'golitha',
      name: 'Golitha Put-in',
      area: 'River Fowey · Cornwall',
      distanceMiles: 12.8,
      waterType: WaterType.river,
      hazardState: HazardState.warning,
      freshness: Freshness.fresh,
      updatedLabel: 'updated 1 h ago',
      lat: 50.4790,
      lng: -4.4600,
      mapX: 250 / _designW,
      mapY: 300 / _designH,
      photoLabels: ['put-in above the falls'],
      recordedCount: 3,
      conditions: const Conditions(
        windMph: 7,
        gustMph: 12,
        windDirection: 'SW',
        windIsForecastOnly: true,
      ),
    ),
    LaunchSpot(
      id: 'polbrock',
      name: 'Polbrock Bridge',
      area: 'River Camel · Cornwall',
      distanceMiles: 4.2,
      waterType: WaterType.river,
      hazardState: HazardState.ok,
      freshness: Freshness.older,
      updatedLabel: 'last note 2 wks ago',
      lat: 50.4938,
      lng: -4.7912,
      mapX: 226 / _designW,
      mapY: 120 / _designH,
      photoLabels: ['bridge pool'],
      recordedCount: 2,
      conditions: const Conditions(
        windMph: 9,
        gustMph: 14,
        windDirection: 'SW',
        windIsForecastOnly: true,
      ),
    ),
    LaunchSpot(
      id: 'siblyback',
      name: 'Siblyback Lake',
      area: 'Reservoir · SW Lakes Trust',
      distanceMiles: 8.4,
      waterType: WaterType.lake,
      hazardState: HazardState.noData,
      freshness: Freshness.older,
      updatedLabel: 'last note 3 wks ago',
      lat: 50.5108,
      lng: -4.4536,
      mapX: 336 / _designW,
      mapY: 168 / _designH,
      photoLabels: ['north shore beach'],
      recordedCount: 2,
      conditions: const Conditions(
        windMph: 9,
        gustMph: 14,
        windDirection: 'SW',
        windIsForecastOnly: true,
      ),
    ),
  ];

  LaunchSpot byId(String id) => spots.firstWhere((s) => s.id == id);

  /// Seed reports for the rich demo spot. User-posted reports come from Hive
  /// and are merged in front of these.
  List<SpotReport> seedReports(String spotId) {
    if (spotId != 'wadebridge') return const [];
    final now = DateTime.now();
    return [
      SpotReport(
        spotId: spotId,
        type: ReportType.conditions,
        note:
            'Flat calm early, breeze picked up about ten. Easy launch an hour either side of high.',
        photoLabel: 'photo — glassy water at the slip',
        author: 'Sam K.',
        postedAt: now.subtract(const Duration(hours: 2)),
      ),
      SpotReport(
        spotId: spotId,
        type: ReportType.obstruction,
        note: 'Tree down just upstream of the bridge, passable river left.',
        author: 'Ellie R.',
        postedAt: now.subtract(const Duration(days: 1)),
      ),
      SpotReport(
        spotId: spotId,
        type: ReportType.access,
        note: 'Car park machine is card-only now.',
        author: 'Priya M.',
        postedAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  /// Gap prompts for the sparse sheet.
  static const gapPrompts = [
    ('Where do you park?', 'Parking'),
    ('How far is the carry?', 'Carry'),
    ('What do you launch off?', 'Surface'),
    ('Licence needed here?', 'Licensing'),
    ('Toilets or a café nearby?', 'Facilities'),
  ];
}
