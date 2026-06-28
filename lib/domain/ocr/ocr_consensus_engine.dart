import 'dart:math';
import 'dart:ui';

import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/domain/ocr/number_parser.dart';
import 'package:number_detectors/domain/usecases/number_use_case.dart';

class OcrConsensusEngine {
  OcrConsensusEngine(this._parser);

  final NumberParser _parser;

  List<DetectedNumber> buildConsensus({
    required List<List<SessionDetection>> sessions,
    required NumberUseCase useCase,
    required Size imageSize,
    required AppSettings settings,
  }) {
    if (sessions.isEmpty) {
      return const [];
    }

    final flat = sessions.expand((session) => session).toList();
    if (flat.isEmpty) {
      return const [];
    }

    final clusters = _clusterDetections(flat, imageSize, settings);
    final totalSessions = sessions.length;
    final results = <DetectedNumber>[];

    for (final cluster in clusters) {
      final votes = <String, int>{};
      final rawByKey = <String, String>{};
      Rect? mergedBox;

      for (final detection in cluster) {
        votes.update(
          detection.normalizedKey,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        rawByKey.putIfAbsent(detection.normalizedKey, () => detection.rawText);
        mergedBox = mergedBox == null
            ? detection.boundingBox
            : detection.boundingBox.expandToInclude(mergedBox);
      }

      if (votes.isEmpty || mergedBox == null) {
        continue;
      }

      final bestEntry = votes.entries.reduce(
        (left, right) => left.value >= right.value ? left : right,
      );
      final confidence = bestEntry.value / totalSessions;

      if (confidence < settings.minConfidence) {
        continue;
      }

      final rawText = rawByKey[bestEntry.key] ?? bestEntry.key;
      final processed = useCase.process(rawText);

      results.add(
        DetectedNumber(
          rawText: rawText,
          boundingBox: mergedBox,
          normalizedKey: bestEntry.key,
          processedValue: processed.value,
          confidence: confidence,
          steps: processed.steps,
        ),
      );
    }

    return results;
  }

  List<SessionDetection> mapBlocksToSession(List<OcrTextBlock> blocks) {
    return _parser
        .extractFromBlocks(blocks)
        .map(
          (match) => SessionDetection(
            rawText: match.rawText,
            boundingBox: match.boundingBox,
            normalizedKey: match.normalizedKey,
          ),
        )
        .toList();
  }

  List<List<SessionDetection>> _clusterDetections(
    List<SessionDetection> detections,
    Size imageSize,
    AppSettings settings,
  ) {
    final threshold = _clusterThreshold(imageSize, settings);
    final clusters = <List<SessionDetection>>[];

    for (final detection in detections) {
      var placed = false;
      for (final cluster in clusters) {
        final anchor = cluster.first;
        if (_distance(anchor.boundingBox.center, detection.boundingBox.center) <=
            threshold) {
          cluster.add(detection);
          placed = true;
          break;
        }
      }

      if (!placed) {
        clusters.add([detection]);
      }
    }

    return clusters;
  }

  double _clusterThreshold(Size imageSize, AppSettings settings) {
    final diagonal = sqrt(
      imageSize.width * imageSize.width + imageSize.height * imageSize.height,
    );
    return diagonal * settings.clusterDistanceRatio;
  }

  double _distance(Offset a, Offset b) {
    final dx = a.dx - b.dx;
    final dy = a.dy - b.dy;
    return sqrt(dx * dx + dy * dy);
  }
}
