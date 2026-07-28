import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum WindUnit { mph, knots }

/// Theme + units. Dark matters as much as light — dawn and dusk sessions —
/// so the default follows the system and both are first-class.
class SettingsController extends GetxController {
  static const _themeKey = 'eddy_theme_mode';
  static const _unitKey = 'eddy_wind_unit';

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final Rx<WindUnit> windUnit = WindUnit.mph.obs;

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
