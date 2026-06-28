import 'package:flutter_test/flutter_test.dart';
import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:number_detectors/domain/models/custom_number_format.dart';

void main() {
  test('defaults serialize and deserialize', () {
    const settings = AppSettings();
    final restored = AppSettings.fromJson(settings.toJson());

    expect(restored.recognizeDates, true);
    expect(restored.recognizeTime, true);
    expect(restored.recognizeSpacedNumbers, true);
    expect(restored.customFormats, isEmpty);
    expect(restored.liveSessionCount, 5);
    expect(restored.maxHistoryItems, 100);
  });

  test('custom formats serialize and deserialize', () {
    const settings = AppSettings(
      customFormats: [
        CustomNumberFormat(
          id: 'fmt1',
          example: '12:23',
          pattern: r'\d{2}:\d{2}',
          enabled: true,
        ),
      ],
    );
    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.customFormats.length, 1);
    expect(restored.customFormats.first.example, '12:23');
    expect(restored.customFormats.first.enabled, isTrue);
  });

  test('legacy customNumberPattern migrates to customFormats', () {
    final restored = AppSettings.fromJson({
      'useCustomNumberPattern': true,
      'customNumberPattern': r'\d{2}:\d{2}',
    });
    expect(restored.customFormats.length, 1);
    expect(restored.customFormats.first.pattern, r'\d{2}:\d{2}');
    expect(restored.customFormats.first.enabled, isTrue);
  });
}
