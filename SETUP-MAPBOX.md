# Maps in Eddy

Mapbox, via `mapbox_maps_flutter`. Three basemap layers — Plain, Satellite, OS —
switchable from the map, with the choice persisted as the default.

## Why Mapbox

Billing is per **monthly active user** (25,000 free, then $4/1,000), not per map
load. Eddy's map is the home screen and stays open during a paddle, so per-load
billing would be the wrong meter: Google's mobile Maps SDK became a normal
Essentials SKU in 2025 with only 10,000 free map loads a month.

The practical consequence, and the thing to keep in mind when writing map code:

| | Billed by | Does panning/zooming cost more? |
| --- | --- | --- |
| Plain, Satellite | Mapbox, per monthly active user | **No** |
| OS | OS Data Hub, per tile transaction | **Yes** |

So layer switches and reloads on the Mapbox layers are free once a user is
counted for the month. OS is the only layer where exploring costs money — which
is why it is gated.

## Running it

The token lives in `mapbox.env.json`, which is **gitignored**. It is already
created on this machine; a teammate copies `mapbox.env.example.json` over it and
fills in their own.

```sh
flutter pub get
flutter run --dart-define-from-file=mapbox.env.json
```

**The flag is not optional.** A plain `flutter run` starts with no token, and
the app then falls back to the original hand-painted schematic region map —
which looks exactly like "nothing changed". Debug builds print a panel over the
schematic saying so. `.vscode/launch.json` carries the flag, so running from
VS Code or Cursor works without thinking about it; in Android Studio put
`--dart-define-from-file=mapbox.env.json` in Run → Edit Configurations →
Additional run args.

The fallback also keeps widget tests honest — the suite never has to stand up a
platform view to test the map screen's chrome.

`mapbox.env.json` keys:

| Key | Purpose |
| --- | --- |
| `MAPBOX_ACCESS_TOKEN` | Public `pk.…` token. No secret `sk.…` token is needed — the released Android artefacts come from an unauthenticated Maven repo the plugin adds itself. |
| `EDDY_MAP_STYLE_URI` | The combined Studio style, once it exists. Empty = stock-style fallback. |
| `EDDY_MAP_STYLE_IS_STANDARD` | True if that style is built on Mapbox Standard, so light/dark can be driven by `lightPreset` without a reload. |
| `EDDY_OS_ENABLED` | Master switch for the OS layer. |
| `OS_API_KEY` | OS Data Hub key. |

Restrict the token to Eddy's bundle IDs in the Mapbox dashboard. Public tokens
are designed to ship inside client apps, but restriction stops someone lifting it
out of the APK and spending your MAU allowance.

## How layer switching works

Two paths, chosen automatically by whether `EDDY_MAP_STYLE_URI` is set.

**Combined style — the destination.** One Studio style holds all three basemaps
as layers. Switching is a visibility toggle: nothing re-downloads, and the pins
never flicker because the style is never torn down.

**Stock styles — the fallback, active now.** Each layer is a separate Mapbox
style, so switching calls `setStyleURI`. A style load **discards every source and
layer added at runtime**, so `_onStyleLoaded` re-applies the OS raster and
rebuilds the annotation manager from scratch every time. It works and it is
correct, it just does more work than it needs to.

### Building the combined style

1. Mapbox Studio → new style → **Standard** as the base.
2. Keep the basemap's amber and red out of the palette. Eddy's hazard range —
   green/amber/red — means hazard state and nothing else, on pins and status
   lines only. A basemap with a red trunk road undermines the entire pin system.
   The `monochrome` or `faded` Standard theme is a good starting point.
3. Add a raster layer from the `mapbox.satellite` source. Name it exactly
   **`eddy-satellite`**.
4. Later, add the OS raster layer named exactly **`eddy-os`**. Both start hidden.
5. Publish, copy the style URL into `EDDY_MAP_STYLE_URI`.

Layer names are matched against `MapConfig.satelliteLayerId` / `osLayerId`. A
name mismatch is caught and ignored rather than crashing, so the symptom is a
switch that silently does nothing.

## The zoom floor

`MapConfig.maxSpanKm = 50`. The camera cannot zoom out past 50 km across the
screen, and panning is confined to a box around Great Britain and Ireland.

