import 'dart:math' as math;

/// Everything about the map that is configuration rather than behaviour:
/// tokens, style URIs, layer ids, camera limits and the OS gate.
///
/// Deliberately plain Dart with no Mapbox import, so the camera maths stays
/// unit-testable without the plugin. Style URIs are Mapbox's documented public
/// style ids, copied as strings rather than pulled from `MapboxStyles`.
class MapConfig {
  MapConfig._();

  // ---------------------------------------------------------------------------
  // Credentials
  // ---------------------------------------------------------------------------

  /// Public token (`pk.…`), supplied at build time:
  ///   flutter run --dart-define MAPBOX_ACCESS_TOKEN=pk.xxx
  ///
  /// Never commit a token. A secret (`sk.…`) token is not needed for this
  /// package — the released Android artefacts come from an unauthenticated
  /// Maven repo the plugin adds itself.
  static const accessToken = String.fromEnvironment('MAPBOX_ACCESS_TOKEN');

  /// When false the map degrades to the schematic region map rather than
  /// throwing. Keeps widget tests and token-less checkouts working.
  static bool get hasToken => accessToken.startsWith('pk.');

  // ---------------------------------------------------------------------------
  // Styles
  // ---------------------------------------------------------------------------

  /// A single Mapbox Studio style holding all three basemaps as layers.
  ///
  /// This is the cheap path and the destination: with one style loaded,
  /// switching layers is a visibility toggle, so nothing is re-downloaded and
  /// no annotations are torn down. Until this style exists, the app falls back
  /// to swapping between the stock styles below, which works but reloads.
  ///   flutter run --dart-define EDDY_MAP_STYLE_URI=mapbox://styles/you/abc123
  static const combinedStyleUri = String.fromEnvironment('EDDY_MAP_STYLE_URI');

  static bool get hasCombinedStyle =>
      combinedStyleUri.startsWith('mapbox://styles/');

  /// Set when the combined style is built on Mapbox Standard, so light/dark can
  /// be driven by the style's `lightPreset` import config instead of a reload.
  static const combinedStyleUsesStandard =
      bool.fromEnvironment('EDDY_MAP_STYLE_IS_STANDARD', defaultValue: true);

  /// Stock fallbacks. Outdoors carries contours and footpaths, which is the
  /// closest stock style to what a paddler wants.
  static const stockPlainLightStyle = 'mapbox://styles/mapbox/outdoors-v12';
  static const stockPlainDarkStyle = 'mapbox://styles/mapbox/dark-v11';
  static const stockSatelliteStyle =
      'mapbox://styles/mapbox/satellite-streets-v12';

  /// Layer and source ids inside the combined style. Keep these in sync with
  /// the layer names in Studio.
  static const satelliteLayerId = 'eddy-satellite';
  static const osLayerId = 'eddy-os';
  static const osSourceId = 'eddy-os-source';

  /// Import id of the basemap in a Standard-based style.
  static const standardImportId = 'basemap';

  // ---------------------------------------------------------------------------
  // Ordnance Survey (deferred — see SETUP-MAPBOX.md)
  // ---------------------------------------------------------------------------

  /// Master switch for the OS layer. Off by default: OS tiles are billed per
  /// request against the OS Data Hub's monthly credit, so this layer is
  /// expected to sit behind a subscription rather than ship to everyone.
  static const osEnabled =
      bool.fromEnvironment('EDDY_OS_ENABLED', defaultValue: false);

  static const osApiKey = String.fromEnvironment('OS_API_KEY');

  /// OS Maps API, raster ZXY, Web Mercator. `Outdoor_3857` is the leisure
  /// styling — slipways, parking, footpaths.
  static const _osTileTemplate =
      'https://api.os.uk/maps/raster/v1/zxy/Outdoor_3857/{z}/{x}/{y}.png?key=';

  static String? get osTileUrl =>
      osApiKey.isEmpty ? null : '$_osTileTemplate$osApiKey';

  static bool get osAvailable => osEnabled && osTileUrl != null;

  /// OS licensing requires visible acknowledgement wherever OS data is shown.
  static String get osAttribution =>
      'Contains OS data © Crown copyright and database rights '
      '${DateTime.now().year}';

  /// OS Maps API tile coverage. Below [osMinZoom] there is no leisure tile, and
  /// the app's own zoom floor sits above it anyway.
  static const osMinZoom = 7.0;
  static const osMaxZoom = 16.0;

