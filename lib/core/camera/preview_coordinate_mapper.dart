import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

/// Maps OCR bounding boxes from capture-image space to live preview widget space.
class PreviewCoordinateMapper {
  const PreviewCoordinateMapper({
    required this.imageSize,
    required this.cameraValue,
  });

  final Size imageSize;
  final CameraValue cameraValue;

  Offset mapPoint(Offset point, Size widgetSize) {
    if (imageSize.width <= 0 || imageSize.height <= 0) {
      return point;
    }

    final orientedImageSize = _orientedImageSize(imageSize, cameraValue);
    final normalized = Offset(
      point.dx / imageSize.width,
      point.dy / imageSize.height,
    );
    final orientedPoint = _mapNormalizedToOriented(
      normalized,
      imageSize,
      orientedImageSize,
      cameraValue,
    );

    return _mapOrientedToWidget(orientedPoint, orientedImageSize, widgetSize);
  }

  Rect mapRect(Rect rect, Size widgetSize) {
    final topLeft = mapPoint(rect.topLeft, widgetSize);
    final bottomRight = mapPoint(rect.bottomRight, widgetSize);
    return Rect.fromPoints(topLeft, bottomRight);
  }

  static Size _orientedImageSize(Size size, CameraValue value) {
    final rotation = _quarterTurns(value);
    if (rotation.isOdd) {
      return Size(size.height, size.width);
    }
    return size;
  }

  static int _quarterTurns(CameraValue value) {
    return switch (value.deviceOrientation) {
      DeviceOrientation.landscapeLeft => 3,
      DeviceOrientation.landscapeRight => 1,
      DeviceOrientation.portraitDown => 2,
      DeviceOrientation.portraitUp => 0,
    };
  }

  static Offset _mapNormalizedToOriented(
    Offset normalized,
    Size sourceSize,
    Size orientedSize,
    CameraValue value,
  ) {
    final sourcePoint = Offset(
      normalized.dx * sourceSize.width,
      normalized.dy * sourceSize.height,
    );

    return switch (_quarterTurns(value)) {
      0 => sourcePoint,
      1 => Offset(sourcePoint.dy, sourceSize.width - sourcePoint.dx),
      2 => Offset(
          sourceSize.width - sourcePoint.dx,
          sourceSize.height - sourcePoint.dy,
        ),
      _ => Offset(sourceSize.height - sourcePoint.dy, sourcePoint.dx),
    };
  }

  static Offset _mapOrientedToWidget(
    Offset orientedPoint,
    Size orientedImageSize,
    Size widgetSize,
  ) {
    final scaleX = widgetSize.width / orientedImageSize.width;
    final scaleY = widgetSize.height / orientedImageSize.height;
    final scale = max(scaleX, scaleY);

    final renderedWidth = orientedImageSize.width * scale;
    final renderedHeight = orientedImageSize.height * scale;
    final offsetX = (widgetSize.width - renderedWidth) / 2;
    final offsetY = (widgetSize.height - renderedHeight) / 2;

    return Offset(
      offsetX + orientedPoint.dx * scale,
      offsetY + orientedPoint.dy * scale,
    );
  }
}
