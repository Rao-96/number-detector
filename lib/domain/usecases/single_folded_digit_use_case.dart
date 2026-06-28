import 'package:number_detectors/domain/models/calculation_step.dart';
import 'package:number_detectors/domain/usecases/number_use_case.dart';

class SingleFoldedDigitUseCase implements NumberUseCase {
  @override
  String get id => 'single_folded_digit';

  @override
  String get displayName => 'Single Folded Digit';

  @override
  ProcessedResult process(String rawNumber) {
    final steps = buildSteps(rawNumber);
    final value = steps.isEmpty ? '' : steps.last.result;
    return ProcessedResult(value: value, steps: steps);
  }

  @override
  List<CalculationStep> buildSteps(String rawNumber) {
    final digits = RegExp(r'\d')
        .allMatches(rawNumber)
        .map((match) => match.group(0)!)
        .toList();
    if (digits.isEmpty) {
      return const [];
    }

    final steps = <CalculationStep>[];
    var current = digits;

    while (current.length > 1) {
      final sum = current
          .map((digit) => int.parse(digit))
          .fold<int>(0, (total, value) => total + value);
      final expression = '${current.join('+')}=$sum';
      steps.add(
        CalculationStep(
          label: 'Fold digits',
          expression: expression,
          result: sum.toString(),
        ),
      );
      current = sum.toString().split('');
    }

    if (steps.isEmpty) {
      steps.add(
        CalculationStep(
          label: 'Already a single digit',
          expression: current.join(),
          result: current.join(),
        ),
      );
    }

    return steps;
  }
}
