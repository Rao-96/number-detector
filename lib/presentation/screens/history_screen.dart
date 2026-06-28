import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:number_detectors/presentation/providers/bootstrap_providers.dart';
import 'package:number_detectors/presentation/providers/ocr_providers.dart';
import 'package:number_detectors/presentation/widgets/empty_state.dart';
import 'package:number_detectors/presentation/widgets/history_card.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refresh = ref.watch(historyRefreshProvider);

    return FutureBuilder(
      key: ValueKey(refresh),
      future: ref.read(historyRepositoryProvider).getAll(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        final records = snapshot.data ?? [];
        if (records.isEmpty) {
          return EmptyState(
            icon: Icons.history,
            title: 'No captures yet',
            message: 'Run a scan in Live, Capture, or Browser mode.',
            actionLabel: 'Go to Live',
            onAction: () => context.go('/live'),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.read(historyRefreshProvider.notifier).state++;
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: records.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      await ref.read(historyRepositoryProvider).clearAll();
                      ref.read(historyRefreshProvider.notifier).state++;
                    },
                    icon: const Icon(Icons.delete_sweep_outlined),
                    label: const Text('Clear all'),
                  ),
                );
              }

              final record = records[index - 1];
              return Dismissible(
                key: ValueKey(record.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Theme.of(context).colorScheme.error,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) async {
                  await ref.read(historyRepositoryProvider).delete(record.id);
                  ref.read(historyRefreshProvider.notifier).state++;
                },
                child: HistoryCard(
                  record: record,
                  onTap: () => context.push('/history/${record.id}'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
