class FormatInferenceResult {
  const FormatInferenceResult.success(this.pattern)
      : errorMessage = null;

  const FormatInferenceResult.failure(this.errorMessage) : pattern = null;

  final String? pattern;
  final String? errorMessage;

  bool get isSuccess => pattern != null;
}

class FormatPatternInferrer {
  FormatPatternInferrer._();

  static FormatInferenceResult infer(String example) {
    final trimmed = example.trim();
    if (trimmed.isEmpty) {
      return const FormatInferenceResult.failure('Example cannot be empty.');
    }

    if (!RegExp(r'\d').hasMatch(trimmed)) {
      return const FormatInferenceResult.failure(
        'Example must contain at least one digit.',
      );
    }

    final buffer = StringBuffer();
    var digitRun = 0;

    void flushDigits() {
      if (digitRun == 0) {
        return;
      }
      buffer.write('\\d{$digitRun}');
      digitRun = 0;
    }

    for (final codeUnit in trimmed.codeUnits) {
      final char = String.fromCharCode(codeUnit);
      if (RegExp(r'\d').hasMatch(char)) {
        digitRun++;
        continue;
      }

      flushDigits();
      if (RegExp(r'\s').hasMatch(char)) {
        buffer.write(r'\s+');
      } else {
        buffer.write(_escapeLiteral(char));
      }
    }

    flushDigits();
    final pattern = buffer.toString();
    if (pattern.isEmpty) {
      return const FormatInferenceResult.failure(
        'Could not infer a pattern from the example.',
      );
    }

    try {
      final regex = RegExp(pattern);
      final hasMatch = regex.allMatches(trimmed).any(
            (match) => (match.group(0) ?? '').trim().isNotEmpty,
          );
      if (!hasMatch) {
        return const FormatInferenceResult.failure(
          'Inferred pattern does not match the example.',
        );
      }
    } catch (error) {
      return FormatInferenceResult.failure('Invalid inferred pattern: $error');
    }

    return FormatInferenceResult.success(pattern);
  }

  static String _escapeLiteral(String char) {
    return switch (char) {
      r'\' => r'\\',
      '.' => r'\.',
      '+' => r'\+',
      '*' => r'\*',
      '?' => r'\?',
      '^' => r'\^',
      r'$' => r'\$',
      '{' => r'\{',
      '}' => r'\}',
      '(' => r'\(',
      ')' => r'\)',
      '|' => r'\|',
      '[' => r'\[',
      ']' => r'\]',
      _ => char,
    };
  }
}
