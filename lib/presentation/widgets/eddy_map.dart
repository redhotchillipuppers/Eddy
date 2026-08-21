import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
// Prefixed deliberately: geolocator's `Position` is a location fix, Mapbox's
// `Position` is a lng/lat pair, and this file needs both.
import 'package:geolocator/geolocator.dart' as geo;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// Mapbox re-exports two names Flutter already owns. `Visibility` is its layer
// visibility enum (we set that property with the string setter instead), and
// `Size` is its own geometry type, which otherwise shadows `dart:ui`'s Size and
// breaks anything taking a MediaQuery size.
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart'
    hide Visibility, Size;

import '../../core/map/basemap.dart';
import '../../core/map/map_config.dart';
import '../../core/theme/eddy_colors.dart';
import '../../core/theme/eddy_text.dart';
import '../../core/theme/eddy_theme.dart';
import '../../data/models/launch_spot.dart';
import '../../data/services/map_home_store.dart';
import '../../domain/controllers/settings_controller.dart';
import 'eddy_pin.dart';
import 'glass_panel.dart';
import 'pin_bitmap.dart';
import 'schematic_map.dart';

/// Handle for driving the map from the screen around it — locate-me, or flying
/// to a spot picked out of search.
class EddyMapController {
  _EddyMapState? _state;

  /// True when a real Mapbox map is on screen (as opposed to the schematic
  /// fallback, which cannot move).
  bool get isLive => _state?._isLive ?? false;

  Future<void> flyTo(double lat, double lng, {double? zoom}) async =>
      _state?._flyTo(lat, lng, zoom: zoom);

  Future<void> flyToSpot(LaunchSpot spot) async =>
      flyTo(spot.lat, spot.lng, zoom: MapConfig.spotZoom);

  Future<void> resetToRegion() async => _state?._flyTo(
        MapConfig.homeLat,
        MapConfig.homeLng,
        zoom: MapConfig.homeZoom,
      );
}

/// The map under everything else.
///
/// Owns three concerns and nothing else: which basemap is showing, where the
/// camera may go, and the spot pins. Chrome — search, filters, buttons — belongs
/// to [MapScreen] and is stacked on top.
///
/// Basemap switching takes one of two paths:
///
///  * **Combined style** (the cheap path, once the Mapbox Studio style exists):
///    one style holds plain, satellite and OS as layers, and switching is a
///    visibility toggle. Nothing re-downloads and annotations stay put.
///  * **Stock styles** (the fallback until then): each layer is a separate
///    Mapbox style, so switching reloads the style — which wipes any layers and
///    sources added at runtime, so they are re-applied on every style load.
///
/// With no token configured it degrades to the schematic region map rather than
/// throwing, which keeps token-less checkouts and widget tests working.
class EddyMap extends StatefulWidget {
  final List<LaunchSpot> spots;
  final ValueChanged<LaunchSpot> onSpotTap;
  final EddyMapController? controller;

  const EddyMap({
    super.key,
    required this.spots,
    required this.onSpotTap,
    this.controller,
  });

  @override
  State<EddyMap> createState() => _EddyMapState();
}

class _EddyMapState extends State<EddyMap> {
  MapboxMap? _map;
  PointAnnotationManager? _pins;
  Cancelable? _pinTaps;
  Worker? _basemapWorker;

  /// Annotation id -> spot, so a tap can be resolved back to a launch spot.
  final Map<String, LaunchSpot> _spotByAnnotation = {};

  Brightness _brightness = Brightness.light;
  bool _styleReady = false;

  /// Guards against an older pin sync landing after a newer one.
  int _syncToken = 0;

  /// Set the moment the paddler drags the map. Once they have taken the wheel,
  /// a location fix arriving late must not yank the camera out from under them.
  bool _userMovedMap = false;

  /// Where the opening sequence last put the camera, so a live fix that lands
  /// on top of the cached one does not trigger a second pointless flight.
  double? _settledLat;
  double? _settledLng;

  bool get _isLive => MapConfig.hasToken;

  SettingsController get _settings => Get.find<SettingsController>();

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    if (_isLive) {
      _basemapWorker = ever<Basemap>(_settings.basemap, (_) => _applyBasemap());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    final changed = brightness != _brightness;
    _brightness = brightness;
    if (changed && _map != null) {
      // Pins are baked per theme, so the cache entries for the old theme are
      // still valid — but the live ones need redrawing.
      _applyBasemap();
      _syncPins();
    }
  }

