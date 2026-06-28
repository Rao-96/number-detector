import 'dart:io';

import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class MlKitOcrService {
  MlKitOcrService() : _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  final TextRecognizer _recognizer;

  Future<List<OcrTextBlock>> recognizeFile(
    String path, {
    double inputScale = 1.0,
  }) async {
    if (inputScale >= 0.99) {
      final inputImage = InputImage.fromFilePath(path);
      return _recognize(inputImage);
    }

    final scaledPath = await _scaleImage(path, inputScale);
    final inputImage = InputImage.fromFilePath(scaledPath);
    final blocks = await _recognize(inputImage);
    return _scaleBlocksToFullSize(blocks, 1 / inputScale);
  }

  Future<String> _scaleImage(String path, double scale) async {
    final bytes = await File(path).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return path;
    }

    final resized = img.copyResize(
      decoded,
      width: (decoded.width * scale).round(),
      height: (decoded.height * scale).round(),
    );

    final tempDir = await getTemporaryDirectory();
    final out = p.join(
      tempDir.path,
      'ocr_scaled_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await File(out).writeAsBytes(img.encodeJpg(resized));
    return out;
  }

  List<OcrTextBlock> _scaleBlocksToFullSize(
    List<OcrTextBlock> blocks,
    double scaleFactor,
  ) {
    if (scaleFactor == 1.0) {
      return blocks;
    }

    return blocks
        .map(
          (block) => OcrTextBlock(
            text: block.text,
            boundingBox: Rect.fromLTWH(
              block.boundingBox.left * scaleFactor,
              block.boundingBox.top * scaleFactor,
              block.boundingBox.width * scaleFactor,
              block.boundingBox.height * scaleFactor,
            ),
          ),
        )
        .toList();
  }

  Future<List<OcrTextBlock>> _recognize(InputImage inputImage) async {
    final recognized = await _recognizer.processImage(inputImage);
    final blocks = <OcrTextBlock>[];

    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        for (final element in line.elements) {
          final text = element.text.trim();
          if (text.isEmpty) {
            continue;
          }

          blocks.add(
            OcrTextBlock(
              text: text,
              boundingBox: element.boundingBox,
            ),
          );
        }
      }
    }

    return blocks;
  }

  Future<void> dispose() async {
    await _recognizer.close();
  }
}
