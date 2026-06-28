import 'package:number_detectors/domain/models/calculation_step.dart';

class ProcessedResult {
  const ProcessedResult({
    required this.value,
    required this.steps,
  });

  final String value;
  final List<CalculationStep> steps;
}

abstract class NumberUseCase {
  String get id;
  String get displayName;

  ProcessedResult process(String rawNumber);
  List<CalculationStep> buildSteps(String rawNumber);
}
