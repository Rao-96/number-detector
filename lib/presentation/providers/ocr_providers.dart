import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/data/camera/camera_service.dart';
import 'package:number_detectors/data/gallery/image_picker_service.dart';
import 'package:number_detectors/data/mlkit/mlkit_ocr_service.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/domain/ocr/ocr_consensus_engine.dart';
import 'package:number_detectors/presentation/providers/use_case_providers.dart';

final mlKitOcrServiceProvider = Provider<MlKitOcrService>((ref) {
  final service = MlKitOcrService();
  ref.onDispose(service.dispose);
  return service;
});

final cameraServiceProvider = Provider<CameraService>((ref) {
  final service = CameraService();
  ref.onDispose(service.dispose);
  return service;
});

final imagePickerServiceProvider = Provider<ImagePickerService>((ref) {
  return ImagePickerService();
});

final ocrConsensusEngineProvider = Provider<OcrConsensusEngine>((ref) {
  return OcrConsensusEngine(ref.watch(numberParserProvider));
});

final activeUseCaseIdProvider = StateProvider<String>((ref) {
  return 'single_folded_digit';
});

final detectionResultsProvider = StateProvider<List<DetectedNumber>>((ref) {
  return const [];
});

final ocrProcessingProvider = StateProvider<bool>((ref) => false);

final ocrErrorProvider = StateProvider<String?>((ref) => null);

final historyRefreshProvider = StateProvider<int>((ref) => 0);
