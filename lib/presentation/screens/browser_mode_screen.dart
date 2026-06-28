import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/core/utils/clipboard_util.dart';
import 'package:number_detectors/domain/models/capture_history_record.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';
import 'package:number_detectors/presentation/providers/ocr_session_runner.dart';
import 'package:number_detectors/presentation/screens/app_shell.dart';
import 'package:number_detectors/presentation/widgets/detection_overlay.dart';
import 'package:number_detectors/presentation/widgets/empty_state.dart';
import 'package:number_detectors/presentation/widgets/primary_action_button.dart';

class BrowserModeScreen extends ConsumerStatefulWidget {
  const BrowserModeScreen({super.key});

  @override
  ConsumerState<BrowserModeScreen> createState() => _BrowserModeScreenState();
}

class _BrowserModeScreenState extends ConsumerState<BrowserModeScreen> {
  File? _selectedImage;
  Size? _imageSize;

  Future<void> _browseImage() async {
    final file = await ref.read(imagePickerServiceProvider).pickImage();
    if (file == null) {
      return;
    }

    final size = await imageSizeFromFile(file.path);
    setState(() {
      _selectedImage = file;
      _imageSize = size;
    });
    ref.read(detectionResultsProvider.notifier).state = const [];
    ref.read(ocrErrorProvider.notifier).state = null;
  }

  Future<void> _detectNumbers() async {
    final image = _selectedImage;
    final size = _imageSize;
    if (image == null || size == null) {
      return;
    }

    await ref.read(ocrSessionRunnerProvider).processFile(
          path: image.path,
          imageSize: size,
          mode: CaptureModeKind.browser,
        );
  }

  @override
  Widget build(BuildContext context) {
    final processing = ref.watch(ocrProcessingProvider);
    final error = ref.watch(ocrErrorProvider);
    final detections = ref.watch(detectionResultsProvider);

    return Column(
      children: [
        buildProcessingBanner(processing, error),
        Expanded(
          child: _selectedImage == null
              ? EmptyState(
                  icon: Icons.photo_library_outlined,
                  title: 'Browse an image',
                  message: 'Pick a photo from your gallery to detect numbers.',
                  actionLabel: 'Browse',
                  onAction: _browseImage,
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(_selectedImage!, fit: BoxFit.contain),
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
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: processing ? null : _browseImage,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Browse'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryActionButton(
                  label: 'Detect',
                  icon: Icons.document_scanner_outlined,
                  loading: processing,
                  onPressed:
                      processing || _selectedImage == null ? null : _detectNumbers,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
