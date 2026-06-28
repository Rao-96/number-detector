import 'dart:ui';

import 'package:number_detectors/domain/models/calculation_step.dart';
import 'package:number_detectors/domain/models/detected_number.dart';

enum CaptureModeKind { live, capture, browser }

class HistoryDetectionData {
  const HistoryDetectionData({
    required this.rawText,
    required this.processedValue,
    required this.confidence,
    required this.boundingBox,
    required this.steps,
  });

  final String rawText;
  final String processedValue;
  final double confidence;
  final Rect boundingBox;
  final List<CalculationStep> steps;

  factory HistoryDetectionData.fromDetected(DetectedNumber detection) {
    return HistoryDetectionData(
      rawText: detection.rawText,
      processedValue: detection.processedValue,
      confidence: detection.confidence,
      boundingBox: detection.boundingBox,
      steps: detection.steps,
    );
  }

  DetectedNumber toDetected() {
    return DetectedNumber(
      rawText: rawText,
      boundingBox: boundingBox,
      normalizedKey: rawText,
      processedValue: processedValue,
      confidence: confidence,
      steps: steps,
    );
  }

  Map<String, dynamic> toJson() => {
        'rawText': rawText,
        'processedValue': processedValue,
        'confidence': confidence,
        'boundingBox': [
          boundingBox.left,
          boundingBox.top,
          boundingBox.right,
          boundingBox.bottom,
        ],
        'steps': steps
            .map(
              (step) => {
                'label': step.label,
                'expression': step.expression,
                'result': step.result,
              },
            )
            .toList(),
      };

  factory HistoryDetectionData.fromJson(Map<String, dynamic> json) {
    final box = (json['boundingBox'] as List).cast<num>();
    return HistoryDetectionData(
      rawText: json['rawText'] as String,
      processedValue: json['processedValue'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      boundingBox: Rect.fromLTRB(
        box[0].toDouble(),
        box[1].toDouble(),
        box[2].toDouble(),
        box[3].toDouble(),
      ),
      steps: (json['steps'] as List)
          .map(
            (step) => CalculationStep(
              label: step['label'] as String,
              expression: step['expression'] as String,
              result: step['result'] as String,
            ),
          )
          .toList(),
    );
  }
}

class LiveSessionFrameData {
  const LiveSessionFrameData({
    required this.frameIndex,
    required this.imagePath,
    required this.sessionDetections,
  });

  final int frameIndex;
  final String imagePath;
  final List<HistoryDetectionData> sessionDetections;

  Map<String, dynamic> toJson() => {
        'frameIndex': frameIndex,
        'imagePath': imagePath,
        'sessionDetections':
            sessionDetections.map((item) => item.toJson()).toList(),
      };

  factory LiveSessionFrameData.fromJson(Map<String, dynamic> json) {
    return LiveSessionFrameData(
      frameIndex: json['frameIndex'] as int,
      imagePath: json['imagePath'] as String,
      sessionDetections: (json['sessionDetections'] as List)
          .map(
            (item) =>
                HistoryDetectionData.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class CaptureHistoryRecord {
  const CaptureHistoryRecord({
    required this.id,
    required this.createdAt,
    required this.mode,
    required this.useCaseId,
    required this.useCaseName,
    required this.primaryImagePath,
    required this.imageWidth,
    required this.imageHeight,
    required this.detections,
    this.liveSessionFrames = const [],
  });

  final String id;
  final DateTime createdAt;
  final CaptureModeKind mode;
  final String useCaseId;
  final String useCaseName;
  final String primaryImagePath;
  final double imageWidth;
  final double imageHeight;
  final List<HistoryDetectionData> detections;
  final List<LiveSessionFrameData> liveSessionFrames;
}
