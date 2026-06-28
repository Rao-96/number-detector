import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/core/utils/clipboard_util.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/presentation/providers/use_case_providers.dart';

class CalculationDetailScreen extends ConsumerWidget {
  const CalculationDetailScreen({
    super.key,
    required this.detection,
  });

  final DetectedNumber detection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useCase = ref.watch(activeUseCaseProvider);
    final stepText = detection.steps
        .map((step) => '${step.label}: ${step.expression} → ${step.result}')
        .join('\n');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculation Details'),
        actions: [
          IconButton(
            tooltip: 'Copy value',
            onPressed: () => ClipboardUtil.copy(detection.processedValue),
            icon: const Icon(Icons.copy),
          ),
          IconButton(
            tooltip: 'Copy steps',
            onPressed: stepText.isEmpty
                ? null
                : () => ClipboardUtil.copy(stepText),
            icon: const Icon(Icons.content_copy),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    detection.processedValue,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(detection.confidence * 100).toStringAsFixed(0)}% confidence',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _InfoTile(label: 'Use case', value: useCase.displayName),
          _InfoTile(label: 'Original text', value: detection.rawText),
          const SizedBox(height: 8),
          Text(
            'Steps',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          if (detection.steps.isEmpty)
            const Text('No calculation steps available.')
          else
            ...detection.steps.asMap().entries.map(
              (entry) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        child: Text('${entry.key + 1}'),
                      ),
                      if (entry.key < detection.steps.length - 1)
                        Container(
                          width: 2,
                          height: 40,
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: ListTile(
                        title: Text(entry.value.label),
                        subtitle: Text(entry.value.expression),
                        trailing: Text(
                          entry.value.result,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          SelectableText(value),
        ],
      ),
    );
  }
}
