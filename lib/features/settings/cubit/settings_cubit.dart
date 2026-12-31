import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/app_settings.dart';
import '../repository/settings_repository.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final ISettingsRepository _repository;

  SettingsCubit({ISettingsRepository? repository})
      : _repository = repository ?? SettingsRepository(),
        super(SettingsState(settings: AppSettings()));

  Future<void> loadSettings() async {
    final s = await _repository.loadSettings();
    emit(state.copyWith(settings: s));
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    await _repository.saveSettings(newSettings);
    emit(state.copyWith(
      settings: newSettings,
      statusMessage: "Preferences saved successfully.",
    ));
  }

  void toggleGetFileInfo(bool val) {
    emit(state.copyWith(
      settings: state.settings.copyWith(isGetFileInfo: val),
    ));
  }

  void toggleCoverOrg(bool val) {
    emit(state.copyWith(
      settings: state.settings.copyWith(isCoverOrg: val),
    ));
  }

  void toggleRemPtnFiles(bool val) {
    emit(state.copyWith(
      settings: state.settings.copyWith(isRemPtnFiles: val),
    ));
  }

  void toggleRemKitFiles(bool val) {
    emit(state.copyWith(
      settings: state.settings.copyWith(isRemKitFiles: val),
    ));
  }

  void toggleRemSongFiles(bool val) {
    emit(state.copyWith(
      settings: state.settings.copyWith(isRemSongFiles: val),
    ));
  }

  void toggleRemMapFiles(bool val) {
    emit(state.copyWith(
      settings: state.settings.copyWith(isRemMapFiles: val),
    ));
  }

  void resetToDefaults() {
    final def = AppSettings();
    updateSettings(def);
  }
}

