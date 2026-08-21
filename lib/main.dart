import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' show MapboxOptions;

import 'core/map/map_config.dart';
import 'firebase_options.dart';
import 'core/theme/eddy_theme.dart';
import 'data/models/paddle_trip.dart';
import 'data/models/spot_report.dart';
import 'domain/controllers/paddle_session_controller.dart';
import 'domain/controllers/settings_controller.dart';
import 'presentation/screens/map/map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Everything backend — auth, spot data, report sync — hangs off this.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Must happen before any map is built. Absent a token the map degrades to the
  // schematic region map rather than failing, so this is not fatal.
  if (MapConfig.hasToken) {
    MapboxOptions.setAccessToken(MapConfig.accessToken);
  }

  await Hive.initFlutter();
  Hive.registerAdapter(PaddleTripAdapter());
  Hive.registerAdapter(TripPointAdapter());
  Hive.registerAdapter(SpotReportAdapter());
  await Hive.openBox<PaddleTrip>('tripBox');
  await Hive.openBox<SpotReport>('reportBox');

  Get.put(await SettingsController().init());
  final session = Get.put(PaddleSessionController());
  // Silently resume a paddle that was live when the app was killed.
  await session.hydrateIfActive();

  runApp(const EddyApp());
}

class EddyApp extends StatelessWidget {
  const EddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    return Obx(() => GetMaterialApp(
          title: 'Eddy',
          debugShowCheckedModeBanner: false,
          theme: eddyTheme(Brightness.light),
          darkTheme: eddyTheme(Brightness.dark),
          themeMode: settings.themeMode.value,
          home: const MapScreen(),
        ));
  }
}
