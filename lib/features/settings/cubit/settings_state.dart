import 'package:equatable/equatable.dart';
import '../models/app_settings.dart';

class SettingsState extends Equatable {
  final AppSettings settings;
  final String? statusMessage;

  const SettingsState({
    required this.settings,
    this.statusMessage,
  });

  SettingsState copyWith({
    AppSettings? settings,
    String? statusMessage,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      statusMessage: statusMessage,
    );
  }

  @override
  List<Object?> get props => [settings, statusMessage];
}

