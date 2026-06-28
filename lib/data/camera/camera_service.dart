import 'package:camera/camera.dart';

class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  ResolutionPreset _resolution = ResolutionPreset.high;

  CameraController? get controller => _controller;
  List<CameraDescription> get cameras => _cameras;
  ResolutionPreset get resolution => _resolution;

  Future<void> initialize({
    CameraLensDirection preferred = CameraLensDirection.back,
    ResolutionPreset resolution = ResolutionPreset.high,
  }) async {
    _resolution = resolution;
    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      throw StateError('No cameras available on this device.');
    }

    final camera = _cameras.firstWhere(
      (description) => description.lensDirection == preferred,
      orElse: () => _cameras.first,
    );

    await _controller?.dispose();
    _controller = CameraController(
      camera,
      resolution,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await _controller!.initialize();
  }

  Future<XFile> takePicture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw StateError('Camera is not initialized.');
    }
    return controller.takePicture();
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}
