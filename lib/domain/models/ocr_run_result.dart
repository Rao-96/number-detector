import 'dart:ui';

import 'package:number_detectors/domain/models/detected_number.dart';

class OcrRunResult {
  const OcrRunResult({
    required this.detections,
    required this.imageSize,
  });

  final List<DetectedNumber> detections;
  final Size imageSize;
}

class LiveSessionFrame {
  const LiveSessionFrame({
    required this.frameIndex,
    required this.imagePath,
    required this.sessionDetections,
  });

  final int frameIndex;
  final String imagePath;
  final List<SessionDetection> sessionDetections;
}

class LiveOcrRunResult {
  const LiveOcrRunResult({
    required this.detections,
    required this.imageSize,
    required this.frames,
    required this.primaryImagePath,
  });

  final List<DetectedNumber> detections;
  final Size imageSize;
  final List<LiveSessionFrame> frames;
  final String primaryImagePath;
}
