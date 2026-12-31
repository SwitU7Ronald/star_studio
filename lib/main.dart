import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection.dart';
import 'core/services/midi_service.dart';
import 'core/services/voice_catalog_service.dart';
import 'core/theme/app_theme.dart';

import 'features/backup_sysex/cubit/backup_cubit.dart';
import 'features/backup_sysex/repository/backup_repository.dart';
import 'features/kit_editor/cubit/kit_cubit.dart';
import 'features/kit_editor/repository/kit_repository.dart';
import 'features/note_mapping/cubit/mapping_cubit.dart';
import 'features/note_mapping/repository/mapping_repository.dart';
import 'features/sequencer/cubit/sequencer_cubit.dart';
import 'features/sequencer/repository/sequencer_repository.dart';
import 'features/settings/cubit/settings_cubit.dart';
import 'features/settings/repository/settings_repository.dart';
import 'features/shell/presentation/home_screen.dart';
import 'features/song_arranger/cubit/song_cubit.dart';
import 'features/song_arranger/repository/song_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Dependency Injection Service Locator (get_it)
  await initServiceLocator();

  // 2. Initialize Core Hardware Engines
  await sl<MidiService>().init();
  await sl<VoiceCatalogService>().loadVoices();

  runApp(const RockstarPad20ProAdvancedApp());
}

class RockstarPad20ProAdvancedApp extends StatelessWidget {
  const RockstarPad20ProAdvancedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<IKitRepository>.value(value: sl<IKitRepository>()),
        RepositoryProvider<IMappingRepository>.value(value: sl<IMappingRepository>()),
        RepositoryProvider<ISequencerRepository>.value(value: sl<ISequencerRepository>()),
        RepositoryProvider<ISongRepository>.value(value: sl<ISongRepository>()),
        RepositoryProvider<IBackupRepository>.value(value: sl<IBackupRepository>()),
        RepositoryProvider<ISettingsRepository>.value(value: sl<ISettingsRepository>()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<KitCubit>(create: (_) => sl<KitCubit>()),
          BlocProvider<MappingCubit>(create: (_) => sl<MappingCubit>()),
          BlocProvider<SequencerCubit>(create: (_) => sl<SequencerCubit>()),
          BlocProvider<SongCubit>(create: (_) => sl<SongCubit>()),
          BlocProvider<BackupCubit>(create: (_) => sl<BackupCubit>()),
          BlocProvider<SettingsCubit>(create: (_) => sl<SettingsCubit>()),
        ],
        child: MaterialApp(
          title: AppConstants.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
