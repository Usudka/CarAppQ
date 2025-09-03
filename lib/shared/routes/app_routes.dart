import 'package:flutter/material.dart';

import '../../features/vehicles/presentation/pages/splash_screen.dart';
import '../../features/vehicles/presentation/pages/home_screen.dart';
import '../../features/vehicles/presentation/pages/vehicle_list_screen.dart';
import '../../features/vehicles/presentation/pages/add_vehicle_screen.dart';
import '../../features/vehicles/presentation/pages/vehicle_details_screen.dart';
import '../../features/maintenance/presentation/pages/maintenance_list_screen.dart';
import '../../features/maintenance/presentation/pages/add_edit_maintenance_screen.dart';
import '../../features/fuel/presentation/pages/fuel_list_screen.dart';
import '../../features/fuel/presentation/pages/add_edit_fuel_screen.dart';
import '../../features/analytics/presentation/pages/analytics_screen.dart';
import '../../features/settings/presentation/pages/settings_screen.dart';
import '../widgets/custom_app_bar.dart';

/// Маршруты приложения CarAppQ
/// 
/// Определяет все доступные экраны и навигацию между ними
class AppRoutes {
  // Предотвращение создания экземпляров
  AppRoutes._();

  // === НАЗВАНИЯ МАРШРУТОВ ===
  static const String splash = '/';
  static const String home = '/home';
  static const String vehicleList = '/vehicles';
  static const String addVehicle = '/vehicles/add';
  static const String editVehicle = '/vehicles/edit';
  static const String vehicleDetails = '/vehicles/details';
  static const String maintenance = '/maintenance';
  static const String addMaintenance = '/maintenance/add';
  static const String fuel = '/fuel';
  static const String addFuel = '/fuel/add';
  static const String analytics = '/analytics';
  static const String settings = '/settings';

  /// Генерация маршрутов приложения
  /// 
  /// [settings] Настройки маршрута
  /// Возвращает соответствующий виджет экрана с анимацией
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return createFadeRoute(
          const SplashScreen(),
          settings,
        );

      case home:
        return createFadeRoute(
          const HomeScreen(),
          settings,
        );

      case vehicleList:
        return createSlideRoute(
          const VehicleListScreen(),
          settings,
        );

      case addVehicle:
        return createScaleRoute(
          const AddVehicleScreen(),
          settings,
        );

      case editVehicle:
        final vehicleId = settings.arguments as int?;
        if (vehicleId == null) {
          return _errorRoute('Vehicle ID is required for editing');
        }
        return createScaleRoute(
          AddVehicleScreen(vehicleId: vehicleId),
          settings,
        );

      case vehicleDetails:
        final vehicleId = settings.arguments as int?;
        if (vehicleId == null) {
          return _errorRoute('Vehicle ID is required for details');
        }
        return createScaleRoute(
          VehicleDetailsScreen(vehicleId: vehicleId),
          settings,
        );

      case maintenance:
        return createSlideRoute(
          const MaintenanceListScreen(),
          settings,
        );

      case addMaintenance:
        final vehicleId = settings.arguments as int?;
        return createSlideRoute(
          AddEditMaintenanceScreen(vehicleId: vehicleId),
          settings,
        );

      case fuel:
        return createSlideRoute(
          const FuelListScreen(),
          settings,
        );

      case addFuel:
        final vehicleId = settings.arguments as int?;
        return createSlideRoute(
          AddEditFuelScreen(vehicleId: vehicleId),
          settings,
        );

      case analytics:
        return createSlideRoute(
          const AnalyticsScreen(),
          settings,
        );

      case AppRoutes.settings:
        return createSlideRoute(
          const SettingsScreen(),
          settings,
        );

      default:
        return _errorRoute('Route ${settings.name} not found');
    }
  }

  /// Создание маршрута с анимацией слайда
  /// 
  /// [page] Виджет страницы
  /// [settings] Настройки маршрута
  static Route<dynamic> createSlideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.ease;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// Создание маршрута с анимацией затухания
  /// 
  /// [page] Виджет страницы
  /// [settings] Настройки маршрута
  static Route<dynamic> createFadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }

  /// Создание маршрута с анимацией масштабирования
  /// 
  /// [page] Виджет страницы
  /// [settings] Настройки маршрута
  static Route<dynamic> createScaleRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.8;
        const end = 1.0;
        const curve = Curves.easeOutBack;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return ScaleTransition(
          scale: animation.drive(tween),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  /// Создание маршрута ошибки
  /// 
  /// [message] Сообщение об ошибке
  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: CustomAppBar(
          title: 'Ошибка',
          backgroundColor: Colors.red,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  'Страница не найдена',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(_).pushNamedAndRemoveUntil(
                      home,
                      (route) => false,
                    );
                  },
                  child: const Text('На главную'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // === ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ НАВИГАЦИИ ===

  /// Навигация на главный экран с очисткой стека
  static void navigateToHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      home,
      (route) => false,
    );
  }

  /// Навигация назад с проверкой возможности
  static void navigateBack(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      navigateToHome(context);
    }
  }

  /// Навигация к списку автомобилей
  static void navigateToVehicleList(BuildContext context) {
    Navigator.of(context).pushNamed(vehicleList);
  }

  /// Навигация к добавлению автомобиля
  static void navigateToAddVehicle(BuildContext context) {
    Navigator.of(context).pushNamed(addVehicle);
  }

  /// Навигация к редактированию автомобиля
  static void navigateToEditVehicle(BuildContext context, int vehicleId) {
    Navigator.of(context).pushNamed(editVehicle, arguments: vehicleId);
  }

  /// Навигация к деталям автомобиля
  static void navigateToVehicleDetails(BuildContext context, int vehicleId) {
    Navigator.of(context).pushNamed(vehicleDetails, arguments: vehicleId);
  }

  /// Навигация к техобслуживанию
  static void navigateToMaintenance(BuildContext context) {
    Navigator.of(context).pushNamed(maintenance);
  }

  /// Навигация к добавлению записи о техобслуживании
  static void navigateToAddMaintenance(BuildContext context, {int? vehicleId}) {
    Navigator.of(context).pushNamed(addMaintenance, arguments: vehicleId);
  }

  /// Навигация к заправкам
  static void navigateToFuel(BuildContext context) {
    Navigator.of(context).pushNamed(fuel);
  }

  /// Навигация к добавлению заправки
  static void navigateToAddFuel(BuildContext context, {int? vehicleId}) {
    Navigator.of(context).pushNamed(addFuel, arguments: vehicleId);
  }

  /// Навигация к аналитике
  static void navigateToAnalytics(BuildContext context) {
    Navigator.of(context).pushNamed(analytics);
  }

  /// Навигация к настройкам
  static void navigateToSettings(BuildContext context) {
    Navigator.of(context).pushNamed(settings);
  }
}