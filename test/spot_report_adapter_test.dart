import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:eddy/data/models/spot_enums.dart';
import 'package:eddy/data/models/spot_report.dart';

/// Guards the SpotReport Hive layout. Fields 7 (authorId) and 8 (remoteId) were
/// added ahead of the backend so that adding accounts and sync later does not
/// mean migrating live data on people's phones.
void main() {
  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('eddy_report_adapter');
    Hive.init(dir.path);
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(SpotReportAdapter());
    }
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('sync fields survive a write and reopen', () async {
    var box = await Hive.openBox<SpotReport>('adapterRoundTrip');
    await box.clear();
    await box.add(SpotReport(
      spotId: 'camel-01',
      type: ReportType.pollution,
      note: 'Outfall running hard after the storm.',
      author: 'Sam K.',
      postedAt: DateTime(2026, 8, 17, 9, 30),
      authorId: 'user_abc123',
      remoteId: 'rep_789',
    ));
    await box.close();

    box = await Hive.openBox<SpotReport>('adapterRoundTrip');
    final report = box.values.single;
    expect(report.authorId, 'user_abc123');
    expect(report.remoteId, 'rep_789');
    expect(report.author, 'Sam K.');
    expect(report.note, 'Outfall running hard after the storm.');
    expect(report.type, ReportType.pollution);
    expect(report.isPendingSync, isFalse);
    await box.close();
  });

  test('a report written without sync fields reads back as pending', () async {
    var box = await Hive.openBox<SpotReport>('adapterDefaults');
    await box.clear();
    await box.add(SpotReport(
      spotId: 'camel-01',
      type: ReportType.conditions,
      note: 'Flat and clean at high water.',
      author: 'Ellie R.',
      postedAt: DateTime(2026, 8, 17, 10, 0),
    ));
    await box.close();

    box = await Hive.openBox<SpotReport>('adapterDefaults');
    final report = box.values.single;
    expect(report.authorId, isNull);
    expect(report.remoteId, isNull);
    expect(report.isPendingSync, isTrue);
    await box.close();
  });
}
