import 'package:eddy/core/map/map_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// The zoom floor is the cost control: it is what stops the map being pinched
/// out to a view of the whole Atlantic, which is useless to a paddler and the
/// cheapest way to burn tiles on a metered layer.
void main() {
  const phoneWidth = 393.0;
  const tabletWidth = 834.0;
  const cornwall = 50.5;

  group('zoom floor', () {
    test('caps the view at roughly 50 km across a phone screen', () {
      final zoom = MapConfig.minZoomFor(phoneWidth);
      final span = MapConfig.spanKmAtZoom(
        zoom: zoom,
        viewportWidthPx: phoneWidth,
        latitude: MapConfig.homeLat,
      );
      expect(span, closeTo(MapConfig.maxSpanKm, 0.5));
    });

    test('means the same distance on a tablet, not the same zoom', () {
      final phoneZoom = MapConfig.minZoomFor(phoneWidth);
      final tabletZoom = MapConfig.minZoomFor(tabletWidth);

      // A wider screen fits more map at a given zoom, so its floor is higher.
      expect(tabletZoom, greaterThan(phoneZoom));

      final tabletSpan = MapConfig.spanKmAtZoom(
        zoom: tabletZoom,
        viewportWidthPx: tabletWidth,
        latitude: MapConfig.homeLat,
      );
      expect(tabletSpan, closeTo(MapConfig.maxSpanKm, 0.5));
    });

    test('halving the span costs exactly one zoom level', () {
      final wide = MapConfig.minZoomForSpan(
        spanKm: 50,
        viewportWidthPx: phoneWidth,
        latitude: cornwall,
      );
      final half = MapConfig.minZoomForSpan(
        spanKm: 25,
        viewportWidthPx: phoneWidth,
        latitude: cornwall,
      );
      expect(half - wide, closeTo(1.0, 1e-9));
    });

    test('the floor still leaves room to zoom in', () {
      expect(MapConfig.minZoomFor(phoneWidth), lessThan(MapConfig.homeZoom));
      expect(MapConfig.homeZoom, lessThan(MapConfig.maxZoom));
    });

    test('accounts for latitude — a degree is narrower this far north', () {
      final atCornwall = MapConfig.minZoomForSpan(
        spanKm: 50,
        viewportWidthPx: phoneWidth,
        latitude: cornwall,
      );
      final atEquator = MapConfig.minZoomForSpan(
        spanKm: 50,
        viewportWidthPx: phoneWidth,
        latitude: 0,
      );
      expect(atEquator, greaterThan(atCornwall));
    });

    test('degrades sanely on nonsense input rather than returning NaN', () {
      expect(
        MapConfig.minZoomForSpan(
            spanKm: 0, viewportWidthPx: phoneWidth, latitude: cornwall),
        0,
      );
      expect(
        MapConfig.minZoomForSpan(
            spanKm: 50, viewportWidthPx: 0, latitude: cornwall),
        0,
      );
    });
  });

  group('pan bounds', () {
    test('box Great Britain and Ireland, and are the right way round', () {
      expect(MapConfig.boundsSouthLat, lessThan(MapConfig.boundsNorthLat));
      expect(MapConfig.boundsWestLng, lessThan(MapConfig.boundsEastLng));
    });

    test('containsPoint accepts UK paddling water and rejects abroad', () {
      // Camel Estuary, Anglesey, Loch Lomond, Lough Erne.
      expect(MapConfig.containsPoint(50.53, -4.87), isTrue);
      expect(MapConfig.containsPoint(53.28, -4.55), isTrue);
      expect(MapConfig.containsPoint(56.10, -4.62), isTrue);
      expect(MapConfig.containsPoint(54.45, -7.65), isTrue);

      // Outside the box, where flying to a fix would clamp to the edge.
      expect(MapConfig.containsPoint(48.39, -4.49), isFalse); // Brest
      expect(MapConfig.containsPoint(59.91, 10.75), isFalse); // Oslo
      expect(MapConfig.containsPoint(40.71, -74.01), isFalse); // New York
    });

    test('contain the seeded demo region', () {
      expect(MapConfig.homeLat,
          inInclusiveRange(MapConfig.boundsSouthLat, MapConfig.boundsNorthLat));
      expect(MapConfig.homeLng,
          inInclusiveRange(MapConfig.boundsWestLng, MapConfig.boundsEastLng));
    });
  });

  group('gating', () {
    test('no token in a plain test run, so the map degrades gracefully', () {
      expect(MapConfig.hasToken, isFalse);
    });

    test('OS is off unless both the flag and a key are supplied', () {
      expect(MapConfig.osAvailable, isFalse);
      expect(MapConfig.osTileUrl, isNull);
    });

    test('OS attribution carries the current year', () {
      expect(MapConfig.osAttribution, contains('Crown copyright'));
      expect(MapConfig.osAttribution, contains('${DateTime.now().year}'));
    });
  });
}
