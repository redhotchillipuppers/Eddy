import 'package:flutter/material.dart';

import 'eddy_colors.dart';

/// Eddy's stated type scale.
///
/// Archivo for UI text, Spline Sans Mono for data (timestamps, stats, gauge
/// readings). Base body is 16px minimum — this app is read at arm's length in
/// bright sun.
class EddyText {
  EddyText._();

  static const String ui = 'Archivo';
  static const String mono = 'SplineSansMono';

  /// Stat XL · mono 58/600 — the elapsed-time readout while tracking.
  static TextStyle statXl(EddyColors c) => TextStyle(
        fontFamily: mono,
        fontSize: 58,
        height: 1.05,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.02 * 58,
        color: c.ink,
      );

  /// Stat M · mono 26/600 — secondary live stats.
  static TextStyle statM(EddyColors c) => TextStyle(
        fontFamily: mono,
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: c.ink,
      );

  /// Stat S · mono 24/600 — summary stat tiles.
  static TextStyle statS(EddyColors c) => TextStyle(
        fontFamily: mono,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: c.ink,
      );

  /// Title · 24/700 — sheet and spot titles.
  static TextStyle title(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 24,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.01 * 24,
        color: c.ink,
      );

  /// Screen title · 22/700.
  static TextStyle screenTitle(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: c.ink,
      );

  /// Sheet heading · 20/700 — legend, composer headers.
  static TextStyle sheetTitle(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: c.ink,
      );

  /// Heading · 17/600 — "Tide falling", panel leads.
  static TextStyle heading(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: c.ink,
      );

  /// Body · 16/400.
  static TextStyle body(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: c.ink,
      );

  /// Emphasised row value · 15/600.
  static TextStyle bodyStrong(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: c.ink,
      );

  /// Row value · 14/500.
  static TextStyle rowValue(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: c.ink,
      );

  /// Secondary · 14/400 — subtitles, row keys.
  static TextStyle secondary(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: c.ink2,
      );

  /// Small · 13/400.
  static TextStyle small(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: c.ink2,
      );

  /// Caption · 12/400 — footnotes, attributions.
  static TextStyle caption(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 12,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: c.ink3,
      );

  /// Advisory · 12/400 on ink2, looser leading.
  static TextStyle advisory(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 12,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: c.ink2,
      );

  /// Label · 11/600 caps — section labels ("CONDITIONS NOW").
  static TextStyle label(EddyColors c) => TextStyle(
        fontFamily: ui,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.09 * 11,
        color: c.ink2,
      );

  /// Data · mono 12/500 — timestamps ("updated 2 h ago").
  static TextStyle data(EddyColors c) => TextStyle(
        fontFamily: mono,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: c.ink3,
      );

  /// Data · mono 13/500 — trip-log row stats.
  static TextStyle dataM(EddyColors c) => TextStyle(
        fontFamily: mono,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: c.ink2,
      );

  /// Button · 16/700 for primary, 15-16/600 for secondary.
  static TextStyle buttonPrimary(EddyColors c, {double size = 16}) => TextStyle(
        fontFamily: ui,
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: c.brandInk,
      );

  static TextStyle buttonSecondary(EddyColors c, {double size = 15}) =>
      TextStyle(
        fontFamily: ui,
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: c.ink,
      );
}
