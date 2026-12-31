import 'package:get_it/get_it.dart';
import '../protocol/sysex_protocol.dart';
import '../services/audio_engine.dart';
import '../services/midi_service.dart';
import '../services/voice_catalog_service.dart';
import '../storage/file_storage_service.dart';

import '../../features/kit_editor/repository/kit_repository.dart';
import '../../features/kit_editor/cubit/kit_cubit.dart';

import '../../features/note_mapping/repository/mapping_repository.dart';
import '../../features/note_mapping/cubit/mapping_cubit.dart';

import '../../features/sequencer/repository/sequencer_repository.dart';
import '../../features/sequencer/cubit/sequencer_cubit.dart';

import '../../features/song_arranger/repository/song_repository.dart';
import '../../features/song_arranger/cubit/song_cubit.dart';

import '../../features/backup_sysex/repository/backup_repository.dart';
import '../../features/backup_sysex/cubit/backup_cubit.dart';

import '../../features/settings/repository/settings_repository.dart';
import '../../features/settings/cubit/settings_cubit.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // 1. Core Services & Engines (Singletons)
  if (!sl.isRegistered<FileStorageService>()) {
    sl.registerLazySingleton<FileStorageService>(() => FileStorageService());
  }
  if (!sl.isRegistered<VoiceCatalogService>()) {
    sl.registerLazySingleton<VoiceCatalogService>(() => VoiceCatalogService());
  }
  if (!sl.isRegistered<AudioEngine>()) {
    sl.registerLazySingleton<AudioEngine>(() => AudioEngine());
  }
  if (!sl.isRegistered<MidiService>()) {
    sl.registerLazySingleton<MidiService>(() => MidiService());
  }
  if (!sl.isRegistered<SysexProtocol>()) {
    sl.registerLazySingleton<SysexProtocol>(() => SysexProtocol());
  }

  // 2. Feature Repositories (Singletons)
  if (!sl.isRegistered<IKitRepository>()) {
    sl.registerLazySingleton<IKitRepository>(() => KitRepository(storage: sl()));
  }
  if (!sl.isRegistered<IMappingRepository>()) {
    sl.registerLazySingleton<IMappingRepository>(() => MappingRepository(storage: sl()));
  }
  if (!sl.isRegistered<ISequencerRepository>()) {
    sl.registerLazySingleton<ISequencerRepository>(() => SequencerRepository(storage: sl()));
  }
  if (!sl.isRegistered<ISongRepository>()) {
    sl.registerLazySingleton<ISongRepository>(() => SongRepository(storage: sl()));
  }
  if (!sl.isRegistered<IBackupRepository>()) {
    sl.registerLazySingleton<IBackupRepository>(() => BackupRepository(midi: sl()));
  }
  if (!sl.isRegistered<ISettingsRepository>()) {
    sl.registerLazySingleton<ISettingsRepository>(() => SettingsRepository(storage: sl()));
  }

  // 3. Feature Cubits (Factory instances)
  if (!sl.isRegistered<KitCubit>()) {
    sl.registerFactory(() => KitCubit(repository: sl()));
  }
  if (!sl.isRegistered<MappingCubit>()) {
    sl.registerFactory(() => MappingCubit(repository: sl()));
  }
  if (!sl.isRegistered<SequencerCubit>()) {
    sl.registerFactory(() => SequencerCubit(repository: sl()));
  }
  if (!sl.isRegistered<SongCubit>()) {
    sl.registerFactory(() => SongCubit(repository: sl()));
  }
  if (!sl.isRegistered<BackupCubit>()) {
    sl.registerFactory(() => BackupCubit(repository: sl()));
  }
  if (!sl.isRegistered<SettingsCubit>()) {
    sl.registerFactory(() => SettingsCubit(repository: sl()));
  }
}
