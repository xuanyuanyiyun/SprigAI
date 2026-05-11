part of 'settings_bloc.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

class SettingsLoaded extends SettingsState {
  final bool notificationsEnabled;
  final bool privacyMode;
  final bool autoSync;
  final bool darkMode;

  const SettingsLoaded({
    required this.notificationsEnabled,
    required this.privacyMode,
    required this.autoSync,
    required this.darkMode,
  });

  @override
  List<Object?> get props => [
        notificationsEnabled,
        privacyMode,
        autoSync,
        darkMode,
      ];

  SettingsLoaded copyWith({
    bool? notificationsEnabled,
    bool? privacyMode,
    bool? autoSync,
    bool? darkMode,
  }) {
    return SettingsLoaded(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      privacyMode: privacyMode ?? this.privacyMode,
      autoSync: autoSync ?? this.autoSync,
      darkMode: darkMode ?? this.darkMode,
    );
  }
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}
