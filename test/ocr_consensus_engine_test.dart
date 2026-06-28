import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/domain/ocr/number_parser.dart';
import 'package:number_detectors/domain/ocr/ocr_consensus_engine.dart';
import 'package:number_detectors/domain/usecases/single_folded_digit_use_case.dart';

void main() {
  final parser = NumberParser(const AppSettings());
  final engine = OcrConsensusEngine(parser);
  final useCase = SingleFoldedDigitUseCase();
  const settings = AppSettings();

  test('picks majority normalized value in a cluster', () {
    final box = const Rect.fromLTWH(10, 10, 100, 40);
    final sessions = [
      [
        SessionDetection(
          rawText: '123',
          boundingBox: box,
          normalizedKey: '123',
        ),
      ],
      [
        SessionDetection(
          rawText: '123',
          boundingBox: box,
          normalizedKey: '123',
        ),
      ],
      [
        SessionDetection(
          rawText: '12B',
          boundingBox: box,
          normalizedKey: '12',
        ),
      ],
      [
        SessionDetection(
          rawText: '123',
          boundingBox: box,
          normalizedKey: '123',
        ),
      ],
    ];

    final results = engine.buildConsensus(
      sessions: sessions,
      useCase: useCase,
      imageSize: const Size(1000, 1000),
      settings: settings,
    );

    expect(results, hasLength(1));
    expect(results.first.rawText, '123');
    expect(results.first.processedValue, '6');
    expect(results.first.confidence, 0.75);
  });
}
