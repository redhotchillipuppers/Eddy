# Eddy

Conditions and launch spots for recreational paddlers — SUP, kayak and canoe — in the UK. A map of launch spots showing what each place is like and what conditions are doing right now, plus a private trip log.

Built in Flutter, designed for one hand, bright sun and cold fingers.

## Design system

Implemented from the Claude Design handoff (`Eddy.dc.html`).

- **Type** — Archivo for UI, Spline Sans Mono for data. Scale in `lib/core/theme/eddy_text.dart`: Stat XL mono 58/600, Title 24/700, Heading 17/600, Body 16/400, Secondary 14/400, Label 11/600 caps, Data mono 12/500. Base body 16 px minimum.
- **Colour** — `lib/core/theme/eddy_colors.dart`, light + dark. **Colour is semantic**: the hazard range (green `#3A784C`, amber `#B26E14`, red `#AE3226`, grey `#75828A`; dark variants `#68AA7B` / `#D8933B` / `#DB6255` / `#7C898D`) only ever means hazard state, on pins and status lines — never buttons, accents or branding. Brand is a teal (`#2A5560` light / `#8FBEC7` dark) kept far from amber and red.
- **Spacing** — 4 px grid (`EddySpace`), radii 12 / 16 / 22 (`EddyRadius`), hit targets ≥ 44 px (`kEddyMinHit`).
- **Pins** — colour = hazard state; fade + small corner dot = freshness. Solid dot < 12 h, hollow dot this week, faded with no dot = older. Full matrix in the in-app Pin key sheet.
- **Advisory line** — on every conditions panel, always visible, never blocking (`AdvisoryLine`).

## Screens

| Screen | Where |
| --- | --- |
| Map (home) — schematic region map, pins, search, filter, locate-me | `lib/presentation/screens/map/map_screen.dart` |
| Spot detail sheet — one component, rich & sparse states | `lib/presentation/screens/spot/spot_sheet.dart` |
| Pin key legend | `lib/presentation/screens/map/legend_sheet.dart` |
| Post a report | `lib/presentation/screens/report/report_composer_screen.dart` |
| Active paddle tracking (GPS) | `lib/presentation/screens/tracking/tracking_screen.dart` |
| Trip summary | `lib/presentation/screens/summary/trip_summary_screen.dart` |
| Trip log | `lib/presentation/screens/log/trip_log_screen.dart` |
| Settings (theme, wind units) — from the avatar in the search bar | `lib/presentation/screens/map/settings_sheet.dart` |

Core reusable components live in `lib/presentation/widgets/`: `EddyPin`, `ConditionsPanel` (tide curve, wind, gauge), `ReportCard`, `SectionBlock`, `AdvisoryLine`, `GlassPanel`, schematic map painters.

## Architecture

Same shape as FlutterDog: GetX controllers over Hive persistence.

- `PaddleSessionController` — live GPS session (geolocator), distance/speed/elapsed with pause, journaled to SharedPreferences so a killed app resumes the paddle.
- `SettingsController` — theme mode + wind unit (mph/knots), persisted. Distance is miles, tide metres, per the brief.
- Trips (private) and posted reports persist in Hive (`tripBox`, `reportBox`) with hand-written adapters — no build_runner step needed.
- Spot and conditions data is seeded in `SpotRepository` for the demo region; swap for real APIs (UKHO tides, EA river gauges, Met wind) behind the same `Conditions` model.

## Running

```sh
flutter pub get
flutter run
```

Tests: `flutter test`. Fonts are vendored in `assets/fonts/` (OFL licences alongside).
