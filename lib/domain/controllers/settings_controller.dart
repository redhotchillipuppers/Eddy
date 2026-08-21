import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/map/basemap.dart';

enum WindUnit { mph, knots }

/// Theme + units + map layer. Dark matters as much as light — dawn and dusk
/// sessions — so the default follows the system and both are first-class.
class SettingsController extends GetxController {
  static const _themeKey = 'eddy_theme_mode';
  static const _unitKey = 'eddy_wind_unit';
  static const _basemapKey = 'eddy_basemap';

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final Rx<WindUnit> windUnit = WindUnit.mph.obs;

  /// The basemap under the map. There is one value, not two: switching layer on
  /// the map *is* choosing the default, so the map and settings can never
  /// disagree and nothing silently resets between sessions.
  final Rx<Basemap> basemap = Basemap.plain.obs;

  Future<SettingsController> init() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString(_themeKey);
    if (t != null) {
      themeMode.value = ThemeMode.values.firstWhere(
        (m) => m.name == t,
        orElse: () => ThemeMode.system,
      );
    }
    final u = prefs.getString(_unitKey);
    if (u != null) {
      windUnit.value = WindUnit.values.firstWhere(
        (w) => w.name == u,
        orElse: () => WindUnit.mph,
      );
    }
    final saved = BasemapMeta.fromKey(prefs.getString(_basemapKey));
    // A layer can become unavailable between builds — OS gated off, a lapsed
    // subscription — so never hand the map a layer it cannot draw.
    basemap.value = saved.isAvailable ? saved : Basemap.plain;
    return this;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<void> setWindUnit(WindUnit unit) async {
    windUnit.value = unit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_unitKey, unit.name);
  }

  /// Switching layer persists it as the default. Silently ignores a layer this
  /// build cannot render.
  Future<void> setBasemap(Basemap value) async {
    if (!value.isAvailable) return;
    basemap.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_basemapKey, value.key);
  }

  /// "12 mph" / "10 kn"
  String wind(double mph) {
    if (windUnit.value == WindUnit.knots) {
      return '${(mph * 0.869).round()} kn';
    }
    return '${mph.round()} mph';
  }

  /// Bare number for compact stat tiles.
  String windValue(double mph) {
    if (windUnit.value == WindUnit.knots) return '${(mph * 0.869).round()}';
    return '${mph.round()}';
  }

  String get windUnitLabel => windUnit.value == WindUnit.knots ? 'kn' : 'mph';

  /// Speed in the wind unit's family: mph or kn.
  double speed(double mph) =>
      windUnit.value == WindUnit.knots ? mph * 0.869 : mph;
}
