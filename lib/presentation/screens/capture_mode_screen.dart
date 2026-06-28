import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/core/utils/clipboard_util.dart';
import 'package:number_detectors/domain/models/capture_history_record.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';
import 'package:number_detectors/presentation/providers/ocr_session_runner.dart';
import 'package:number_detectors/presentation/providers/settings_providers.dart';
import 'package:number_detectors/presentation/screens/app_shell.dart';
import 'package:number_detectors/presentation/widgets/detection_overlay.dart';
import 'package:number_detectors/presentation/widgets/primary_action_button.dart';

class CaptureModeScreen extends ConsumerStatefulWidget {
  const CaptureModeScreen({super.key});

  @override
  ConsumerState<CaptureModeScreen> createState() => _CaptureModeScreenState();
}

class _CaptureModeScreenState extends ConsumerState<CaptureModeScreen> {
  bool _initializing = true;
  String? _initError;
  File? _capturedImage;
  Size? _imageSize;

  @override
  void initState() {
    super.initState();
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    setState(() {
      _initializing = true;
      _initError = null;
    });

    try {
      final settings = ref.read(appSettingsProvider);
      await ref
          .read(cameraServiceProvider)
          .initialize(resolution: settings.cameraResolution);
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

  Future<void> _capturePhoto() async {
    HapticFeedback.mediumImpact();
    final cameraService = ref.read(cameraServiceProvider);
    final file = await cameraService.takePicture();
    final size = await imageSizeFromFile(file.path);

    setState(() {
      _capturedImage = File(file.path);
      _imageSize = size;
    });

    ref.read(detectionResultsProvider.notifier).state = const [];
    await ref.read(ocrSessionRunnerProvider).processFile(
          path: file.path,
          imageSize: size,
          mode: CaptureModeKind.capture,
        );
  }

  void _retake() {
    setState(() {
      _capturedImage = null;
      _imageSize = null;
    });
    ref.read(detectionResultsProvider.notifier).state = const [];
    ref.read(ocrErrorProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(cameraSettingsRevisionProvider, (previous, next) {
      if (previous != next) {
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

    return Column(
      children: [
        buildProcessingBanner(processing, error),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: _capturedImage == null
                  ? (controller != null && controller.value.isInitialized
                      ? CameraPreview(controller)
                      : const Center(child: Text('Camera unavailable.')))
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(_capturedImage!, fit: BoxFit.contain),
                        if (_imageSize != null)
                          DetectionOverlay(
                            imageSize: _imageSize!,
                            detections: detections,
                            onTapDetection: (detection) =>
                                openDetailScreen(context, detection),
                            onCopyDetection: (detection) =>
                                ClipboardUtil.copy(detection.processedValue),
                          ),
                      ],
                    ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              if (_capturedImage != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: processing ? null : _retake,
                    child: const Text('Re-capture'),
                  ),
                ),
              if (_capturedImage != null) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryActionButton(
                  label: _capturedImage == null ? 'Capture' : 'Capture again',
                  icon: Icons.photo_camera_outlined,
                  loading: processing,
                  onPressed: processing ? null : _capturePhoto,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
