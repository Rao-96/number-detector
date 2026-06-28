import 'package:number_detectors/domain/models/calculation_step.dart';
import 'package:number_detectors/domain/ocr/number_parser.dart';
import 'package:number_detectors/domain/usecases/number_use_case.dart';

class ExtractNumbersUseCase implements NumberUseCase {
  ExtractNumbersUseCase(this._parser);

  final NumberParser _parser;

  @override
  String get id => 'extract_numbers';

  @override
  String get displayName => 'Extract Numbers';

  @override
  ProcessedResult process(String rawNumber) {
    final steps = buildSteps(rawNumber);
    final value = steps.isEmpty ? '' : steps.last.result;
    return ProcessedResult(value: value, steps: steps);
  }

  @override
  List<CalculationStep> buildSteps(String rawNumber) {
    final normalized = _parser.normalizeNumber(rawNumber);
    if (normalized.isEmpty) {
      return const [];
    }

    return [
      CalculationStep(
        label: 'Extracted number',
        expression: rawNumber,
        result: normalized,
      ),
    ];
  }
}
