import 'package:hive/hive.dart';

class TripPoint {
  final double lat;
  final double lng;
  const TripPoint(this.lat, this.lng);
}

/// A completed paddle. Private — trips never leave the device; only reports
/// the user chooses to post are shared.
class PaddleTrip extends HiveObject {
  String spotId;
  String spotName;
  DateTime date;
  int durationSeconds;
  double distanceMeters;
  double avgSpeedMph;
  double topSpeedMph;
  List<TripPoint> route;
  String conditionsSummary;

  PaddleTrip({
    required this.spotId,
    required this.spotName,
    required this.date,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.avgSpeedMph,
    required this.topSpeedMph,
    required this.route,
    required this.conditionsSummary,
  });

  double get distanceMiles => distanceMeters / 1609.344;

  String get durationLabel {
    final h = durationSeconds ~/ 3600;
    final m = (durationSeconds % 3600) ~/ 60;
    if (h > 0) return '$h h $m m';
    if (m > 0) return '$m m';
    return '$durationSeconds s';
  }
}

class TripPointAdapter extends TypeAdapter<TripPoint> {
  @override
  final int typeId = 1;

  @override
  TripPoint read(BinaryReader reader) =>
      TripPoint(reader.readDouble(), reader.readDouble());

  @override
  void write(BinaryWriter writer, TripPoint obj) {
    writer
      ..writeDouble(obj.lat)
      ..writeDouble(obj.lng);
  }
}

class PaddleTripAdapter extends TypeAdapter<PaddleTrip> {
  @override
  final int typeId = 0;

  @override
  PaddleTrip read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = reader.readByte(); i > 0; i--) reader.readByte(): reader.read(),
    };
    return PaddleTrip(
      spotId: fields[0] as String,
      spotName: fields[1] as String,
      date: fields[2] as DateTime,
      durationSeconds: fields[3] as int,
      distanceMeters: fields[4] as double,
      avgSpeedMph: fields[5] as double,
      topSpeedMph: fields[6] as double,
      route: (fields[7] as List).cast<TripPoint>(),
      conditionsSummary: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PaddleTrip obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.spotId)
      ..writeByte(1)
      ..write(obj.spotName)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.durationSeconds)
      ..writeByte(4)
      ..write(obj.distanceMeters)
      ..writeByte(5)
      ..write(obj.avgSpeedMph)
      ..writeByte(6)
      ..write(obj.topSpeedMph)
      ..writeByte(7)
      ..write(obj.route)
      ..writeByte(8)
      ..write(obj.conditionsSummary);
  }
}
