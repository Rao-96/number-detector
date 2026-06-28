import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/data/settings/settings_repository.dart';
import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden at startup');
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(sharedPreferencesProvider));
});

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier(this._repository) : super(_repository.load());

  final SettingsRepository _repository;

  Future<void> update(AppSettings settings) async {
    state = settings;
    await _repository.save(settings);
  }

  Future<void> patch(AppSettings Function(AppSettings current) updater) async {
    await update(updater(state));
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  return AppSettingsNotifier(ref.watch(settingsRepositoryProvider));
});

final cameraSettingsRevisionProvider = StateProvider<int>((ref) => 0);
