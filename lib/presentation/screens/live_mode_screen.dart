import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/core/camera/preview_coordinate_mapper.dart';
import 'package:number_detectors/core/utils/clipboard_util.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';
import 'package:number_detectors/presentation/providers/ocr_session_runner.dart';
import 'package:number_detectors/presentation/providers/settings_providers.dart';
import 'package:number_detectors/presentation/screens/app_shell.dart';
import 'package:number_detectors/presentation/widgets/detection_overlay.dart';
import 'package:number_detectors/presentation/widgets/primary_action_button.dart';

class LiveModeScreen extends ConsumerStatefulWidget {
  const LiveModeScreen({super.key});

  @override
  ConsumerState<LiveModeScreen> createState() => _LiveModeScreenState();
}

class _LiveModeScreenState extends ConsumerState<LiveModeScreen> {
  bool _initializing = true;
  String? _initError;
  Size? _overlayImageSize;
  Timer? _trackingTimer;
  bool _trackingInProgress = false;
  bool _trackingActive = false;

  @override
  void initState() {
    super.initState();
    _setupCamera();
  }

  @override
  void dispose() {
    _stopTracking();
    super.dispose();
  }

  Future<void> _setupCamera() async {
    setState(() {
      _initializing = true;
      _initError = null;
    });

    try {
      final settings = ref.read(appSettingsProvider);
      final cameraService = ref.read(cameraServiceProvider);
      await cameraService.initialize(resolution: settings.cameraResolution);
      if (mounted) {
        setState(() => _initializing = false);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _initError = error.toString();
          _initializing = false;
        });
      }
    }
  }

  void _startTracking() {
    _stopTracking();
    final settings = ref.read(appSettingsProvider);
    _trackingActive = true;
    _trackingTimer = Timer.periodic(
      Duration(milliseconds: settings.liveSessionIntervalMs),
      (_) => unawaited(_runTrackingFrame()),
    );
  }

  void _stopTracking() {
    _trackingTimer?.cancel();
    _trackingTimer = null;
    _trackingActive = false;
    _trackingInProgress = false;
  }

  Future<void> _runTrackingFrame() async {
    if (!_trackingActive || _trackingInProgress) {
      return;
    }

    final cameraService = ref.read(cameraServiceProvider);
    final controller = cameraService.controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    _trackingInProgress = true;
    try {
      final result = await ref.read(ocrSessionRunnerProvider).runLiveTrackingFrame(
            captureFrame: () async {
              final file = await controller.takePicture();
              return file.path;
            },
            readImageSize: imageSizeFromFile,
          );

      if (!mounted || !_trackingActive || result == null) {
        return;
      }

      setState(() => _overlayImageSize = result.imageSize);
      ref.read(detectionResultsProvider.notifier).state = result.detections;
    } catch (_) {
      // Keep last known overlay during transient tracking failures.
    } finally {
      _trackingInProgress = false;
    }
  }

  Future<void> _runLiveOcr() async {
    final cameraService = ref.read(cameraServiceProvider);
    final runner = ref.read(ocrSessionRunnerProvider);
    final controller = cameraService.controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    HapticFeedback.mediumImpact();
    _stopTracking();
    ref.read(detectionResultsProvider.notifier).state = const [];
    ref.read(ocrProcessingProvider.notifier).state = true;
    ref.read(ocrErrorProvider.notifier).state = null;

    try {
      final result = await runner.runLiveSessions(
        captureFrame: () async {
          final file = await controller.takePicture();
          return file.path;
        },
        readImageSize: imageSizeFromFile,
      );
      setState(() => _overlayImageSize = result.imageSize);
      ref.read(detectionResultsProvider.notifier).state = result.detections;

      if (result.detections.isNotEmpty) {
        _startTracking();
      }
    } catch (error) {
      ref.read(ocrErrorProvider.notifier).state = error.toString();
    } finally {
      ref.read(ocrProcessingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(cameraSettingsRevisionProvider, (previous, next) {
      if (previous != next) {
        _stopTracking();
        _setupCamera();
      }
    });

    final processing = ref.watch(ocrProcessingProvider);
    final error = ref.watch(ocrErrorProvider);
    final detections = ref.watch(detectionResultsProvider);
    final controller = ref.watch(cameraServiceProvider).controller;

    if (_initializing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_initError != null) {
      return Center(child: Text(_initError!));
    }

    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: Text('Camera unavailable.'));
    }

    return Column(
      children: [
        buildProcessingBanner(processing, error),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final mapper = _overlayImageSize == null
                      ? null
                      : PreviewCoordinateMapper(
                          imageSize: _overlayImageSize!,
                          cameraValue: controller.value,
                        );

                  return Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      CameraPreview(controller),
                      if (_overlayImageSize != null && detections.isNotEmpty)
                        DetectionOverlay(
                          imageSize: _overlayImageSize!,
                          detections: detections,
                          coordinateMapper: mapper,
                          onTapDetection: (detection) =>
                              openDetailScreen(context, detection),
                          onCopyDetection: (detection) =>
                              ClipboardUtil.copy(detection.processedValue),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: PrimaryActionButton(
            label: 'Capture',
            icon: Icons.document_scanner_outlined,
            loading: processing,
            onPressed: _runLiveOcr,
          ),
        ),
      ],
    );
  }
}