  @override
  void didUpdateWidget(EddyMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._state = null;
      widget.controller?._state = this;
    }
    if (!_sameSpots(oldWidget.spots, widget.spots)) _syncPins();
  }

  @override
  void dispose() {
    _basemapWorker?.dispose();
    _pinTaps?.cancel();
    widget.controller?._state = null;
    super.dispose();
  }

  static bool _sameSpots(List<LaunchSpot> a, List<LaunchSpot> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id ||
          a[i].hazardState != b[i].hazardState ||
          a[i].freshness != b[i].freshness) {
        return false;
      }
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (!_isLive) {
      return _SchematicFallback(
        spots: widget.spots,
        onSpotTap: widget.onSpotTap,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        MapWidget(
          key: const ValueKey('eddy-mapbox'),
          styleUri: _styleUriFor(_settings.basemap.value),
          onMapCreated: _onMapCreated,
          onStyleLoadedListener: _onStyleLoaded,
          onScrollListener: (_) => _userMovedMap = true,
        ),
        // OS licensing wants a visible acknowledgement wherever OS data shows,
        // not just one buried in the attribution dialog.
        Positioned(
          left: 14,
          right: 14,
          bottom: MapConfig.ornamentBottomMargin + 22,
          child: Obx(
            () => _settings.basemap.value == Basemap.os
                ? _osCredit(context)
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _osCredit(BuildContext context) {
    final c = context.colors;
    return IgnorePointer(
      child: Text(
        MapConfig.osAttribution,
        textAlign: TextAlign.right,
        style: EddyText.caption(c).copyWith(fontSize: 10, color: c.ink3),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Map lifecycle
  // ---------------------------------------------------------------------------

  Future<void> _onMapCreated(MapboxMap map) async {
    _map = map;
    await _applyCameraLimits(map);
    await _openingCamera(map);
    await _applyOrnaments(map);
    await _applyLocationPuck(map);
    // Not awaited: the map is interactive immediately and the camera catches up
    // as each better answer arrives.
    unawaited(_openAtPaddler(map));
  }

  Future<void> _onStyleLoaded(StyleLoadedEventData _) async {
    if (_map == null || !mounted) return;
    _styleReady = true;
    // Order matters: the OS raster goes down first, then the annotation
    // manager's layer is created on top of it, so pins are never buried.
    await _ensureOsLayer();
    await _applyLayerVisibility();
    await _applyStandardLightPreset();
    await _rebuildAnnotationManager();
    await _syncPins();
  }

  /// Confines the camera: a 50 km-wide floor, and Great Britain / Ireland as the
  /// pan box.
  ///
  /// The floor is computed from this device's width rather than hard-coded, so
  /// "50 km across the screen" means the same thing on a phone and a tablet.
  Future<void> _applyCameraLimits(MapboxMap map) async {
    final width = MediaQuery.of(context).size.width;
    await map.setBounds(
      CameraBoundsOptions(
        bounds: CoordinateBounds(
          southwest: Point(
            coordinates:
                Position(MapConfig.boundsWestLng, MapConfig.boundsSouthLat),
          ),
          northeast: Point(
            coordinates:
                Position(MapConfig.boundsEastLng, MapConfig.boundsNorthLat),
          ),
          infiniteBounds: false,
        ),
        minZoom: MapConfig.minZoomFor(width),
        maxZoom: MapConfig.maxZoom,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Opening camera
  // ---------------------------------------------------------------------------

  /// Opens the map where the paddler actually is.
  ///
  /// Three widening steps, so the map is never blank and never waits on a GPS
  /// lock to draw its first frame:
  ///
  ///  1. **The last place we located them**, from preferences. Instant, survives
  ///     a cold start, needs no permission and no signal. This is what makes the
  ///     app open on your estuary rather than someone else's.
  ///  2. **The OS's cached fix**, which usually returns without acquiring a new
  ///     lock — typically a second or so.
  ///  3. **A real fix**, which on a cold GPS can take ten seconds or more.
  ///
  /// Only step 1 is a hard cut; the later two fly, and each one bails if the
  /// paddler has already started panning. The seeded Cornwall region is only
  /// ever reached when all three fail — a first launch with location refused.
  Future<void> _openingCamera(MapboxMap map) async {
    final saved = await MapHomeStore.load();
    if (saved == null) {
      await map.setCamera(
        CameraOptions(
          center: Point(
            coordinates: Position(MapConfig.homeLng, MapConfig.homeLat),
          ),
          zoom: MapConfig.homeZoom,
        ),
      );
      return;
    }
    _settledLat = saved.lat;
    _settledLng = saved.lng;
    await map.setCamera(
      CameraOptions(
        center: Point(coordinates: Position(saved.lng, saved.lat)),
        zoom: MapConfig.locateZoom,
      ),
    );
  }

  Future<void> _openAtPaddler(MapboxMap map) async {
    if (!await _hasLocationPermission()) return;

    final cached = await _position(quick: true);
    if (cached != null) {
      await _settleOn(map, cached.latitude, cached.longitude);
    }

    final fix = await _position(quick: false);
    if (fix != null) {
      await _settleOn(map, fix.latitude, fix.longitude);
    }
  }

  /// Moves to a fix, unless doing so would be rude or useless.
  Future<void> _settleOn(MapboxMap map, double lat, double lng) async {
    if (!mounted || _userMovedMap) return;
    // Outside the pan box the camera would clamp to the edge of Britain, which
    // is neither where they are nor anywhere worth showing.
    if (!MapConfig.containsPoint(lat, lng)) return;
    // The live fix usually lands within metres of the cached one; no flight.
    if (_settledLat != null &&
        (lat - _settledLat!).abs() < 0.001 &&
        (lng - _settledLng!).abs() < 0.001) {
      return;
    }
    _settledLat = lat;
    _settledLng = lng;
    await map.flyTo(
      CameraOptions(
        center: Point(coordinates: Position(lng, lat)),
        zoom: MapConfig.locateZoom,
      ),
      MapAnimationOptions(duration: 900),
    );
    await MapHomeStore.save(lat, lng);
  }

  /// Never prompts twice: [LocationPermission.denied] means "not yet asked" and
  /// is worth one request; [LocationPermission.deniedForever] is a settled no.
  Future<bool> _hasLocationPermission() async {
    var permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied) {
      permission = await geo.Geolocator.requestPermission();
    }
    return permission == geo.LocationPermission.whileInUse ||
        permission == geo.LocationPermission.always;
  }

  Future<geo.Position?> _position({required bool quick}) async {
    try {
      if (quick) return await geo.Geolocator.getLastKnownPosition();
      return await geo.Geolocator.getCurrentPosition(
        locationSettings: const geo.LocationSettings(
          // Opening the map does not need pinpoint accuracy, and asking for
          // less gets an answer sooner and cheaper on battery. The tracking
          // screen is where high accuracy matters.
          accuracy: geo.LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      // No fix, no service, timed out: the map stays where it opened.
      return null;
    }
  }

  /// Minimal chrome: no compass, no scale bar. Mapbox's logo and attribution
  /// stay — disabling them is a restricted API and a licence question — but are
  /// nudged clear of the bottom action row.
  Future<void> _applyOrnaments(MapboxMap map) async {
    await map.compass.updateSettings(CompassSettings(enabled: false));
    await map.scaleBar.updateSettings(ScaleBarSettings(enabled: false));
    await map.logo.updateSettings(
      LogoSettings(
        position: OrnamentPosition.BOTTOM_LEFT,
        marginLeft: 14,
        marginBottom: MapConfig.ornamentBottomMargin,
      ),
    );
    await map.attribution.updateSettings(
      AttributionSettings(
        position: OrnamentPosition.BOTTOM_LEFT,
        marginLeft: 96,
        marginBottom: MapConfig.ornamentBottomMargin + 2,
      ),
    );
  }

  Future<void> _applyLocationPuck(MapboxMap map) async {
    final c = context.colors;
    await map.location.updateSettings(
      LocationComponentSettings(
        enabled: true,
        showAccuracyRing: true,
        accuracyRingColor: c.brand.withValues(alpha: 0.16).toARGB32(),
        accuracyRingBorderColor: c.brand.withValues(alpha: 0.40).toARGB32(),
        puckBearingEnabled: true,
        locationPuck: LocationPuck(locationPuck2D: DefaultLocationPuck2D()),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Basemap switching
  // ---------------------------------------------------------------------------

  String _styleUriFor(Basemap basemap) {
    if (MapConfig.hasCombinedStyle) return MapConfig.combinedStyleUri;
    switch (basemap) {
      case Basemap.satellite:
        return MapConfig.stockSatelliteStyle;
      case Basemap.plain:
      case Basemap.os:
        // OS rides on top of the plain style as a raster layer.
        return _brightness == Brightness.dark
            ? MapConfig.stockPlainDarkStyle
            : MapConfig.stockPlainLightStyle;
    }
  }

  Future<void> _applyBasemap() async {
    final map = _map;
    if (map == null) return;

    if (MapConfig.hasCombinedStyle) {
      // Cheap path: one style, toggle layers. No reload, no re-download, and
      // the pins never flicker.
      await _ensureOsLayer();
      await _applyLayerVisibility();
      await _applyStandardLightPreset();
      return;
    }

    // Fallback path: a genuine style swap. Everything added at runtime is lost,
    // so _onStyleLoaded rebuilds it.
    _styleReady = false;
    await map.style.setStyleURI(_styleUriFor(_settings.basemap.value));
  }

  Future<void> _applyLayerVisibility() async {
    if (!MapConfig.hasCombinedStyle) return;
    final basemap = _settings.basemap.value;
    await _setLayerVisible(
      MapConfig.satelliteLayerId,
      basemap == Basemap.satellite,
    );
    await _setLayerVisible(MapConfig.osLayerId, basemap == Basemap.os);
  }

  Future<void> _setLayerVisible(String layerId, bool visible) async {
    final map = _map;
    if (map == null) return;
    try {
      if (!await map.style.styleLayerExists(layerId)) return;
      await map.style.setStyleLayerProperty(
        layerId,
        'visibility',
        visible ? 'visible' : 'none',
      );
    } catch (_) {
      // A style without our layer ids is a configuration problem, not a crash.
    }
  }

  /// Drives light/dark from the Standard basemap's own light preset, so the
  /// theme can change without a style reload.
  Future<void> _applyStandardLightPreset() async {
    final map = _map;
    if (map == null) return;
    if (!MapConfig.hasCombinedStyle || !MapConfig.combinedStyleUsesStandard) {
      return;
    }
    try {
      await map.style.setStyleImportConfigProperty(
        MapConfig.standardImportId,
        'lightPreset',
        _brightness == Brightness.dark ? 'night' : 'day',
      );
    } catch (_) {
      // Style is not Standard-based; light/dark comes from the style itself.
    }
  }

  /// Adds the OS raster source and layer if they are not already in the style.
  ///
  /// Works in both paths: if the Studio style already carries the OS layer this
  /// is a no-op, and if it does not — or we are on a stock style — the layer is
  /// added at runtime.
  Future<void> _ensureOsLayer() async {
    final map = _map;
    final url = MapConfig.osTileUrl;
    if (map == null || url == null) return;
    // On the stock path there is no point adding it unless OS is showing, since
    // the next style swap discards it anyway.
    if (!MapConfig.hasCombinedStyle &&
        _settings.basemap.value != Basemap.os) {
      return;
    }
    try {
      if (await map.style.styleLayerExists(MapConfig.osLayerId)) return;
      if (!await map.style.styleSourceExists(MapConfig.osSourceId)) {
        await map.style.addSource(
          RasterSource(
            id: MapConfig.osSourceId,
            tiles: [url],
            tileSize: 256,
            minzoom: MapConfig.osMinZoom,
            maxzoom: MapConfig.osMaxZoom,
            attribution: MapConfig.osAttribution,
          ),
        );
      }
      await map.style.addLayer(
        RasterLayer(id: MapConfig.osLayerId, sourceId: MapConfig.osSourceId),
      );
    } catch (_) {
      // Bad key or offline: the plain basemap underneath still renders.
    }
  }

  // ---------------------------------------------------------------------------
  // Pins
  // ---------------------------------------------------------------------------

  /// A style load discards runtime layers, and the annotation manager owns one,
  /// so it is rebuilt from scratch each time rather than trusted to survive.
  Future<void> _rebuildAnnotationManager() async {
    final map = _map;
    if (map == null) return;

    final previous = _pins;
    _pinTaps?.cancel();
    _pinTaps = null;
    _pins = null;
    _spotByAnnotation.clear();

    if (previous != null) {
      try {
        await map.annotations.removeAnnotationManager(previous);
      } catch (_) {
        // Already gone with the old style.
      }
    }

    final manager = await map.annotations.createPointAnnotationManager();
    if (!mounted) return;
    _pins = manager;
    _pinTaps = manager.tapEvents(
      onTap: (annotation) {
        final spot = _spotByAnnotation[annotation.id];
        if (spot != null) widget.onSpotTap(spot);
      },
    );
  }

  Future<void> _syncPins() async {
    final manager = _pins;
    if (manager == null || !_styleReady || !mounted) return;

    final token = ++_syncToken;
    final colors = context.colors;
    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
    final spots = List<LaunchSpot>.of(widget.spots);

    final options = <PointAnnotationOptions>[];
    for (final spot in spots) {
      final image = await PinBitmap.forSpot(
        hazard: spot.hazardState,
        freshness: spot.freshness,
        colors: colors,
        brightness: _brightness,
        devicePixelRatio: devicePixelRatio,
      );
      options.add(
        PointAnnotationOptions(
          geometry: Point(coordinates: Position(spot.lng, spot.lat)),
          image: image,
          iconSize: MapConfig.pinIconScale,
          iconAnchor: IconAnchor.CENTER,
        ),
      );
    }

    // A filter tap or theme change may have superseded this sync while the
    // bitmaps were rendering.
    if (token != _syncToken || !mounted || _pins != manager) return;

    await manager.deleteAll();
    _spotByAnnotation.clear();
    final created = await manager.createMulti(options);
    for (var i = 0; i < created.length && i < spots.length; i++) {
      final annotation = created[i];
      if (annotation != null) _spotByAnnotation[annotation.id] = spots[i];
    }
  }

  // ---------------------------------------------------------------------------
  // Camera
  // ---------------------------------------------------------------------------

  Future<void> _flyTo(double lat, double lng, {double? zoom}) async {
    await _map?.flyTo(
      CameraOptions(
        center: Point(coordinates: Position(lng, lat)),
        zoom: zoom ?? MapConfig.spotZoom,
      ),
      MapAnimationOptions(duration: 1100),
    );
  }
}

/// What shows when no Mapbox token is configured: the original hand-painted
/// region map with Flutter pins on top.
///
/// Not a stub — it is the honest degraded state, and it keeps the widget tests
/// meaningful without standing up a platform view.
class _SchematicFallback extends StatelessWidget {
  final List<LaunchSpot> spots;
  final ValueChanged<LaunchSpot> onSpotTap;

  const _SchematicFallback({required this.spots, required this.onSpotTap});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      fit: StackFit.expand,
      children: [
        const SchematicRegionMap(),
        _label(context, size, 60 / 393, 190 / 852, 'Camel Estuary',
            fromBottom: true),
        _label(context, size, 262 / 393, 236 / 852, 'Siblyback Lake'),
        if (kDebugMode) _tokenNotice(context),
        for (final spot in spots)
          Positioned(
            left: spot.mapX * size.width - 22,
            top: spot.mapY * size.height - 22,
            child: Semantics(
              label: spot.name,
              button: true,
              child: GestureDetector(
                key: Key('pin-${spot.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onSpotTap(spot),
                child: SizedBox(
                  width: kEddyMinHit,
                  height: kEddyMinHit,
                  child: Center(
                    child: EddyPin(
                      hazard: spot.hazardState,
                      freshness: spot.freshness,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Says out loud why the real map is missing.
  ///
  /// The first version of this fallback was silent, on the theory that a clean
  /// degrade is a kind one. It is not: the app compiled, ran, showed the old
  /// map, and gave no hint that the token had never reached it. A fallback that
  /// cannot be distinguished from "nothing happened" is a bug.
  Widget _tokenNotice(BuildContext context) {
    final c = context.colors;
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: GlassPanel(
              borderRadius: BorderRadius.circular(EddyRadius.lg),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('No Mapbox token', style: EddyText.bodyStrong(c)),
                    const SizedBox(height: 6),
                    Text(
                      'Showing the schematic map instead. Launch with:\n'
                      'flutter run --dart-define-from-file=mapbox.env.json',
                      textAlign: TextAlign.center,
                      style: EddyText.small(c),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(
    BuildContext context,
    Size size,
    double fx,
    double fy,
    String label, {
    bool fromBottom = false,
  }) {
    return Positioned(
      left: fx * size.width,
      top: fromBottom ? null : fy * size.height,
      bottom: fromBottom ? fy * size.height : null,
      child: IgnorePointer(
        child: Text(
          label,
          style: TextStyle(
            fontFamily: EddyText.ui,
            fontSize: 12,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.04 * 12,
            color: context.colors.ink3,
          ),
        ),
      ),
    );
  }
}
