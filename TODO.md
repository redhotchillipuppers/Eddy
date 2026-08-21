# Eddy — road to v1

Everything between the current state (Cornwall demo, seeded data, Mapbox map
live, trip tracking real) and a shippable app.

Three lists, deliberately separate:

- **Functionality** — things that do not exist or do not work yet.
- **Placeholder filling** — things that exist but are faked, seeded or stubbed.
- **UI/UX** — things that work but are not right yet.

Ordering inside each list is roughly the order to do them in. `[!]` marks a
blocker for anything downstream of it.

---

## 1. Functionality

### 1.1 Backend and accounts

- [x] `[!]` **Wire up Firebase.** Project `eddy-bf616` configured via the
      FlutterFire CLI (Android/iOS/web); `Firebase.initializeApp` runs in
      `main()` before anything else. Unblocks everything below.
- [ ] `[!]` **Auth screen — sign-in gates the app.** Decided 2026-08-21,
      superseding the earlier anonymous-first plan: no login, no app. A
      dedicated auth screen (Apple/Google sign-in) sits before `MapScreen`;
      nothing renders without a signed-in user. Fill `SpotReport.authorId`
      from the signed-in uid — it is declared and never written. Note: offering
      Google sign-in on iOS obliges Sign in with Apple too (App Store rule).
- [ ] **Profile.** Display name and avatar initial. The search bar avatar is a
      hard-coded `'S'` and the composer footer says "Posted as Sam" (see §2.4).
- [ ] **Firestore schema for spots.** `SpotRepository` becomes a repository over
      Firestore, same `LaunchSpot`/`Conditions` shapes. Store a geohash per spot
      up front — "spots near me" is a geohash range query, not a Mapbox call.
- [ ] **Reports sync.** `SpotReport.remoteId` / `isPendingSync` are already
      modelled and never used. Needs: write-through to Firestore, a queue that
      retries local-only reports, and merge of remote reports into the sheet.
- [ ] **Photo upload.** Composer captures a photo to a device path
      (`SpotReport.photoPath`) and nothing ever uploads it. Needs Cloud Storage,
      a resize before upload, and a thumbnail URL on the report.
- [ ] **Moderation.** Report or hide a bad report, and rate-limit posting.
      Cheapest v1: a `flagged` counter, a report-this-report action, and a
      Firestore rule capping posts per user per hour.

### 1.2 Real conditions data

- [ ] `[!]` **Conditions service behind the existing `Conditions` model.** The
      model is already the right shape — nullable tide, nullable gauge,
      `windIsForecastOnly`. Everything below fills it.
- [ ] **Wind** — forecast provider (Met Office DataHub or Open-Meteo), per spot
      lat/lng, cached. Drives `windMph` / `gustMph` / `windDirection`.
- [ ] **Tide** — UKHO Admiralty API for the nearest station. Fills `TideInfo`,
      including `nowT`, which must be *computed from the clock*, not stored.
- [ ] **River gauge** — Environment Agency flood-monitoring API (free, no key).
      Fills `GaugeInfo`; map each river spot to a station id.
- [ ] **Derive `hazardState` and `freshness`** instead of storing them. Hazard =
      worst of (recent reports, gauge out of normal range, wind over threshold).
      Freshness = age of the newest report. Both are hand-set constants today.
- [ ] **Caching + offline conditions.** Last-known conditions with a "as of HH:MM"
      stamp beats a spinner on a riverbank with one bar of signal.
- [ ] **Failure states.** Every provider needs a "couldn't fetch" path that the
      panel can render without lying.

### 1.3 Map

- [x] **Search should move the camera.** `showSearchSheet` now takes the map
      controller and flies to the picked spot (when the real map is live) as its
      detail sheet opens.
- [ ] **Build the combined Mapbox Studio style** and set `EDDY_MAP_STYLE_URI`.
      Turns layer switching into a visibility toggle instead of a `setStyleURI`
      that discards runtime sources and rebuilds the annotation manager.
- [ ] **OS layer, end to end.** Data Hub plan and key, whether OS terms permit
      caching (probably not → offline is satellite/plain only), GB-only coverage
      handling outside GB, and the subscription/gating mechanics.
- [ ] **Offline regions.** `TileStore` / `OfflineManager`. Verify first whether
      region downloads are covered by MAU or capped per user — older SDKs capped
      around 6,000 tiles.
- [ ] **Pin clustering.** Seven spots is fine; a national spot list at zoom 6 is
      not.
- [ ] **Load only visible spots.** Bounding-box query on camera idle, so the map
      does not fetch the whole country.
- [ ] **Directions.** Deep-link to Apple/Google Maps from the spot sheet. Not a
      Directions API — that costs money for something the OS does free.

