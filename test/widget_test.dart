import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:eddy/core/theme/eddy_theme.dart';
import 'package:eddy/data/models/paddle_trip.dart';
import 'package:eddy/data/models/spot_report.dart';
import 'package:eddy/data/services/spot_repository.dart';
import 'package:eddy/domain/controllers/paddle_session_controller.dart';
import 'package:eddy/domain/controllers/settings_controller.dart';
import 'package:eddy/presentation/screens/log/trip_log_screen.dart';
import 'package:eddy/presentation/screens/map/legend_sheet.dart';
import 'package:eddy/presentation/screens/map/map_screen.dart';
import 'package:eddy/presentation/screens/spot/spot_sheet.dart';
import 'package:eddy/presentation/screens/summary/trip_summary_screen.dart';
import 'package:eddy/presentation/widgets/eddy_pin.dart';

Future<void> _bootstrap() async {
  SharedPreferences.setMockInitialValues({});
  final dir = await Directory.systemTemp.createTemp('eddy_test');
  Hive.init(dir.path);
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(PaddleTripAdapter());
    Hive.registerAdapter(TripPointAdapter());
    Hive.registerAdapter(SpotReportAdapter());
  }
  await Hive.openBox<PaddleTrip>('tripBox');
  await Hive.openBox<SpotReport>('reportBox');
  Get.put(await SettingsController().init());
  Get.put(PaddleSessionController());
}

Widget _app(Widget home) => GetMaterialApp(
      theme: eddyTheme(Brightness.light),
      home: home,
    );

/// iPhone-ish logical viewport so layouts match the design space.
void _phoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(_bootstrap);

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets('map shows all pins and core controls', (tester) async {
    _phoneViewport(tester);
    await tester.pumpWidget(_app(const MapScreen()));
    expect(find.byType(EddyPin), findsNWidgets(7));
    expect(find.text('Search launch spots'), findsOneWidget);
    expect(find.text('Start paddle'), findsOneWidget);
    expect(find.text('Trip log'), findsOneWidget);
    expect(find.text('Pin key'), findsOneWidget);
  });

  testWidgets('filter chips narrow pins by water type', (tester) async {
    _phoneViewport(tester);
    await tester.pumpWidget(_app(const MapScreen()));
    await tester.tap(find.text('River'));
    await tester.pump();
    expect(find.byType(EddyPin), findsNWidgets(2));
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(find.byType(EddyPin), findsNWidgets(7));
  });

  testWidgets('rich spot sheet shows conditions and reports', (tester) async {
    _phoneViewport(tester);
    await tester.pumpWidget(_app(const MapScreen()));
    await tester.tap(find.byKey(const Key('pin-wadebridge')));
    await tester.pumpAndSettle();
    expect(find.text('Wadebridge Slipway'), findsOneWidget);
    expect(find.text('No known hazards'), findsOneWidget);
    expect(find.text('Tide falling'), findsOneWidget);
    final sheetList = find
        .descendant(
          of: find.byType(SpotSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(find.text('ACCESS'), 200,
        scrollable: sheetList);
    expect(find.text('ACCESS'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('Tree down'), 200,
        scrollable: sheetList);
    expect(find.textContaining('Tree down'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Paddle here'), 200,
        scrollable: sheetList);
    expect(find.text('Paddle here'), findsOneWidget);
  });

  testWidgets('sparse spot sheet shows completeness and gap prompts',
      (tester) async {
    _phoneViewport(tester);
    await tester.pumpWidget(_app(const MapScreen()));
    await tester.tap(find.byKey(const Key('pin-siblyback')));
    await tester.pumpAndSettle();
    expect(find.text('No recent information'), findsOneWidget);
    expect(find.textContaining('2 of 9 things recorded'), findsOneWidget);
    expect(find.text('Where do you park?'), findsOneWidget);
    final sheetList = find
        .descendant(
          of: find.byType(SpotSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(find.text('No reports yet'), 200,
        scrollable: sheetList);
    expect(find.text('No reports yet'), findsOneWidget);
  });

  testWidgets('legend shows every hazard x freshness combination',
      (tester) async {
    _phoneViewport(tester);
    await tester.pumpWidget(_app(const MapScreen()));
    await tester.tap(find.text('Pin key'));
    await tester.pumpAndSettle();
    expect(find.text('Reading the pins'), findsOneWidget);
    // 4 hazard rows x 3 freshness columns.
    expect(
      find.descendant(
        of: find.byType(LegendSheet),
        matching: find.byType(EddyPin),
      ),
      findsNWidgets(12),
    );
  });

  testWidgets('trip log is empty then lists a saved trip', (tester) async {
    _phoneViewport(tester);
    await tester.pumpWidget(_app(const TripLogScreen()));
    expect(find.text('No paddles yet'), findsOneWidget);

    final spot = SpotRepository.instance.spots.first;
    await tester.runAsync(() => Hive.box<PaddleTrip>('tripBox').add(PaddleTrip(
          spotId: spot.id,
          spotName: spot.name,
          date: DateTime.now(),
          durationSeconds: 4322,
          distanceMeters: 6100,
          avgSpeedMph: 3.1,
          topSpeedMph: 5.4,
          route: const [
            TripPoint(50.517, -4.836),
            TripPoint(50.519, -4.840),
            TripPoint(50.522, -4.842),
          ],
          conditionsSummary: 'Wind SW 12 mph, gusting 18 mph.',
        )));
    await tester.pump();
    expect(find.text('Wadebridge Slipway'), findsOneWidget);
    expect(find.textContaining('1 h 12 m'), findsOneWidget);
  });

  testWidgets('trip summary renders stats and report bridge', (tester) async {
    _phoneViewport(tester);
    final trip = Hive.box<PaddleTrip>('tripBox').values.first;
    await tester.pumpWidget(_app(TripSummaryScreen(trip: trip)));
    expect(find.text('Paddle complete'), findsOneWidget);
    expect(find.text('TIME'), findsOneWidget);
    expect(find.text('1 h 12 m'), findsOneWidget);
    expect(find.text('Turn this into a report'), findsOneWidget);
    expect(
      find.text('Your trips are private. Only reports you post are shared.'),
      findsOneWidget,
    );
  });
}
