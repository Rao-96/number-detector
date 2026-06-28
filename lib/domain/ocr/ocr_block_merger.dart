import 'dart:math';
import 'dart:ui';

import 'package:number_detectors/domain/models/detected_number.dart';

class OcrBlockMerger {
  OcrBlockMerger._();

  static final _digitsOnly = RegExp(r'^\d+$');
  static final _spacedDigits = RegExp(r'^\d+(?:\s+\d+)+$');

  static bool _isMergeableLeft(String text) {
    final trimmed = text.trim();
    return _digitsOnly.hasMatch(trimmed) || _spacedDigits.hasMatch(trimmed);
  }

  static List<OcrTextBlock> merge(List<OcrTextBlock> blocks) {
    if (blocks.length < 2) {
      return blocks;
    }

    var current = List<OcrTextBlock>.from(blocks);
    var mergedAny = true;

    while (mergedAny) {
      mergedAny = false;
      final lines = _groupIntoLines(current);
      final next = <OcrTextBlock>[];

      for (final line in lines) {
        final lineBlocks = List<OcrTextBlock>.from(line)
          ..sort(
            (left, right) =>
                left.boundingBox.left.compareTo(right.boundingBox.left),
          );

        var index = 0;
        while (index < lineBlocks.length) {
          var candidate = lineBlocks[index];
          var nextIndex = index + 1;

          while (nextIndex < lineBlocks.length &&
              _shouldMerge(candidate, lineBlocks[nextIndex])) {
            candidate = _mergeBlocks(candidate, lineBlocks[nextIndex]);
            mergedAny = true;
            nextIndex++;
          }

          next.add(candidate);
          index = nextIndex;
        }
      }

      current = next;
    }

    return current;
  }

  static List<List<OcrTextBlock>> _groupIntoLines(List<OcrTextBlock> blocks) {
    final sorted = List<OcrTextBlock>.from(blocks)
      ..sort(
        (left, right) =>
            left.boundingBox.center.dy.compareTo(right.boundingBox.center.dy),
      );

    final lines = <List<OcrTextBlock>>[];
    for (final block in sorted) {
      final blockCenterY = block.boundingBox.center.dy;
      final blockHeight = block.boundingBox.height;

      List<OcrTextBlock>? targetLine;
      for (final line in lines) {
        final anchor = line.first;
        final anchorHeight = anchor.boundingBox.height;
        final averageHeight = (blockHeight + anchorHeight) / 2;
        if ((blockCenterY - anchor.boundingBox.center.dy).abs() <=
            averageHeight * 0.5) {
          targetLine = line;
          break;
        }
      }

      if (targetLine == null) {
        lines.add([block]);
      } else {
        targetLine.add(block);
      }
    }

    return lines;
  }

  static bool _shouldMerge(OcrTextBlock left, OcrTextBlock right) {
    if (!_isMergeableLeft(left.text) ||
        !_digitsOnly.hasMatch(right.text.trim())) {
      return false;
    }

    final leftBox = left.boundingBox;
    final rightBox = right.boundingBox;
    final averageHeight = (leftBox.height + rightBox.height) / 2;
    if ((leftBox.center.dy - rightBox.center.dy).abs() > averageHeight * 0.5) {
      return false;
    }

    final gap = rightBox.left - leftBox.right;
    if (gap < 0) {
      return false;
    }

    final averageCharWidth = max(
      leftBox.width / max(left.text.length, 1),
      rightBox.width / max(right.text.length, 1),
    );

    return gap <= averageCharWidth * 1.5;
  }

  static OcrTextBlock _mergeBlocks(OcrTextBlock left, OcrTextBlock right) {
    return OcrTextBlock(
      text: '${left.text.trim()} ${right.text.trim()}',
      boundingBox: left.boundingBox.expandToInclude(right.boundingBox),
    );
  }
}
