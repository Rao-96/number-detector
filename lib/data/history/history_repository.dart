import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:number_detectors/data/history/history_database.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/domain/models/capture_history_record.dart';
import 'package:number_detectors/domain/models/ocr_run_result.dart';

class HistoryRepository {
  HistoryRepository(this._db, this._settings);

  final HistoryDatabase _db;
  final AppSettings Function() _settings;
  final _uuid = const Uuid();
  String? _historyRoot;

  Future<void> initialize() async {
    final docs = await getApplicationDocumentsDirectory();
    _historyRoot = p.join(docs.path, 'history');
    await Directory(_historyRoot!).create(recursive: true);
  }

  Future<List<CaptureHistoryRecord>> getAll() async {
    final rows = await (_db.select(_db.historyRecords)
          ..orderBy([(row) => drift.OrderingTerm.desc(row.createdAt)]))
        .get();
    return rows.map(_mapRow).toList();
  }

  Future<CaptureHistoryRecord?> getById(String id) async {
    final row = await (_db.select(_db.historyRecords)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  Future<void> saveCapture({
    required CaptureModeKind mode,
    required String sourceImagePath,
    required double imageWidth,
    required double imageHeight,
    required String useCaseId,
    required String useCaseName,
    required List<DetectedNumber> detections,
    LiveOcrRunResult? liveResult,
  }) async {
    final settings = _settings();
    if (!settings.autoSaveCaptures) {
      return;
    }

    await initialize();
    final id = _uuid.v4();
    final recordDir = Directory(p.join(_historyRoot!, id));
    await recordDir.create(recursive: true);

    final primaryPath = p.join(recordDir.path, 'primary.jpg');
    await File(sourceImagePath).copy(primaryPath);

    final detectionData =
        detections.map(HistoryDetectionData.fromDetected).toList();

    var liveFrames = <LiveSessionFrameData>[];
    if (liveResult != null) {
      for (final frame in liveResult.frames) {
        final framePath = p.join(
          recordDir.path,
          'frame_${frame.frameIndex}.jpg',
        );
        await File(frame.imagePath).copy(framePath);
        liveFrames.add(
          LiveSessionFrameData(
            frameIndex: frame.frameIndex,
            imagePath: framePath,
            sessionDetections: frame.sessionDetections
                .map(
                  (item) => HistoryDetectionData(
                    rawText: item.rawText,
                    processedValue: item.rawText,
                    confidence: 1,
                    boundingBox: item.boundingBox,
                    steps: const [],
                  ),
                )
                .toList(),
          ),
        );
      }
    }

    await _db.into(_db.historyRecords).insert(
          HistoryRecordsCompanion.insert(
            id: id,
            createdAt: DateTime.now(),
            mode: mode.name,
            useCaseId: useCaseId,
            useCaseName: useCaseName,
            primaryImagePath: primaryPath,
            imageWidth: imageWidth,
            imageHeight: imageHeight,
            detectionsJson: jsonEncode(
              detectionData.map((item) => item.toJson()).toList(),
            ),
            liveFramesJson: drift.Value(
              liveFrames.isEmpty
                  ? null
                  : jsonEncode(liveFrames.map((f) => f.toJson()).toList()),
            ),
          ),
        );

    await _prune(settings.maxHistoryItems);
  }

  Future<void> delete(String id) async {
    final record = await getById(id);
    if (record != null) {
      final dir = Directory(p.dirname(record.primaryImagePath));
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
    await (_db.delete(_db.historyRecords)..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  Future<void> clearAll() async {
    final records = await getAll();
    for (final record in records) {
      final dir = Directory(p.dirname(record.primaryImagePath));
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
    await _db.delete(_db.historyRecords).go();
  }

  Future<void> _prune(int maxItems) async {
    final all = await getAll();
    if (all.length <= maxItems) {
      return;
    }
    final toRemove = all.sublist(maxItems);
    for (final record in toRemove) {
      await delete(record.id);
    }
  }

  CaptureHistoryRecord _mapRow(HistoryRecord row) {
    final detections = (jsonDecode(row.detectionsJson) as List)
        .map(
          (item) => HistoryDetectionData.fromJson(item as Map<String, dynamic>),
        )
        .toList();

    final liveFramesRaw = row.liveFramesJson;
    final liveFrames = liveFramesRaw == null
        ? <LiveSessionFrameData>[]
        : (jsonDecode(liveFramesRaw) as List)
            .map(
              (item) =>
                  LiveSessionFrameData.fromJson(item as Map<String, dynamic>),
            )
            .toList();

    return CaptureHistoryRecord(
      id: row.id,
      createdAt: row.createdAt,
      mode: CaptureModeKind.values.byName(row.mode),
      useCaseId: row.useCaseId,
      useCaseName: row.useCaseName,
      primaryImagePath: row.primaryImagePath,
      imageWidth: row.imageWidth,
      imageHeight: row.imageHeight,
      detections: detections,
      liveSessionFrames: liveFrames,
    );
  }
}
