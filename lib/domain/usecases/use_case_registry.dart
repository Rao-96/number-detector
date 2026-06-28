import 'package:number_detectors/domain/usecases/number_use_case.dart';
import 'package:number_detectors/domain/usecases/single_folded_digit_use_case.dart';

/// Static registry metadata for UI labels. Runtime instances come from [useCaseRegistryProvider].
class UseCaseRegistry {
  UseCaseRegistry._();

  static const List<String> allIds = [
    'single_folded_digit',
    'extract_numbers',
  ];

  static const Map<String, String> displayNames = {
    'single_folded_digit': 'Single Folded Digit',
    'extract_numbers': 'Extract Numbers',
  };

  static NumberUseCase fallback() => SingleFoldedDigitUseCase();
}