### 1.4 Contribution

- [ ] `[!]` **The gap-filling flow.** `_GapRow` in the spot sheet currently shows
      "Contribution flow coming soon". This is the whole community model — a
      sparse spot has to be fillable in a minute standing in a car park.
      One question per tap, typed answer or a short pick-list, writes to the spot.
- [ ] **Add a new spot.** Currently impossible; the spot list is a fixed array.
      Long-press the map → name, water type, and the same gap questions.
- [ ] **Edit / correct a spot fact.** Conflicting answers need a resolution rule
      — newest wins is fine for v1 if the history is kept.
- [ ] **Spot photos.** `photoLabels` are strings describing photos that do not
      exist. Real photos need capture, upload, moderation and a viewer.

### 1.5 Trips

- [ ] `[!]` **Background location.** The tracking screen only records while the
      app is foregrounded. A phone in a dry bag will drop the whole paddle.
      Needs a foreground service on Android, background modes on iOS, and a
      notification while tracking.
- [ ] **Route on the real map during tracking.** Tracking still draws over the
      schematic backdrop and squashes the route into a hard-coded rectangle of
      the artwork (`0.25 + dx * 0.55`, `0.6 + dy * 0.28`). Should be a real
      Mapbox line layer.
- [ ] **Route on the real map in the summary + log.** Same for `RouteSummaryMap`
      and `RouteSparkline` (the sparkline is arguably fine as a painter).
- [ ] **Delete a trip.** No way to remove one. Also no export (GPX) — worth
      having when trips are private and the app might be replaced.
- [ ] **"Start paddle" from the map picks the wrong spot.** It hard-codes
      `spots.first`. Should use the nearest spot, or ask.
- [ ] **Crash/kill resume is journalled but never surfaced.** `hydrateIfActive()`
      restores a live session silently and the user lands on the map with no
      indication a paddle is running. Needs a "paddle in progress" banner.

### 1.6 Platform and release

- [ ] **Location permission rationale** before the OS prompt, and a real recovery
      path from "denied forever" (deep-link to settings).
- [ ] **App icon and launch screen.** Still Flutter defaults.
- [ ] **Analytics + crash reporting** (Crashlytics), with a privacy stance that
      matches "your trips are private".
- [ ] **Privacy policy and terms** — required by both stores, and Eddy handles
      location.
- [ ] **Store listings**, screenshots, TestFlight/internal track.
- [ ] **`.vscode/launch.json`** with `--dart-define-from-file=mapbox.env.json`.
      Remote tooling cannot write this file — has to be done by hand once, and
      it stops the silent "map didn't change" failure.
- [ ] **CI**: `flutter analyze` + `flutter test` on push.

---

## 2. Placeholder filling

Everything here already renders. It is just not true yet.

### 2.1 Spot data

- [ ] `[!]` **Seven seeded Cornwall spots** in `SpotRepository` are the entire
      dataset. Decide the launch region and get real spots into it.
- [ ] **Lat/lng are approximate.** The seed comment says so: "good enough to land
      the pin on the right stretch of water, not surveyed." Verify each against
      aerial/OS imagery before the region ships — a launch pin 100 m into a field
      is worse than no pin.
- [ ] **`distanceMiles` is a stored constant.** It is a distance from nothing.
      Compute from the user's position; it is shown in search rows and the sheet
      header ("5.6 mi away") and is currently fiction.
- [ ] **`updatedLabel`** ("updated 2 h ago") is a hand-written string, not derived
      from any timestamp. Derive it, or drop it.
- [ ] **`recordedCount`** (the completeness ring, "2 of 9 things recorded") is a
      hand-set integer. Count the fields that are actually populated.
- [ ] **`mapX`/`mapY`** — fractions of the schematic map's design space. Only used
      by the token-less fallback. Keep for tests, but they should not be required
      constructor fields on a Firestore-backed model.

### 2.2 Conditions

- [ ] **Every conditions value is a hard-coded const.** Six of the seven spots
      share the identical "9 mph gusting 14, SW" — anyone opening two spots side
      by side will spot it immediately.
- [ ] **The tide curve is frozen.** `nowT: 0.47` is a stored constant, so "now"
      never moves along the curve and the times (`15:42`, `21:58`) never change.
- [ ] **Only Wadebridge has tide or gauge data.** The sparse path is correct
      behaviour, but right now it is the default for six of seven spots.
- [ ] **The gauge station** ("Camel at Denby", "normal 0.3–0.7") is invented.

### 2.3 Reports

- [ ] **Seed reports are fictional and only exist for `wadebridge`** — Sam K.,
      Ellie R., Priya M. Remove them the moment reports are real, and be careful
      they never ship to a real user as if written by real people.
