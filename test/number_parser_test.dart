import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:number_detectors/domain/models/custom_number_format.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/domain/ocr/number_parser.dart';

void main() {
  test('normalizeKey strips non-digits', () {
    final parser = NumberParser(const AppSettings());
    expect(parser.normalizeKey('1996.11.18'), '19961118');
    expect(parser.normalizeKey(r'$1,234'), '1234');
  });

  test('normalizeNumber keeps decimal when enabled', () {
    final parser = NumberParser(const AppSettings());
    expect(parser.normalizeNumber('12.34'), '12.34');
    expect(parser.normalizeNumber('1,234'), '1234');
  });

  test('display grouping adds commas', () {
    final parser = NumberParser(const AppSettings(displayGrouping: true));
    expect(parser.normalizeNumber('1234567'), '1,234,567');
  });

  test('extractDigits returns all digits in order', () {
    final parser = NumberParser(const AppSettings());
    expect(parser.extractDigits('a1b2c3'), ['1', '2', '3']);
  });

  test('extractFromBlocks matches numbers from OCR text', () {
    final parser = NumberParser(const AppSettings());
    final blocks = [
      OcrTextBlock(text: '27', boundingBox: Rect.fromLTWH(0, 0, 10, 10)),
      OcrTextBlock(text: '18:23', boundingBox: Rect.fromLTWH(0, 0, 10, 10)),
      OcrTextBlock(text: r'$123', boundingBox: Rect.fromLTWH(0, 0, 10, 10)),
    ];
    final matches = parser.extractFromBlocks(blocks);
    expect(matches.any((m) => m.rawText == '27'), isTrue);
    expect(matches.any((m) => m.rawText == '18:23'), isTrue);
    expect(matches.any((m) => m.rawText == r'$123'), isTrue);
  });

  test('extractFromBlocks matches time format 12:23', () {
    final parser = NumberParser(const AppSettings(recognizeTime: true));
    final blocks = [
      OcrTextBlock(text: '12:23', boundingBox: Rect.fromLTWH(0, 0, 10, 10)),
    ];
    final matches = parser.extractFromBlocks(blocks);
    expect(matches.length, 1);
    expect(matches.first.rawText, '12:23');
    expect(matches.first.normalizedKey, '1223');
  });

  test('enabled custom format matches example pattern', () {
    final parser = NumberParser(
      AppSettings(
        recognizeTime: false,
        recognizeDates: false,
        recognizeDecimals: false,
        recognizeCurrency: false,
        customFormats: const [
          CustomNumberFormat(
            id: 'fmt1',
            example: '12:23',
            pattern: r'\d{2}:\d{2}',
            enabled: true,
          ),
        ],
      ),
    );
    final blocks = [
      OcrTextBlock(text: '12:23', boundingBox: Rect.fromLTWH(0, 0, 10, 10)),
    ];
    final matches = parser.extractFromBlocks(blocks);
    expect(matches.single.rawText, '12:23');
  });

  test('disabled custom format is ignored', () {
    final parser = NumberParser(
      AppSettings(
        recognizeTime: false,
        recognizeDates: false,
        recognizeDecimals: false,
        recognizeCurrency: false,
        customFormats: const [
          CustomNumberFormat(
            id: 'fmt1',
            example: '12:23',
            pattern: r'\d{2}:\d{2}',
            enabled: false,
          ),
        ],
      ),
    );
    final blocks = [
      OcrTextBlock(text: '12:23', boundingBox: Rect.fromLTWH(0, 0, 10, 10)),
    ];
    final matches = parser.extractFromBlocks(blocks);
    expect(matches.any((m) => m.rawText == '12:23'), isFalse);
  });

  test('extractFromBlocks matches spaced mobile number', () {
    final parser = NumberParser(
      const AppSettings(
        recognizeTime: false,
        recognizeDates: false,
        recognizeDecimals: false,
        recognizeCurrency: false,
        recognizeSpacedNumbers: true,
      ),
    );
    final blocks = [
      OcrTextBlock(
        text: '070 261 3842',
        boundingBox: Rect.fromLTWH(0, 0, 120, 20),
      ),
    ];
    final matches = parser.extractFromBlocks(blocks);
    expect(matches.single.rawText, '070 261 3842');
    expect(matches.single.normalizedKey, '0702613842');
  });

  test('spaced numbers disabled skips full spaced match', () {
    final parser = NumberParser(
      const AppSettings(
        recognizeTime: false,
        recognizeDates: false,
        recognizeDecimals: false,
        recognizeCurrency: false,
        recognizeSpacedNumbers: false,
      ),
    );
    final blocks = [
      OcrTextBlock(
        text: '070 261 3842',
        boundingBox: Rect.fromLTWH(0, 0, 120, 20),
      ),
    ];
    final matches = parser.extractFromBlocks(blocks);
    expect(matches.any((m) => m.rawText == '070 261 3842'), isFalse);
  });

  test('extractFromBlocks merges split digit blocks on one line', () {
    final parser = NumberParser(
      const AppSettings(
        recognizeTime: false,
        recognizeDates: false,
        recognizeDecimals: false,
        recognizeCurrency: false,
        recognizeSpacedNumbers: true,
      ),
    );
    final blocks = [
      OcrTextBlock(text: '070', boundingBox: Rect.fromLTWH(0, 0, 30, 20)),
      OcrTextBlock(text: '261', boundingBox: Rect.fromLTWH(35, 0, 30, 20)),
      OcrTextBlock(text: '3842', boundingBox: Rect.fromLTWH(70, 0, 40, 20)),
    ];
    final matches = parser.extractFromBlocks(blocks);
    expect(matches.any((m) => m.rawText == '070 261 3842'), isTrue);
  });
}
