import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/data/history/history_database.dart';
import 'package:number_detectors/data/history/history_repository.dart';
import 'package:number_detectors/presentation/providers/settings_providers.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository(
    ref.watch(historyDatabaseProvider),
    () => ref.read(appSettingsProvider),
  );
});

final historyDatabaseProvider = Provider((ref) => HistoryDatabase());

final appBootstrapProvider = FutureProvider<void>((ref) async {
  await ref.watch(historyRepositoryProvider).initialize();
});