- [ ] **`seedReports` regenerates timestamps from `DateTime.now()` on every
      call**, so the demo reports are eternally "2 h ago".
- [ ] **Photo labels** ("photo — glassy water at the slip") stand in for photos.
      `PhotoPlaceholder` renders a striped box from them.

### 2.4 Identity

- [ ] **Author is hard-coded `'Sam K.'`** in the report composer.
- [ ] **The avatar in the search bar is a hard-coded letter `'S'`** on a brand
      circle.
- [ ] **"Posted as Sam · visible to paddlers straight away"** is a fixed string
      under the post button.

### 2.5 Fallbacks that are honest, but temporary

- [ ] **Schematic map** — the correct degraded state when there is no token, and
      it keeps widget tests off platform views. Keep it, but confirm it never
      reaches a real user (it currently looks like a working map, not an error).
- [ ] **`pin_bitmap.dart` duplicates `eddy_pin.dart`'s geometry** by necessity —
      Mapbox cannot host Flutter widgets. Not removable, but it needs a test that
      fails when the two drift apart.

---

## 3. UI/UX

### 3.1 Correctness / accessibility

- [x] `[!]` **`_SegmentRow` selected segment has a dead `onPressed: () {}`.**
      Now forwards to the real `onSelect` handler — re-selecting is an
      idempotent set, and taps can never be silently swallowed when the
      segments gain state.
- [ ] **Dynamic Type / text scaling.** The design pins font sizes; check the
      oversized tracking readout and the stat tiles at 200% text scale.
- [ ] **Contrast check on the glass panels** over satellite imagery. Dark aerial
      photography under a translucent panel is the worst case, and this is an app
      explicitly designed for bright sun.
- [ ] **Screen reader pass.** The map layer and locate buttons have `Semantics`
      labels; pins, the completeness ring, the tide curve and the hazard status
      dot do not.
- [ ] **Colour-only hazard encoding.** Hazard state is carried by pin colour with
      a text label only inside the sheet. The legend helps; a shape difference on
      the pin would help more.

### 3.2 Missing states

- [ ] **Loading states.** Nothing anywhere shows a pending state — once
      conditions are fetched, every panel needs one.
- [ ] **Error / offline states.** Same. "Couldn't reach the tide service" needs a
      designed slot in `ConditionsPanel`.
- [x] **Empty search results.** The sheet now shows "No spots match" for a
      query that matches no spot.
- [ ] **First-run.** No onboarding, no explanation of the pin colours before the
      first map, no location-permission rationale.

### 3.3 Interaction

- [ ] **Gestures on the map are untouched.** Disabling rotate and pitch suits a
      one-handed, cold-fingers app. Left out because the `GesturesSettings` field
      names were not verified — verify and set them.
- [ ] **Pin size on a real device is unproven.** `MapConfig.pinIconScale` is the
      single knob if pins come out wrong; the assumption (bitmap bytes treated as
      device pixels, `iconSize: 1.0`) has never been seen on a real map.
- [ ] **Selected-pin state.** Tapping a pin opens the sheet but the pin itself
      does not change, so it is unclear which one is open.
- [ ] **Filter chips do not say how many.** "Sea / River / Lake" with no counts,
      and no feedback when a filter empties the map.
- [ ] **No pull-to-refresh** anywhere, which will feel wrong once conditions are
      live.
- [ ] **Tracking screen's right-hand slot is an empty 76 px `SizedBox`** balancing
      the End button. Either put the lock/lap control there or centre the pair.
- [ ] **`PopScope(canPop: false)` with no confirmation.** Back is blocked during a
      paddle, which is right, but the user gets no explanation of why.
- [ ] **Trip summary has two competing buttons** — "Turn this into a report" and
      "Save to trip log" — but the trip is *already saved* by the time the screen
      appears. The second button only navigates. Rename or remove.
- [ ] **Composer's posting state is not blocking.** `_posting` swaps the label to
      "Posting…" and swaps `onPressed` for `() {}`; a disabled button would read
      better than a live one that ignores taps.

### 3.4 Polish

- [ ] **Haptics** on pin tap, on pause/resume, on post. Matters for a device used
      with cold or wet hands.
- [ ] **Sheet transitions.** All sheets are default `showModalBottomSheet`; the
      spot sheet in particular wants a drag-to-expand between the sparse and rich
      heights.
- [ ] **Landscape.** Untested. Probably lock to portrait for v1 and say so.
- [ ] **Tablet.** The zoom floor already adapts to screen width; the layout does
      not.
- [ ] **Golden tests** for the pin matrix (4 hazard states × 3 freshness states)
      and both spot-sheet layouts.
