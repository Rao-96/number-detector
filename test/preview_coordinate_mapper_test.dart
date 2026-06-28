import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_detectors/core/camera/preview_coordinate_mapper.dart';

CameraValue _testCameraValue({
  DeviceOrientation orientation = DeviceOrientation.portraitUp,
  Size previewSize = const Size(1280, 720),
}) {
  return CameraValue(
    isInitialized: true,
    isRecordingVideo: false,
    isTakingPicture: false,
    isStreamingImages: false,
    isRecordingPaused: false,
    flashMode: FlashMode.off,
    exposureMode: ExposureMode.auto,
    focusMode: FocusMode.auto,
    exposurePointSupported: false,
    focusPointSupported: false,
    deviceOrientation: orientation,
    lockedCaptureOrientation: null,
    recordingOrientation: null,
    isPreviewPaused: false,
    previewSize: previewSize,
    previewPauseOrientation: null,
    description: const CameraDescription(
      name: 'test',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
    ),
  );
}

void main() {
  test('mapPoint stays within widget bounds for portrait preview', () {
    const imageSize = Size(720, 1280);
    const widgetSize = Size(360, 640);
    final mapper = PreviewCoordinateMapper(
      imageSize: imageSize,
      cameraValue: _testCameraValue(),
    );

    final mapped = mapper.mapPoint(const Offset(360, 640), widgetSize);
    expect(mapped.dx, greaterThanOrEqualTo(0));
    expect(mapped.dy, greaterThanOrEqualTo(0));
    expect(mapped.dx, lessThanOrEqualTo(widgetSize.width));
    expect(mapped.dy, lessThanOrEqualTo(widgetSize.height));
  });

  test('mapRect preserves non-zero size', () {
    const imageSize = Size(100, 100);
    const widgetSize = Size(200, 200);
    final mapper = PreviewCoordinateMapper(
      imageSize: imageSize,
      cameraValue: _testCameraValue(previewSize: const Size(100, 100)),
    );

    final mapped = mapper.mapRect(
      const Rect.fromLTWH(10, 10, 20, 20),
      widgetSize,
    );
    expect(mapped.width, greaterThan(0));
    expect(mapped.height, greaterThan(0));
  });

  test('mapRect scales bbox dimensions proportionally', () {
    const imageSize = Size(720, 1280);
    const widgetSize = Size(360, 640);
    final mapper = PreviewCoordinateMapper(
      imageSize: imageSize,
      cameraValue: _testCameraValue(),
    );

    const source = Rect.fromLTWH(100, 200, 80, 40);
    final mapped = mapper.mapRect(source, widgetSize);

    expect(mapped.width, closeTo(source.width * (widgetSize.width / imageSize.width), 8));
    expect(mapped.height, closeTo(source.height * (widgetSize.height / imageSize.height), 8));
    expect(mapped.left, greaterThanOrEqualTo(0));
    expect(mapped.top, greaterThanOrEqualTo(0));
  });
}
