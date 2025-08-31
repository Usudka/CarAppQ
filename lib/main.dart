import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/services/database_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/maintenance_reminder_service.dart';
import 'features/vehicles/data/repositories/vehicle_repository.dart';
import 'features/vehicles/presentation/providers/vehicle_provider.dart';
import 'features/maintenance/data/repositories/maintenance_repository.dart';
import 'features/maintenance/presentation/providers/maintenance_provider.dart';
import 'features/fuel/data/repositories/fuel_repository.dart';
import 'features/fuel/presentation/providers/fuel_provider.dart';
import 'features/analytics/presentation/providers/analytics_provider.dart';
import 'features/settings/data/services/settings_service.dart';
import 'features/settings/presentation/providers/settings_provider.dart';
import 'shared/constants/app_theme.dart';
import 'shared/routes/app_routes.dart';

/// Точка входа в приложение CarAppQ
/// 
/// Инициализирует основные сервисы и настраивает провайдеры состояния
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Настройка ориентаций экрана
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // Инициализация сервисов приложения
  await _initializeServices();
  
  runApp(const CarAppQ());
}

/// Инициализирует критически важные сервисы приложения
/// 
/// Включает настройку базы данных и уведомлений
Future<void> _initializeServices() async {
  try {
    // Инициализация базы данных
    await DatabaseService.instance.database;
    
    // Инициализация настроек
    await SettingsService.instance.initialize();
    
    // Инициализация уведомлений
    await NotificationService.instance.initialize();
    
    // Запрос разрешений на уведомления
    await NotificationService.instance.requestPermissions();
    
    // Запуск проверки напоминаний о техобслуживании
    await MaintenanceReminderService.instance.scheduleRegularCheck();
  } catch (e) {
    // Логирование ошибок инициализации
    debugPrint('Ошибка инициализации сервисов: $e');
  }
}

/// Главный виджет приложения CarAppQ
/// 
/// Настраивает провайдеры состояния, тему и маршрутизацию
class CarAppQ extends StatelessWidget {
  const CarAppQ({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Провайдер для управления настройками
        ChangeNotifierProvider(
          create: (context) => SettingsProvider(
            settingsService: SettingsService.instance,
          ),
        ),
        // Провайдер для управления автомобилями
        ChangeNotifierProvider(
          create: (context) => VehicleProvider(
            repository: VehicleRepository(databaseService: DatabaseService.instance),
          ),
        ),
        // Провайдер для управления техобслуживанием
        ChangeNotifierProvider(
          create: (context) => MaintenanceProvider(
            MaintenanceRepository(DatabaseService.instance),
          ),
        ),
        // Провайдер для управления заправками
        ChangeNotifierProvider(
          create: (context) => FuelProvider(
            repository: FuelRepository(databaseService: DatabaseService()),
          ),
        ),
        // Провайдер для аналитики
        ChangeNotifierProvider(
          create: (context) => AnalyticsProvider(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return MaterialApp(
            title: 'CarAppQ - Автомобильный Органайзер',
            debugShowCheckedModeBanner: false,
            
            // Настройка темы приложения
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsProvider.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
            
            // Локализация
            supportedLocales: const [
              Locale('ru', 'RU'), // Русский
              Locale('en', 'US'), // Английский
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            locale: Locale(settingsProvider.language, settingsProvider.language == 'ru' ? 'RU' : 'US'),
            
            // Настройка маршрутизации
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRoutes.generateRoute,
          );
        },
      ),
    );
  }
}