import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'eddy_colors.dart';

/// Spacing system — 4px grid.
class EddySpace {
  EddySpace._();
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
}

/// Corner radii — 12 / 16 / 22 (sheets), pills fully rounded.
class EddyRadius {
  EddyRadius._();
  static const double sm = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double sheet = 22;
}

/// Minimum hit target — wet, cold hands.
const double kEddyMinHit = 44;

ThemeData eddyTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? EddyColors.dark : EddyColors.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Archivo',
  );
  return base.copyWith(
    scaffoldBackgroundColor: c.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: c.brand,
      onPrimary: c.brandInk,
      surface: c.surface,
      onSurface: c.ink,
      outline: c.line,
      // Error slots intentionally reuse the hazard alert so nothing in the
      // framework introduces a second red.
      error: c.hazardAlert,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: c.ink.withValues(alpha: 0.06),
    dividerColor: c.line,
    extensions: [c],
  );
}

SystemUiOverlayStyle eddyOverlayStyle(Brightness brightness) =>
    brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