Generous — 50 km covers a whole coast's worth of options — but a paddler has no
use for a view of the Atlantic, and pinching out is the cheapest possible way to
burn tiles on a metered layer.

The floor is **computed from the device width**, not hard-coded, so 50 km means
50 km on a phone and on a tablet. See `MapConfig.minZoomForSpan` and
`test/map_config_test.dart`.

## Where the map opens

Not on Cornwall. The seeded demo region is the last resort, not the default.

`_openingCamera` / `_openAtPaddler` in `eddy_map.dart` widen through three
answers so the first frame is never blank and never waits on a GPS lock:

1. **The last place we located them**, from `MapHomeStore` (preferences).
   Instant, survives a cold start, needs no permission and no signal.
2. **The OS's cached fix** (`getLastKnownPosition`) — usually about a second.
3. **A real fix** (`getCurrentPosition`, medium accuracy, 15 s cap) — can take
   ten seconds or more on a cold GPS.

Step 1 is a hard cut; steps 2 and 3 fly. Every step bails if the paddler has
already dragged the map — `onScrollListener` sets `_userMovedMap`, and a fix
arriving late must not yank the camera out from under them. Steps also bail if
the fix is outside the pan box, since flying there would just clamp to the edge
of Britain.

The seeded Cornwall region only appears on a first launch with location refused.

## OS integration — deliberately not done yet

Everything is stubbed and gated so the switcher can be built against it, but the
layer is off. What is already in place:

- `Basemap.os` appears in the layer sheet marked **Soon** and is not selectable.
- `MapConfig.osTileUrl` builds the OS Maps API raster ZXY URL from `OS_API_KEY`.
- `_ensureOsLayer()` adds the raster source and layer under the pins, in both
  switching paths, and no-ops if the style already carries it.
- `MapConfig.osAttribution` renders above the bottom action row whenever OS is
  the active layer — OS licensing wants visible acknowledgement, not just an
  entry in the attribution dialog.

Before turning it on:

- [ ] OS Data Hub Premium plan; note the £1,000/month free credit and where the
      per-transaction rate for OS Maps API actually lands.
- [ ] Check whether OS terms permit **caching or offline storage** of OS tiles.
      They likely do not, which means offline mode is satellite/plain only —
      worth knowing before promising paddlers offline maps.
- [ ] OS covers **Great Britain only**. Northern Ireland is a different agency,
      so the layer needs to disable itself outside GB rather than show blank.
- [ ] Decide the subscription mechanics, since this is the one layer with
      marginal cost per pan.

## Known gaps and things to verify on device

- **Pin size.** Pins are drawn to a bitmap at the device pixel ratio and placed
  with `iconSize: 1.0`. This assumes Mapbox treats the bytes as device pixels. If
  pins come out consistently too large or too small, `MapConfig.pinIconScale` is
  the single number to change — nothing else depends on it.
- **`pin_bitmap.dart` duplicates `eddy_pin.dart`'s geometry.** The map cannot
  host Flutter widgets, so the pin exists twice: once as a widget for sheets and
  the legend, once as canvas drawing for the map. Change one, change the other.
- **Annotations vs. style reloads.** Mapbox documents that runtime layers are
  discarded on style load but says nothing about annotation managers. The code
  rebuilds the manager on every style load rather than trusting either answer.
- **Gestures are untouched.** Disabling rotate and pitch would suit a one-handed,
  cold-fingers app, but the `GesturesSettings` field names weren't verified, so
  it was left out rather than guessed at.
- **Search doesn't move the camera.** Picking a spot from search opens its sheet
  but does not fly to it. `EddyMapController.flyToSpot` exists ready for this;
  it needs `showSearchSheet` to hand the spot back.
- **Offline is not built.** `TileStore` / `OfflineManager` are the APIs. Verify
  whether region downloads are fully covered by MAU or still capped per user —
  older SDK versions capped around 6,000 tiles each.

## Not the map's job

"Spots near me" is a Firestore query on a stored geohash, not a Mapbox call.
Directions to a launch spot should deep-link out to Apple or Google Maps rather
than pay for a Directions API.
