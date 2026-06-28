import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/domain/usecases/use_case_registry.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';

class UseCaseSelector extends ConsumerWidget {
  const UseCaseSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeId = ref.watch(activeUseCaseIdProvider);

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        isExpanded: true,
        value: activeId,
        items: [
          for (final id in UseCaseRegistry.allIds)
            DropdownMenuItem(
              value: id,
              child: Text(UseCaseRegistry.displayNames[id] ?? id),
            ),
        ],
        onChanged: (value) {
          if (value == null) {
            return;
          }
          ref.read(activeUseCaseIdProvider.notifier).state = value;
          ref.read(detectionResultsProvider.notifier).state = const [];
        },
      ),
    );
  }
}