  // ---------------------------------------------------------------------------
  // Camera
  // ---------------------------------------------------------------------------

  /// The widest view a paddler ever needs, measured across the screen.
  ///
  /// Generous — 50 km covers a whole coastline's worth of options — but it
  /// stops the map being pinched out to the Atlantic, which is both useless to
  /// a paddler and the single cheapest way to burn tiles on a metered layer.
  static const maxSpanKm = 50.0;

  static const maxZoom = 19.0;

  /// Opening view: the Camel Estuary, the seeded demo region.
  static const homeLat = 50.532;
  static const homeLng = -4.872;
  static const homeZoom = 10.6;

  /// Zoom used when flying to a single spot.
  static const spotZoom = 14.5;

  /// Zoom used when opening on, or flying to, the paddler's own position.
  /// Closer than the region view — about 8 km across a phone screen, so nearby
  /// launch spots are visible without hiding where you actually are.
  static const locateZoom = 12.5;

  /// Great Britain and Ireland, generously boxed. Panning is confined here, so
  /// a stray fling cannot request tiles for the whole planet.
  static const boundsSouthLat = 49.0;
  static const boundsNorthLat = 61.5;
  static const boundsWestLng = -11.5;
  static const boundsEastLng = 2.5;

  /// Room at the bottom of the map for Mapbox's logo and attribution to sit
  /// clear of the Trip log / Start paddle row.
  static const ornamentBottomMargin = 86.0;

  /// Multiplier applied to the rendered pin bitmap. The bitmap is drawn at the
  /// device pixel ratio, so 1.0 should be correct — if pins look consistently
  /// too big or too small on device, this is the one number to change.
  static const pinIconScale = 1.0;

  /// Whether a position falls inside the app's pan box.
  ///
  /// Used before moving the camera to a location fix: the camera is confined to
  /// [boundsSouthLat]..[boundsNorthLat] and [boundsWestLng]..[boundsEastLng], so
  /// flying to a point outside it would clamp to the edge of the box and show a
  /// view that is neither the paddler's location nor anywhere useful.
  static bool containsPoint(double lat, double lng) =>
      lat >= boundsSouthLat &&
      lat <= boundsNorthLat &&
      lng >= boundsWestLng &&
      lng <= boundsEastLng;

  // ---------------------------------------------------------------------------
  // Zoom maths
  // ---------------------------------------------------------------------------

  /// Metres per logical pixel at zoom 0 on the equator, for Mapbox GL's 512 px
  /// tile scheme (half the familiar 256 px figure of 156543.03392).
  static const _metresPerPixelAtZoom0 = 78271.516964;

  /// The zoom level at which [spanKm] fills a viewport [viewportWidthPx]
  /// logical pixels wide at [latitude].
  ///
  /// Web Mercator: metres per pixel = 78271.517 · cos(lat) / 2^zoom.
  /// Computed per device rather than hard-coded, so the cap means the same
  /// number of kilometres on a phone and on a tablet.
  static double minZoomForSpan({
    required double spanKm,
    required double viewportWidthPx,
    required double latitude,
  }) {
    if (spanKm <= 0 || viewportWidthPx <= 0) return 0;
    final targetMetresPerPixel = spanKm * 1000 / viewportWidthPx;
    final metresPerPixelAtLatitude =
        _metresPerPixelAtZoom0 * math.cos(latitude * math.pi / 180);
    final zoom =
        math.log(metresPerPixelAtLatitude / targetMetresPerPixel) / math.ln2;
    if (zoom.isNaN) return 0;
    return zoom.clamp(0.0, maxZoom).toDouble();
  }

  /// The app's zoom floor for a given viewport width.
  static double minZoomFor(double viewportWidthPx) => minZoomForSpan(
        spanKm: maxSpanKm,
        viewportWidthPx: viewportWidthPx,
        latitude: homeLat,
      );

  /// Inverse of [minZoomForSpan] — how many km across the screen at a zoom.
  /// Used by tests and by the debug readout in the layer sheet.
  static double spanKmAtZoom({
    required double zoom,
    required double viewportWidthPx,
    required double latitude,
  }) {
    final metresPerPixel =
        _metresPerPixelAtZoom0 * math.cos(latitude * math.pi / 180) /
            math.pow(2, zoom);
    return metresPerPixel * viewportWidthPx / 1000;
  }
}
