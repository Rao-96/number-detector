import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/domain/ocr/ocr_block_merger.dart';

void main() {
  test('merges three digit blocks on one line', () {
    final merged = OcrBlockMerger.merge([
      OcrTextBlock(text: '070', boundingBox: Rect.fromLTWH(0, 0, 30, 20)),
      OcrTextBlock(text: '261', boundingBox: Rect.fromLTWH(35, 0, 30, 20)),
      OcrTextBlock(text: '3842', boundingBox: Rect.fromLTWH(70, 0, 40, 20)),
    ]);

    expect(merged.length, 1);
    expect(merged.single.text, '070 261 3842');
    expect(merged.single.boundingBox.width, 110);
  });

  test('does not merge blocks on different lines', () {
    final merged = OcrBlockMerger.merge([
      OcrTextBlock(text: '070', boundingBox: Rect.fromLTWH(0, 0, 30, 20)),
      OcrTextBlock(text: '261', boundingBox: Rect.fromLTWH(0, 40, 30, 20)),
    ]);

    expect(merged.length, 2);
  });
}
