import 'package:flutter/material.dart';
import 'package:number_detectors/core/utils/clipboard_util.dart';
import 'package:number_detectors/domain/models/detected_number.dart';

class ResultsBottomSheet extends StatelessWidget {
  const ResultsBottomSheet({
    super.key,
    required this.detections,
    required this.onCopyAll,
  });

  final List<DetectedNumber> detections;
  final VoidCallback onCopyAll;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detected values',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton.icon(
                  onPressed: detections.isEmpty ? null : onCopyAll,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (detections.isEmpty)
              const Text('No numbers detected yet.')
            else
              ...detections.map(
                (detection) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(detection.processedValue),
                  subtitle: Text(
                    '${detection.rawText} (${(detection.confidence * 100).toStringAsFixed(0)}%)',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () => ClipboardUtil.copy(detection.processedValue),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
