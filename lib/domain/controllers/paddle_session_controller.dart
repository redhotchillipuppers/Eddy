import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/launch_spot.dart';
import '../../data/models/paddle_trip.dart';

/// Live paddle session: GPS route, distance, current speed, pause/resume.
/// Journals to SharedPreferences each update so a killed app can resume the
/// session on next launch.
class PaddleSessionController extends GetxController {
  static const _journalKey = 'paddle_session_current';
  static const double _minMoveMeters = 5.0;
  // Reject fixes with worse horizontal accuracy — cold-start or sheltered
  // fixes can spike to 50–100m and inflate distance while rafted up.
  static const double _maxAccuracyMeters = 20.0;
  static const double _metersPerMile = 1609.344;

  final RxBool isActive = false.obs;
  final RxBool isPaused = false.obs;
  final RxString spotId = ''.obs;
  final RxString spotName = ''.obs;
  final RxList<TripPoint> route = <TripPoint>[].obs;
  final RxDouble distanceMeters = 0.0.obs;
  final RxInt elapsedSeconds = 0.obs;
  final RxDouble currentSpeedMph = 0.0.obs;
  final RxDouble topSpeedMph = 0.0.obs;

  /// Set when a session ends, for the summary screen.
  final Rx<PaddleTrip?> lastTrip = Rx<PaddleTrip?>(null);

  StreamSubscription<Position>? _positionSub;
  Timer? _ticker;
  DateTime? _segmentStart;
  int _accumulatedSeconds = 0;

  Future<void> hydrateIfActive() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_journalKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        await prefs.remove(_journalKey);
        return;
      }
      spotId.value = data['spotId'] as String;
      spotName.value = data['spotName'] as String;
      distanceMeters.value = (data['distance'] as num).toDouble();
      _accumulatedSeconds = (data['accumulated'] as num).toInt();
      route.value = (data['route'] as List)
          .map((p) => TripPoint((p as List)[0] as double, p[1] as double))
          .toList();
      topSpeedMph.value = (data['topSpeed'] as num?)?.toDouble() ?? 0.0;
      final seg = data['segmentStart'] as String?;
      isActive.value = true;
      if (seg != null) {
        _segmentStart = DateTime.parse(seg);
        isPaused.value = false;
        _startTicker();
        _startStream();
      } else {
        isPaused.value = true;
        elapsedSeconds.value = _accumulatedSeconds;
      }
    } catch (e) {
      debugPrint('PaddleSession hydrate failed: $e');
      await prefs.remove(_journalKey);
    }
  }

  Future<void> start(LaunchSpot spot) async {
    if (isActive.value) return;
    spotId.value = spot.id;
    spotName.value = spot.name;
    route.clear();
    distanceMeters.value = 0.0;
    elapsedSeconds.value = 0;
    currentSpeedMph.value = 0.0;
    topSpeedMph.value = 0.0;
    _accumulatedSeconds = 0;
    _segmentStart = DateTime.now();
    isActive.value = true;
    isPaused.value = false;

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      route.add(TripPoint(pos.latitude, pos.longitude));
    } catch (e) {
      debugPrint('Initial position fetch failed: $e');
    }

    await _persist();
    _startTicker();
    _startStream();
  }

  void togglePause() {
    if (!isActive.value) return;
    if (isPaused.value) {
      _segmentStart = DateTime.now();
      isPaused.value = false;
      _startTicker();
      _startStream();
    } else {
      _accumulatedSeconds = _currentElapsed();
      _segmentStart = null;
      isPaused.value = true;
      currentSpeedMph.value = 0.0;
      _ticker?.cancel();
      _positionSub?.cancel();
      _positionSub = null;
    }
    _persist();
  }

  Future<PaddleTrip?> stop(String conditionsSummary) async {
    if (!isActive.value) return null;

    await _positionSub?.cancel();
    _positionSub = null;
    _ticker?.cancel();
    _ticker = null;

    final totalSeconds = _currentElapsed();
    final miles = distanceMeters.value / _metersPerMile;
    final hours = totalSeconds / 3600.0;
    final avgMph = hours > 0 ? miles / hours : 0.0;

    final trip = PaddleTrip(
      spotId: spotId.value,
      spotName: spotName.value,
      date: DateTime.now(),
      durationSeconds: totalSeconds,
      distanceMeters: distanceMeters.value,
      avgSpeedMph: avgMph,
      topSpeedMph: topSpeedMph.value,
      route: route.toList(growable: false),
      conditionsSummary: conditionsSummary,
    );
    await Hive.box<PaddleTrip>('tripBox').add(trip);
    lastTrip.value = trip;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_journalKey);

    isActive.value = false;
    isPaused.value = false;
    route.clear();
    distanceMeters.value = 0.0;
    elapsedSeconds.value = 0;
    currentSpeedMph.value = 0.0;
    topSpeedMph.value = 0.0;
    _accumulatedSeconds = 0;
    _segmentStart = null;
    return trip;
  }

  int _currentElapsed() {
    final seg = _segmentStart;
    if (seg == null) return _accumulatedSeconds;
    return _accumulatedSeconds + DateTime.now().difference(seg).inSeconds;
  }

  void _startTicker() {
    _ticker?.cancel();
    elapsedSeconds.value = _currentElapsed();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSeconds.value = _currentElapsed();
    });
  }

  void _startStream() {
    _positionSub?.cancel();
    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
    _positionSub = Geolocator.getPositionStream(locationSettings: settings)
        .listen(_onPosition, onError: (e) {
      debugPrint('Position stream error: $e');
    });
  }

  void _onPosition(Position position) {
    if (position.accuracy > _maxAccuracyMeters) return;

    final mph = position.speed * 3600 / _metersPerMile;
    if (mph.isFinite && mph >= 0) {
      currentSpeedMph.value = mph;
      if (mph > topSpeedMph.value) topSpeedMph.value = mph;
    }

    final point = TripPoint(position.latitude, position.longitude);
    if (route.isEmpty) {
      route.add(point);
      _persist();
      return;
    }
    final last = route.last;
    final meters = Geolocator.distanceBetween(
      last.lat,
      last.lng,
      point.lat,
      point.lng,
    );
    if (meters >= _minMoveMeters) {
      route.add(point);
      distanceMeters.value += meters;
      _persist();
    }
  }

  Future<void> _persist() async {
    if (!isActive.value) return;
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'spotId': spotId.value,
      'spotName': spotName.value,
      'distance': distanceMeters.value,
      'accumulated': _accumulatedSeconds,
      'segmentStart': _segmentStart?.toIso8601String(),
      'route': route.map((p) => [p.lat, p.lng]).toList(),
      'topSpeed': topSpeedMph.value,
    };
    await prefs.setString(_journalKey, jsonEncode(data));
  }

  @override
  void onClose() {
    _positionSub?.cancel();
    _ticker?.cancel();
    super.onClose();
  }
}
