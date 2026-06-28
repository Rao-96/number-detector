import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/domain/models/capture_history_record.dart';
import 'package:number_detectors/domain/models/ocr_run_result.dart';
import 'package:number_detectors/presentation/providers/bootstrap_providers.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';
import 'package:number_detectors/presentation/providers/settings_providers.dart';
import 'package:number_detectors/presentation/providers/use_case_providers.dart';

class OcrSessionRunner {
  OcrSessionRunner(this._ref);

  final Ref _ref;

  Future<List<DetectedNumber>> runOnFile({
    required String path,
    required Size imageSize,
    required CaptureModeKind mode,
  }) async {
    final settings = _ref.read(appSettingsProvider);
    final ocr = _ref.read(mlKitOcrServiceProvider);
    final engine = _ref.read(ocrConsensusEngineProvider);
    final useCase = _ref.read(activeUseCaseProvider);

    final sessions = <List<SessionDetection>>[];

    for (var i = 0; i < settings.stillSessionCount; i++) {
      final blocks = await ocr.recognizeFile(
        path,
        inputScale: settings.ocrInputScale,
      );
      sessions.add(engine.mapBlocksToSession(blocks));
      if (i < settings.stillSessionCount - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }

    final detections = engine.buildConsensus(
      sessions: sessions,
      useCase: useCase,
      imageSize: imageSize,
      settings: settings,
    );

    await _maybeSaveHistory(
      mode: mode,
      sourceImagePath: path,
      imageWidth: imageSize.width,
      imageHeight: imageSize.height,
      detections: detections,
    );

    return detections;
  }

  Future<LiveOcrRunResult> runLiveSessions({
    required Future<String?> Function() captureFrame,
    required Future<Size> Function(String path) readImageSize,
  }) async {
    final settings = _ref.read(appSettingsProvider);
    final sessions = <List<SessionDetection>>[];
    final frames = <LiveSessionFrame>[];
    final ocr = _ref.read(mlKitOcrServiceProvider);
    final engine = _ref.read(ocrConsensusEngineProvider);
    final useCase = _ref.read(activeUseCaseProvider);

    Size? imageSize;
    String? primaryImagePath;

    for (var i = 0; i < settings.liveSessionCount; i++) {
      final path = await captureFrame();
      if (path == null) {
        continue;
      }

      primaryImagePath = path;
      imageSize = await readImageSize(path);
      final blocks = await ocr.recognizeFile(
        path,
        inputScale: settings.ocrInputScale,
      );
      final sessionDetections = engine.mapBlocksToSession(blocks);
      sessions.add(sessionDetections);
      frames.add(
        LiveSessionFrame(
          frameIndex: i,
          imagePath: path,
          sessionDetections: sessionDetections,
        ),
      );

      if (i < settings.liveSessionCount - 1) {
        await Future<void>.delayed(
          Duration(milliseconds: settings.liveSessionIntervalMs),
        );
      }
    }

    if (sessions.isEmpty || imageSize == null || primaryImagePath == null) {
      return LiveOcrRunResult(
        detections: const [],
        imageSize: Size.zero,
        frames: const [],
        primaryImagePath: '',
      );
    }

    final detections = engine.buildConsensus(
      sessions: sessions,
      useCase: useCase,
      imageSize: imageSize,
      settings: settings,
    );

    final result = LiveOcrRunResult(
      detections: detections,
      imageSize: imageSize,
      frames: frames,
      primaryImagePath: primaryImagePath,
    );

    await _maybeSaveHistory(
      mode: CaptureModeKind.live,
      sourceImagePath: primaryImagePath,
      imageWidth: imageSize.width,
      imageHeight: imageSize.height,
      detections: detections,
      liveResult: result,
    );

    return result;
  }

  Future<LiveOcrRunResult?> runLiveTrackingFrame({
    required Future<String?> Function() captureFrame,
    required Future<Size> Function(String path) readImageSize,
  }) async {
    final settings = _ref.read(appSettingsProvider);
    final ocr = _ref.read(mlKitOcrServiceProvider);
    final engine = _ref.read(ocrConsensusEngineProvider);
    final useCase = _ref.read(activeUseCaseProvider);

    final path = await captureFrame();
    if (path == null) {
      return null;
    }

    final imageSize = await readImageSize(path);
    final blocks = await ocr.recognizeFile(
      path,
      inputScale: settings.ocrInputScale,
    );
    final sessionDetections = engine.mapBlocksToSession(blocks);
    final detections = engine.buildConsensus(
      sessions: [sessionDetections],
      useCase: useCase,
      imageSize: imageSize,
      settings: settings,
    );

    return LiveOcrRunResult(
      detections: detections,
      imageSize: imageSize,
      frames: const [],
      primaryImagePath: path,
    );
  }

  Future<void> processFile({
    required String path,
    required Size imageSize,
    required CaptureModeKind mode,
  }) async {
    _ref.read(ocrProcessingProvider.notifier).state = true;
    _ref.read(ocrErrorProvider.notifier).state = null;

    try {
      final results = await runOnFile(
        path: path,
        imageSize: imageSize,
        mode: mode,
      );
      _ref.read(detectionResultsProvider.notifier).state = results;
    } catch (error) {
      _ref.read(ocrErrorProvider.notifier).state = error.toString();
      _ref.read(detectionResultsProvider.notifier).state = const [];
    } finally {
      _ref.read(ocrProcessingProvider.notifier).state = false;
    }
  }

  Future<void> _maybeSaveHistory({
    required CaptureModeKind mode,
    required String sourceImagePath,
    required double imageWidth,
    required double imageHeight,
    required List<DetectedNumber> detections,
    LiveOcrRunResult? liveResult,
  }) async {
    final useCase = _ref.read(activeUseCaseProvider);
    await _ref.read(historyRepositoryProvider).saveCapture(
          mode: mode,
          sourceImagePath: sourceImagePath,
          imageWidth: imageWidth,
          imageHeight: imageHeight,
          useCaseId: useCase.id,
          useCaseName: useCase.displayName,
          detections: detections,
          liveResult: liveResult,
        );
    _ref.read(historyRefreshProvider.notifier).state++;
  }
}

final ocrSessionRunnerProvider = Provider<OcrSessionRunner>((ref) {
  return OcrSessionRunner(ref);
});

Future<Size> imageSizeFromFile(String path) async {
  final codec = await instantiateImageCodec(await File(path).readAsBytes());
  final frame = await codec.getNextFrame();
  final image = frame.image;
  final size = Size(image.width.toDouble(), image.height.toDouble());
  image.dispose();
  return size;
}
