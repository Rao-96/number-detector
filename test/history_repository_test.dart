import 'package:flutter_test/flutter_test.dart';
import 'package:number_detectors/domain/models/app_settings.dart';

void main() {
  test('history settings defaults', () {
    const settings = AppSettings();
    expect(settings.autoSaveCaptures, isTrue);
    expect(settings.maxHistoryItems, 100);
  });
}
