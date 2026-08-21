import 'map_config.dart';

/// The basemap layers Eddy offers under the map.
///
/// Deliberately three, and deliberately no more: a paddler picking a layer in
/// bright sun with cold fingers should be choosing between obviously different
/// pictures, not browsing a style gallery.
///
/// [os] is gated. Ordnance Survey tiles are billed per tile request by the OS
/// Data Hub — unlike the Mapbox layers, which are covered by the flat monthly
/// active user count — so it is expected to sit behind a subscription. See
/// `SETUP-MAPBOX.md`.
enum Basemap { plain, satellite, os }

extension BasemapMeta on Basemap {
  /// Persisted string. Never change these — they are written to preferences.
  String get key => name;

  String get label {
    switch (this) {
      case Basemap.plain:
        return 'Plain';
      case Basemap.satellite:
        return 'Satellite';
      case Basemap.os:
        return 'OS';
    }
  }

  /// One line, sentence case, explaining what you actually get.
  String get blurb {
    switch (this) {
      case Basemap.plain:
        return 'Outdoor map — paths, contours and place names';
      case Basemap.satellite:
        return 'Aerial imagery — see the slipway and the water';
      case Basemap.os:
        return 'Ordnance Survey — slipways, parking and footpaths';
    }
  }

  /// True for layers that cost per tile rather than per user.
  bool get isMetered => this == Basemap.os;

  /// Whether this layer can be selected in the current build.
  bool get isAvailable {
    switch (this) {
      case Basemap.plain:
      case Basemap.satellite:
        return true;
      case Basemap.os:
        return MapConfig.osAvailable;
    }
  }

  static Basemap fromKey(String? key) {
    if (key == null) return Basemap.plain;
    for (final b in Basemap.values) {
      if (b.key == key) return b;
    }
    return Basemap.plain;
  }

  /// Every layer, in switcher order — including gated ones, so the UI can show
  /// OS as locked rather than pretending it does not exist.
  static List<Basemap> get all => Basemap.values;

  /// Only the layers this build can actually render.
  static List<Basemap> get selectable =>
      Basemap.values.where((b) => b.isAvailable).toList();
}
