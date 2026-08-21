import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the last place we successfully located the paddler, so the map can
/// open there on a cold start.
///
/// This exists because the alternatives are both bad: opening on a hard-coded
/// region shows someone in Anglesey a map of Cornwall, and blocking the first
/// frame on a GPS lock shows them nothing at all. A remembered centre needs no
/// permission, no network and no lock — it is available before the map finishes
/// its first draw.
class MapHomeStore {
  MapHomeStore._();

  static const _latKey = 'eddy_map_home_lat';
  static const _lngKey = 'eddy_map_home_lng';

  static Future<({double lat, double lng})?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(_latKey);
    final lng = prefs.getDouble(_lngKey);
    if (lat == null || lng == null) return null;
    return (lat: lat, lng: lng);
  }

  static Future<void> save(double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_latKey, lat);
    await prefs.setDouble(_lngKey, lng);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_latKey);
    await prefs.remove(_lngKey);
  }
}
