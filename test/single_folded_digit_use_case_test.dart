import 'package:flutter_test/flutter_test.dart';
import 'package:number_detectors/domain/usecases/single_folded_digit_use_case.dart';

void main() {
  final useCase = SingleFoldedDigitUseCase();

  test('folds 123 to 6', () {
    expect(useCase.process('123').value, '6');
  });

  test('folds date 1996.11.18 to 9', () {
    expect(useCase.process('1996.11.18').value, '9');
  });

  test('folds currency value', () {
    expect(useCase.process(r'$123').value, '6');
  });

  test('buildSteps shows intermediate folds', () {
    final steps = useCase.buildSteps('1996.11.18');
    expect(steps.length, 2);
    expect(steps.first.expression, '1+9+9+6+1+1+1+8=36');
    expect(steps.last.result, '9');
  });
}
