import 'dart:ui';

import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/domain/ocr/ocr_block_merger.dart';

class ParsedNumberMatch {
  const ParsedNumberMatch({
    required this.rawText,
    required this.normalizedKey,
    required this.boundingBox,
  });

  final String rawText;
  final String normalizedKey;
  final Rect boundingBox;
}

class NumberParser {
  NumberParser(this.settings);

  final AppSettings settings;

  List<ParsedNumberMatch> extractFromBlocks(List<OcrTextBlock> blocks) {
    final pattern = _buildPattern();
    final mergedBlocks = OcrBlockMerger.merge(blocks);
    final matches = <ParsedNumberMatch>[];

    for (final block in mergedBlocks) {
      for (final match in pattern.allMatches(block.text)) {
        final raw = match.group(0);
        if (raw == null || raw.trim().isEmpty) {
          continue;
        }

        final normalized = normalizeKey(raw);
        if (normalized.isEmpty) {
          continue;
        }

        matches.add(
          ParsedNumberMatch(
            rawText: raw.trim(),
            normalizedKey: normalized,
            boundingBox: block.boundingBox,
          ),
        );
      }
    }

    return matches;
  }

  RegExp _buildPattern() {
    final parts = <String>[];
    final currency = settings.recognizeCurrency ? r'[$€£¥₹]?\s*' : '';

    for (final format in settings.customFormats) {
      if (!format.enabled || format.pattern.trim().isEmpty) {
        continue;
      }
      parts.add('(?:${format.pattern.trim()})');
    }

    if (settings.recognizeDates) {
      parts.add(
        r'(?:\d{1,4}[./-]\d{1,2}[./-]\d{1,4})',
      );
    }

    if (settings.recognizeTime) {
      parts.add(r'(?:\d{1,2}:\d{2}(?::\d{2})?)');
    }

    if (settings.recognizeDecimals) {
      parts.add(
        '(?:$currency-?\\d{1,3}(?:[,\\s]\\d{3})*(?:[./]\\d+)+|$currency-?\\d+[./]\\d+)',
      );
    }

    if (settings.recognizeSpacedNumbers) {
      parts.add(r'(?:\d+(?:\s+\d+)+)');
    }

    parts.add('(?:$currency-?\\d{1,3}(?:[,\\s]\\d{3})*|$currency-?\\d+)');

    return RegExp(parts.join('|'));
  }

  String normalizeKey(String input) {
    return extractDigits(input).join();
  }

  String normalizeNumber(String input) {
    if (!settings.recognizeDecimals) {
      return extractDigits(input).join();
    }

    final cleaned = input.replaceAll(RegExp(r'[^\d.,/-]'), '');
    if (cleaned.isEmpty) {
      return '';
    }

    final digitsOnly = extractDigits(input);
    if (digitsOnly.isEmpty) {
      return '';
    }

    if (settings.preferDateInterpretation &&
        RegExp(r'\d{1,4}[./-]\d{1,2}[./-]\d{1,4}').hasMatch(cleaned)) {
      return digitsOnly.join();
    }

    final hasDecimal = RegExp(r'[.,]\d').hasMatch(cleaned);
    if (!hasDecimal) {
      return _maybeGrouped(digitsOnly.join());
    }

    final numeric = cleaned.replaceAll(RegExp(r'[^\d.]'), '');
    final parts = numeric.split('.');
    if (parts.length == 1) {
      return _maybeGrouped(parts.first);
    }

    return '${_maybeGrouped(parts.first)}.${parts.sublist(1).join()}';
  }

  String _maybeGrouped(String value) {
    if (!settings.displayGrouping || value.length <= 3) {
      return value;
    }
    final buffer = StringBuffer();
    for (var i = 0; i < value.length; i++) {
      if (i > 0 && (value.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(value[i]);
    }
    return buffer.toString();
  }

  List<String> extractDigits(String input) {
    return RegExp(r'\d')
        .allMatches(input)
        .map((match) => match.group(0)!)
        .toList();
  }
}
