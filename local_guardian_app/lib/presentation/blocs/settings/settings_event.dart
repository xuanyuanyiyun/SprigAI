part of 'settings_bloc.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

class UpdateNotifications extends SettingsEvent {
  final bool enabled;

  const UpdateNotifications(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class UpdatePrivacyMode extends SettingsEvent {
  final bool enabled;

  const UpdatePrivacyMode(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class UpdateAutoSync extends SettingsEvent {
  final bool enabled;

  const UpdateAutoSync(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class UpdateDarkMode extends SettingsEvent {
  final bool enabled;

  const UpdateDarkMode(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class ClearAllData extends SettingsEvent {
  const ClearAllData();
}
