import 'package:flutter_test/flutter_test.dart';
import 'package:number_detectors/domain/ocr/format_pattern_inferrer.dart';

void main() {
  test('infers time pattern from 12:23', () {
    final result = FormatPatternInferrer.infer('12:23');
    expect(result.isSuccess, isTrue);
    expect(result.pattern, r'\d{2}:\d{2}');
  });

  test('infers time pattern from 18:23:05', () {
    final result = FormatPatternInferrer.infer('18:23:05');
    expect(result.isSuccess, isTrue);
    expect(result.pattern, r'\d{2}:\d{2}:\d{2}');
  });

  test('infers currency pattern from dollar amount', () {
    final result = FormatPatternInferrer.infer(r'$99.00');
    expect(result.isSuccess, isTrue);
    expect(result.pattern, r'\$\d{2}\.\d{2}');
  });

  test('infers spaced mobile number pattern', () {
    final result = FormatPatternInferrer.infer('070 261 3842');
    expect(result.isSuccess, isTrue);
    expect(result.pattern, r'\d{3}\s+\d{3}\s+\d{4}');
  });

  test('rejects example without digits', () {
    final result = FormatPatternInferrer.infer('abc');
    expect(result.isSuccess, isFalse);
  });

  test('rejects empty example', () {
    final result = FormatPatternInferrer.infer('   ');
    expect(result.isSuccess, isFalse);
  });
}
