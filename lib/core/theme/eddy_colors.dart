import 'package:flutter/material.dart';

/// Eddy's semantic palette, as a [ThemeExtension] so widgets reach it via
/// `Theme.of(context).extension<EddyColors>()!` (or the `context.colors`
/// shortcut below) instead of threading colors through constructors.
///
/// Hazard colours ([hazardOk]/[hazardWarn]/[hazardAlert]) are reserved for
/// hazard state only — on pins and status lines. Never use them as accents,
/// buttons, or branding; that headroom is the whole point of keeping [brand]
/// a teal far away from amber/red on the wheel.
@immutable
class EddyColors extends ThemeExtension<EddyColors> {
  final Color bg;
  final Color surface;
  final Color surfaceRaised;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color line;
  final Color brand;
  final Color brandInk;
  final Color water;
  final Color land;
  final Color green;
  final Color hazardOk;
  final Color hazardWarn;
  final Color hazardAlert;
  final Color hazardNone;
  final Color glass;
  final Color route;
  final List<BoxShadow> shadow;
  final Color scrim;

  const EddyColors({
    required this.bg,
    required this.surface,
    required this.surfaceRaised,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.brand,
    required this.brandInk,
    required this.water,
    required this.land,
    required this.green,
    required this.hazardOk,
    required this.hazardWarn,
    required this.hazardAlert,
    required this.hazardNone,
    required this.glass,
    required this.route,
    required this.shadow,
    required this.scrim,
  });

  /// Colour for a hazard state: ok / warn / alert / no data.
  Color hazard(String state) {
    switch (state) {
      case 'warn':
        return hazardWarn;
      case 'alert':
        return hazardAlert;
      case 'ok':
        return hazardOk;
      default:
        return hazardNone;
    }
  }

  static const light = EddyColors(
    bg: Color(0xFFEDEEEA),
    surface: Color(0xFFFAFAF7),
    surfaceRaised: Color(0xFFFFFFFF),
    ink: Color(0xFF1B2427),
    ink2: Color(0xFF57646A),
    ink3: Color(0xFF8B979B),
    line: Color(0x211B2427),
    brand: Color(0xFF2A5560),
    brandInk: Color(0xFFF2F7F7),
    water: Color(0xFFC4D4D9),
    land: Color(0xFFE4E3DB),
    green: Color(0xFFDAE0CF),
    hazardOk: Color(0xFF3A784C),
    hazardWarn: Color(0xFFB26E14),
    hazardAlert: Color(0xFFAE3226),
    hazardNone: Color(0xFF75828A),
    glass: Color(0xE6FAFAF7),
    route: Color(0xFF2A5560),
    shadow: [
      BoxShadow(color: Color(0x29141E21), blurRadius: 12, offset: Offset(0, 2)),
    ],
    scrim: Color(0x590A1012),
  );

  static const dark = EddyColors(
    bg: Color(0xFF141C1F),
    surface: Color(0xFF1B2529),
    surfaceRaised: Color(0xFF243035),
    ink: Color(0xFFE7ECEC),
    ink2: Color(0xFF9DACB1),
    ink3: Color(0xFF69777C),
    line: Color(0x24E7ECEC),
    brand: Color(0xFF8FBEC7),
    brandInk: Color(0xFF0F1B1E),
    water: Color(0xFF1D3038),
    land: Color(0xFF1E2523),
    green: Color(0xFF212B24),
    hazardOk: Color(0xFF68AA7B),
    hazardWarn: Color(0xFFD8933B),
    hazardAlert: Color(0xFFDB6255),
    hazardNone: Color(0xFF7C898D),
    glass: Color(0xE6182125),
    route: Color(0xFF8FBEC7),
    shadow: [
      BoxShadow(color: Color(0x80000000), blurRadius: 14, offset: Offset(0, 3)),
    ],
    scrim: Color(0x590A1012),
  );

  @override
  EddyColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceRaised,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? line,
    Color? brand,
    Color? brandInk,
    Color? water,
    Color? land,
    Color? green,
    Color? hazardOk,
    Color? hazardWarn,
    Color? hazardAlert,
    Color? hazardNone,
    Color? glass,
    Color? route,
    List<BoxShadow>? shadow,
    Color? scrim,
  }) {
    return EddyColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      ink3: ink3 ?? this.ink3,
      line: line ?? this.line,
      brand: brand ?? this.brand,
      brandInk: brandInk ?? this.brandInk,
      water: water ?? this.water,
      land: land ?? this.land,
      green: green ?? this.green,
      hazardOk: hazardOk ?? this.hazardOk,
      hazardWarn: hazardWarn ?? this.hazardWarn,
      hazardAlert: hazardAlert ?? this.hazardAlert,
      hazardNone: hazardNone ?? this.hazardNone,
      glass: glass ?? this.glass,
      route: route ?? this.route,
      shadow: shadow ?? this.shadow,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  EddyColors lerp(ThemeExtension<EddyColors>? other, double t) {
    if (other is! EddyColors) return this;
    return EddyColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      ink3: Color.lerp(ink3, other.ink3, t)!,
      line: Color.lerp(line, other.line, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandInk: Color.lerp(brandInk, other.brandInk, t)!,
      water: Color.lerp(water, other.water, t)!,
      land: Color.lerp(land, other.land, t)!,
      green: Color.lerp(green, other.green, t)!,
      hazardOk: Color.lerp(hazardOk, other.hazardOk, t)!,
      hazardWarn: Color.lerp(hazardWarn, other.hazardWarn, t)!,
      hazardAlert: Color.lerp(hazardAlert, other.hazardAlert, t)!,
      hazardNone: Color.lerp(hazardNone, other.hazardNone, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
      route: Color.lerp(route, other.route, t)!,
      shadow: BoxShadow.lerpList(shadow, other.shadow, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}

extension EddyColorsContext on BuildContext {
  EddyColors get colors => Theme.of(this).extension<EddyColors>()!;
}
