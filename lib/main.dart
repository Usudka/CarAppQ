import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/services/database_service.dart';
import 'core/services/notification_service.dart';
import 'features/vehicles/data/repositories/vehicle_repository.dart';
import 'features/vehicles/presentation/providers/vehicle_provider.dart';
import 'features/maintenance/data/repositories/maintenance_repository.dart';
import 'features/maintenance/presentation/providers/maintenance_provider.dart';
import 'features/fuel/data/repositories/fuel_repository.dart';
import 'features/fuel/presentation/providers/fuel_provider.dart';
import 'shared/constants/app_theme.dart';
import 'shared/routes/app_routes.dart';

/// Точка входа в приложение CarAppQ
/// 
/// Инициализирует основные сервисы и настраивает провайдеры состояния
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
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
    
    // Инициализация уведомлений
    await NotificationService.instance.initialize();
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
      ],
      child: MaterialApp(
        title: 'CarAppQ - Автомобильный Органайзер',
        debugShowCheckedModeBanner: false,
        
        // Настройка темы приложения
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        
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
        locale: const Locale('ru', 'RU'),
        
        // Настройка маршрутизации
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}