import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/repositories/device_repository.dart';
import '../data/repositories/risk_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/services/local_ai_service.dart';
import '../data/services/encryption_service.dart';
import '../data/services/sync_service.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  getIt.registerSingleton<FlutterSecureStorage>(secureStorage);

  final encryptionService = EncryptionService(secureStorage: secureStorage);
  await encryptionService.initialize();
  getIt.registerSingleton<EncryptionService>(encryptionService);

  getIt.registerSingleton<LocalAIService>(LocalAIService());
  await getIt<LocalAIService>().initialize();

  final syncService = SyncService();
  await syncService.initialize();
  getIt.registerSingleton<SyncService>(syncService);

  getIt.registerSingleton<DeviceRepository>(DeviceRepository());
  getIt.registerSingleton<RiskRepository>(RiskRepository());
  getIt.registerSingleton<SettingsRepository>(SettingsRepository());
}

Future<void> resetServiceLocator() async {
  await getIt.reset();
}
