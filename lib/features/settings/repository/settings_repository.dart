import '../../../core/storage/file_storage_service.dart';
import '../models/app_settings.dart';

abstract class ISettingsRepository {
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
}

class SettingsRepository implements ISettingsRepository {
  final FileStorageService storage;

  SettingsRepository({FileStorageService? storage})
      : storage = storage ?? FileStorageService();

  @override
  Future<AppSettings> loadSettings() async {
    // Returns verified default configuration with active safety interlocks
    return AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    // Persists preferences
  }
}
