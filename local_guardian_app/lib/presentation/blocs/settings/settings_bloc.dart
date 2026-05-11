import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/settings_repository.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository settingsRepository;

  SettingsBloc({required this.settingsRepository}) : super(const SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateNotifications>(_onUpdateNotifications);
    on<UpdatePrivacyMode>(_onUpdatePrivacyMode);
    on<UpdateAutoSync>(_onUpdateAutoSync);
    on<UpdateDarkMode>(_onUpdateDarkMode);
    on<ClearAllData>(_onClearAllData);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());
    try {
      final settings = await settingsRepository.getSettings();
      emit(SettingsLoaded(
        notificationsEnabled: settings['notificationsEnabled'] as bool,
        privacyMode: settings['privacyMode'] as bool,
        autoSync: settings['autoSync'] as bool,
        darkMode: settings['darkMode'] as bool,
      ));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> _onUpdateNotifications(
    UpdateNotifications event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingsLoaded) {
      await settingsRepository.setNotificationsEnabled(event.enabled);
      emit(currentState.copyWith(notificationsEnabled: event.enabled));
    }
  }

  Future<void> _onUpdatePrivacyMode(
    UpdatePrivacyMode event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingsLoaded) {
      await settingsRepository.setPrivacyMode(event.enabled);
      emit(currentState.copyWith(privacyMode: event.enabled));
    }
  }

  Future<void> _onUpdateAutoSync(
    UpdateAutoSync event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingsLoaded) {
      await settingsRepository.setAutoSync(event.enabled);
      emit(currentState.copyWith(autoSync: event.enabled));
    }
  }

  Future<void> _onUpdateDarkMode(
    UpdateDarkMode event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state;
    if (currentState is SettingsLoaded) {
      await settingsRepository.setDarkMode(event.enabled);
      emit(currentState.copyWith(darkMode: event.enabled));
    }
  }

  Future<void> _onClearAllData(
    ClearAllData event,
    Emitter<SettingsState> emit,
  ) async {
    await settingsRepository.clearAllData();
    emit(const SettingsLoaded(
      notificationsEnabled: true,
      privacyMode: true,
      autoSync: true,
      darkMode: false,
    ));
  }
}
