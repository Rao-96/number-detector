import 'dart:ui';

import 'package:number_detectors/domain/models/calculation_step.dart';

class DetectedNumber {
  const DetectedNumber({
    required this.rawText,
    required this.boundingBox,
    required this.normalizedKey,
    required this.processedValue,
    required this.confidence,
    required this.steps,
  });

  final String rawText;
  final Rect boundingBox;
  final String normalizedKey;
  final String processedValue;
  final double confidence;
  final List<CalculationStep> steps;

  DetectedNumber copyWith({
    String? rawText,
    Rect? boundingBox,
    String? normalizedKey,
    String? processedValue,
    double? confidence,
    List<CalculationStep>? steps,
  }) {
    return DetectedNumber(
      rawText: rawText ?? this.rawText,
      boundingBox: boundingBox ?? this.boundingBox,
      normalizedKey: normalizedKey ?? this.normalizedKey,
      processedValue: processedValue ?? this.processedValue,
      confidence: confidence ?? this.confidence,
      steps: steps ?? this.steps,
    );
  }
}

class OcrTextBlock {
  const OcrTextBlock({
    required this.text,
    required this.boundingBox,
  });

  final String text;
  final Rect boundingBox;
}

class SessionDetection {
  const SessionDetection({
    required this.rawText,
    required this.boundingBox,
    required this.normalizedKey,
  });

  final String rawText;
  final Rect boundingBox;
  final String normalizedKey;
}
