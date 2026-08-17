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

  /// Account that posted this report. Null for seed reports and for anything
  /// written before accounts existed — [author] stays the display name.
  String? authorId;

  /// Server-assigned id, set once the report has synced. Null means local-only,
  /// which is what a sync queue looks for.
  String? remoteId;

  SpotReport({
    required this.spotId,
    required ReportType type,
    required this.note,
    this.photoPath,
    this.photoLabel,
    required this.author,
    required this.postedAt,
    this.authorId,
    this.remoteId,
  }) : typeIndex = type.index;

  /// True while the report exists only on this device.
  bool get isPendingSync => remoteId == null;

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
    // Fields 7 and 8 were added after the first release. Records written by the
    // older adapter simply have no entry for them, so they read back as null.
    return SpotReport(
      spotId: fields[0] as String,
      type: ReportType.values[fields[1] as int],
      note: fields[2] as String,
      photoPath: fields[3] as String?,
      photoLabel: fields[4] as String?,
      author: fields[5] as String,
      postedAt: fields[6] as DateTime,
      authorId: fields[7] as String?,
      remoteId: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SpotReport obj) {
    writer
      ..writeByte(9)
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
      ..write(obj.postedAt)
      ..writeByte(7)
      ..write(obj.authorId)
      ..writeByte(8)
      ..write(obj.remoteId);
  }
}
