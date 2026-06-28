import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/domain/ocr/number_parser.dart';
import 'package:number_detectors/domain/usecases/extract_numbers_use_case.dart';
import 'package:number_detectors/domain/usecases/number_use_case.dart';
import 'package:number_detectors/domain/usecases/single_folded_digit_use_case.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';
import 'package:number_detectors/presentation/providers/settings_providers.dart';

final numberParserProvider = Provider<NumberParser>((ref) {
  return NumberParser(ref.watch(appSettingsProvider));
});

final useCaseRegistryProvider = Provider<List<NumberUseCase>>((ref) {
  final parser = ref.watch(numberParserProvider);
  return [
    SingleFoldedDigitUseCase(),
    ExtractNumbersUseCase(parser),
  ];
});

final activeUseCaseProvider = Provider<NumberUseCase>((ref) {
  final id = ref.watch(activeUseCaseIdProvider);
  final registry = ref.watch(useCaseRegistryProvider);
  return registry.firstWhere(
    (useCase) => useCase.id == id,
    orElse: () => registry.first,
  );
});
