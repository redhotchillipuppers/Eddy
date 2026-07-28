import 'package:hive/hive.dart';

import 'spot_enums.dart';

/// A community report on a spot. User-posted reports persist in Hive;
/// seed reports ship with the spot data.
class SpotReport extends HiveObject {
  String spotId;
  int typeIndex;
  String note;
  String? photoPath;
  String? photoLabel;
  String author;
  DateTime postedAt;

  SpotReport({
    required this.spotId,
    required ReportType type,
    required this.note,
    this.photoPath,
    this.photoLabel,
    required this.author,
    required this.postedAt,
  }) : typeIndex = type.index;

  ReportType get type => ReportType.values[typeIndex];

  String get whenLabel {
    final diff = DateTime.now().difference(postedAt);
    if (diff.inMinutes < 60) return 'just now';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays == 1) return 'yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final weeks = (diff.inDays / 7).floor();
    return weeks == 1 ? 'last week' : '$weeks wks ago';
  }
}

class SpotReportAdapter extends TypeAdapter<SpotReport> {
  @override
  final int typeId = 2;

  @override
  SpotReport read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = reader.readByte(); i > 0; i--) reader.readByte(): reader.read(),
    };
    return SpotReport(
      spotId: fields[0] as String,
      type: ReportType.values[fields[1] as int],
      note: fields[2] as String,
      photoPath: fields[3] as String?,
      photoLabel: fields[4] as String?,
      author: fields[5] as String,
      postedAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SpotReport obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.spotId)
      ..writeByte(1)
      ..write(obj.typeIndex)
      ..writeByte(2)
      ..write(obj.note)
      ..writeByte(3)
      ..write(obj.photoPath)
      ..writeByte(4)
      ..write(obj.photoLabel)
      ..writeByte(5)
      ..write(obj.author)
      ..writeByte(6)
      ..write(obj.postedAt);
  }
}
