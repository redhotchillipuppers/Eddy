import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/eddy_colors.dart';
import '../../data/models/spot_enums.dart';

/// Draws [EddyPin]'s geometry to a PNG so Mapbox can render it as a native
/// point annotation.
///
/// The map cannot host Flutter widgets, so the pin has to become a bitmap. This
/// is a deliberate re-implementation of the same shapes rather than a
/// screenshot of the widget: identical radii, identical 3 px ring, identical
/// freshness dot offset, so the two can never drift visually without someone
/// noticing. Anything that changes in `eddy_pin.dart` must change here too.
///
/// Bitmaps are cached per hazard × freshness × brightness × pixel ratio —
/// twelve combinations per theme, rendered once each.
class PinBitmap {
  PinBitmap._();

  /// Matches `EddyPin.size`'s default.
  static const double pinSize = 30;

  /// Padding around the circle, to hold the shadow and the dot's overhang.
  static const double _pad = 10;

  /// Logical size of the produced bitmap.
  static const double canvasSize = pinSize + _pad * 2;

  static final Map<String, Uint8List> _cache = {};

  static String _key(
    HazardState hazard,
    Freshness freshness,
    Brightness brightness,
    double devicePixelRatio,
  ) =>
      '${hazard.name}|${freshness.name}|${brightness.name}|$devicePixelRatio';

  /// Cached PNG bytes for one pin variant.
  static Future<Uint8List> forSpot({
    required HazardState hazard,
    required Freshness freshness,
    required EddyColors colors,
    required Brightness brightness,
    required double devicePixelRatio,
  }) async {
    final key = _key(hazard, freshness, brightness, devicePixelRatio);
    final cached = _cache[key];
    if (cached != null) return cached;
    final bytes = await _render(
      hazard: hazard,
      freshness: freshness,
      colors: colors,
      devicePixelRatio: devicePixelRatio,
    );
    _cache[key] = bytes;
    return bytes;
  }

  /// Call when the palette changes at runtime.
  static void clearCache() => _cache.clear();

  static Future<Uint8List> _render({
    required HazardState hazard,
    required Freshness freshness,
    required EddyColors colors,
    required double devicePixelRatio,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(devicePixelRatio);

    // Freshness fades the whole pin, exactly as the widget's Opacity does.
    final opacity = freshness.pinOpacity;
    final radius = pinSize / 2;
    final centre = Offset(_pad + radius, _pad + radius);

    // Shadow first, under everything.
    if (colors.shadow.isNotEmpty) {
      final shadow = colors.shadow.first;
      canvas.drawCircle(
        centre + shadow.offset,
        radius,
        Paint()
          ..color = shadow.color.withValues(alpha: shadow.color.a * opacity)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            _blurSigma(shadow.blurRadius),
          ),
      );
    }

    // Body: hazard fill, then the ring drawn inside the edge so the visible
    // result matches Border.all(width: 3) on a 30 px circle.
    canvas.drawCircle(
      centre,
      radius,
      Paint()..color = _hazardColor(hazard, colors).withValues(alpha: opacity),
    );
    canvas.drawCircle(
      centre,
      radius - 1.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = colors.surfaceRaised.withValues(alpha: opacity),
    );

    // Freshness dot: bottom-right, overhanging by 3 px. Absent when older.
    if (freshness != Freshness.older) {
      final dotDiameter = pinSize * 11 / 30;
      final dotRadius = dotDiameter / 2;
      // The widget positions it right: -3, bottom: -3 of the 30 px box.
      final dotCentre = Offset(
        _pad + pinSize + 3 - dotRadius,
        _pad + pinSize + 3 - dotRadius,
      );
      final isFresh = freshness == Freshness.fresh;
      final fill = isFresh ? colors.ink : colors.surfaceRaised;
      final ring = isFresh ? colors.surfaceRaised : colors.ink;
      canvas.drawCircle(
        dotCentre,
        dotRadius,
        Paint()..color = fill.withValues(alpha: opacity),
      );
      canvas.drawCircle(
        dotCentre,
        dotRadius - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring.withValues(alpha: opacity),
      );
    }

    final side = (canvasSize * devicePixelRatio).ceil();
    final image = await recorder.endRecording().toImage(side, side);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  /// Flutter's own radius-to-sigma conversion, so the blur matches BoxShadow.
  static double _blurSigma(double radius) =>
      radius > 0 ? radius * 0.57735 + 0.5 : 0;

  static Color _hazardColor(HazardState hazard, EddyColors c) {
    switch (hazard) {
      case HazardState.ok:
        return c.hazardOk;
      case HazardState.caution:
        return c.hazardWarn;
      case HazardState.warning:
        return c.hazardAlert;
      case HazardState.noData:
        return c.hazardNone;
    }
  }
}
