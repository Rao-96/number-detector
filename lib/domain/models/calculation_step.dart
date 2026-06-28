class CalculationStep {
  const CalculationStep({
    required this.label,
    required this.expression,
    required this.result,
  });

  final String label;
  final String expression;
  final String result;
}
