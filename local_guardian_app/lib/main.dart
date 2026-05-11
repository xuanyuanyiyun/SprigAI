import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/platform/platform_adapter.dart';
import 'data/models/child_profile.dart';
import 'data/models/risk_event.dart';
import 'data/models/usage_stats.dart';
import 'data/models/family_policy.dart';
import 'data/repositories/device_repository.dart';
import 'data/repositories/risk_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/local_ai_service.dart';
import 'data/services/encryption_service.dart';
import 'data/services/sync_service.dart';
import 'presentation/blocs/dashboard/dashboard_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';
import 'presentation/blocs/children/children_bloc.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';
import 'presentation/screens/onboarding/setup_wizard_screen.dart';
import 'presentation/screens/desktop/desktop_main_screen.dart';
import 'di/injection_container.dart';
import 'core/constants/app_constants.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await _initializeHive();
  await _initializeServices();

  runApp(const LocalGuardianApp());
}

Future<void> _initializeHive() async {
  await Hive.initFlutter();

  Hive.registerAdapter(ChildProfileAdapter());
  Hive.registerAdapter(ProtectionModeAdapter());
  Hive.registerAdapter(RiskEventAdapter());
  Hive.registerAdapter(RiskCategoryAdapter());
  Hive.registerAdapter(RiskLevelAdapter());
  Hive.registerAdapter(EventActionAdapter());
  Hive.registerAdapter(UsageStatsAdapter());
  Hive.registerAdapter(FamilyPolicyAdapter());
  Hive.registerAdapter(TimePolicyAdapter());
  Hive.registerAdapter(ContentPolicyAdapter());
  Hive.registerAdapter(TimeWindowAdapter());

  await Hive.openBox<ChildProfile>('children');
  await Hive.openBox<RiskEvent>('risks');
  await Hive.openBox<FamilyPolicy>('policies');
  await Hive.openBox('settings');
}

Future<void> _initializeServices() async {
  await GetIt.instance.registerSingleton<EncryptionService>(
    EncryptionService()..initialize(),
  );

  GetIt.instance.registerSingleton<LocalAIService>(
    LocalAIService(),
  );

  GetIt.instance.registerLazySingleton<SyncService>(
    () => SyncService(),
  );
}

class LocalGuardianApp extends StatelessWidget {
  const LocalGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    final platform = PlatformAdapterFactory.create();

    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardBloc>(
          create: (context) => DashboardBloc(
            deviceRepository: GetIt.instance<DeviceRepository>(),
            riskRepository: GetIt.instance<RiskRepository>(),
          )..add(const LoadDashboard()),
        ),
        BlocProvider<SettingsBloc>(
          create: (context) => SettingsBloc(
            settingsRepository: GetIt.instance<SettingsRepository>(),
          )..add(const LoadSettings()),
        ),
        BlocProvider<ChildrenBloc>(
          create: (context) => ChildrenBloc(
            deviceRepository: GetIt.instance<DeviceRepository>(),
          )..add(const LoadChildren()),
        ),
      ],
      child: MaterialApp(
        title: '护苗AI卫士',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: _buildHome(platform),
        routes: {
          '/dashboard': (context) => const DashboardScreen(),
          '/settings': (context) => const SettingsScreen(),
          '/onboarding': (context) => const SetupWizardScreen(),
          '/desktop': (context) => const DesktopMainScreen(),
        },
      ),
    );
  }

  Widget _buildHome(PlatformAdapter platform) {
    if (platform.isDesktop) {
      return const DesktopMainScreen();
    }
    return const AppRoot();
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _isFirstLaunch = true;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final settings = await Hive.openBox('settings');
    _isFirstLaunch = settings.get('isFirstLaunch', defaultValue: true);
    if (_isFirstLaunch) {
      await settings.put('isFirstLaunch', false);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_isFirstLaunch) {
      return const SetupWizardScreen();
    }
    return const DashboardScreen();
  }
}
