import 'dart:math';

import 'package:flutter/material.dart';
import 'package:number_detectors/core/camera/preview_coordinate_mapper.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/presentation/widgets/detection_bounding_box.dart';

class DetectionOverlay extends StatelessWidget {
  const DetectionOverlay({
    super.key,
    required this.imageSize,
    required this.detections,
    required this.onTapDetection,
    required this.onCopyDetection,
    this.coordinateMapper,
  });

  static const double minBoxSize = 24;

  final Size imageSize;
  final List<DetectedNumber> detections;
  final ValueChanged<DetectedNumber> onTapDetection;
  final ValueChanged<DetectedNumber> onCopyDetection;
  final PreviewCoordinateMapper? coordinateMapper;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final widgetSize = Size(constraints.maxWidth, constraints.maxHeight);

        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            for (final detection in detections)
              _buildBoundingBox(
                detection: detection,
                widgetSize: widgetSize,
              ),
          ],
        );
      },
    );
  }

  Widget _buildBoundingBox({
    required DetectedNumber detection,
    required Size widgetSize,
  }) {
    final rect = _mapDetectionRect(detection.boundingBox, widgetSize);
    final width = max(rect.width, minBoxSize).clamp(0.0, widgetSize.width);
    final height = max(rect.height, minBoxSize).clamp(0.0, widgetSize.height);
    final left =
        rect.left.clamp(0.0, max(0.0, widgetSize.width - width)).toDouble();
    final top =
        rect.top.clamp(0.0, max(0.0, widgetSize.height - height)).toDouble();

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: DetectionBoundingBox(
        value: detection.processedValue,
        confidence: detection.confidence,
        onTap: () => onTapDetection(detection),
        onLongPress: () => onCopyDetection(detection),
      ),
    );
  }

  Rect _mapDetectionRect(Rect source, Size widgetSize) {
    if (coordinateMapper != null) {
      return coordinateMapper!.mapRect(source, widgetSize);
    }

    final scaleX = widgetSize.width / imageSize.width;
    final scaleY = widgetSize.height / imageSize.height;
    final scale = min(scaleX, scaleY);
    final renderedWidth = imageSize.width * scale;
    final renderedHeight = imageSize.height * scale;
    final offsetX = (widgetSize.width - renderedWidth) / 2;
    final offsetY = (widgetSize.height - renderedHeight) / 2;

    return Rect.fromLTWH(
      offsetX + source.left * scale,
      offsetY + source.top * scale,
      source.width * scale,
      source.height * scale,
    );
  }
}
