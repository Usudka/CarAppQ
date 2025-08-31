/// Константы приложения CarAppQ
/// 
/// Содержит основные константы для конфигурации приложения,
/// включая настройки базы данных, уведомлений и UI параметры
class AppConstants {
  // Предотвращение создания экземпляров
  AppConstants._();
  
  // === ИНФОРМАЦИЯ О ПРИЛОЖЕНИИ ===
  static const String appName = 'CarAppQ';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Автомобильный органайзер';
  
  // === БАЗА ДАННЫХ ===
  static const String databaseName = 'carappq.db';
  static const int databaseVersion = 1;
  
  // Имена таблиц
  static const String vehiclesTable = 'vehicles';
  static const String maintenanceTable = 'maintenance_records';
  static const String fuelTable = 'fuel_records';
  static const String serviceIntervalsTable = 'service_intervals';
  static const String categoriesTable = 'maintenance_categories';
  
  // === УВЕДОМЛЕНИЯ ===
  static const String notificationChannelId = 'carappq_maintenance';
  static const String notificationChannelName = 'Напоминания о техобслуживании';
  static const String notificationChannelDescription = 
      'Уведомления о предстоящем техническом обслуживании автомобиля';
  
  // ID типов уведомлений
  static const int maintenanceReminderNotificationId = 1000;
  static const int urgentMaintenanceNotificationId = 2000;
  static const int insuranceReminderNotificationId = 3000;
  
  // === ПОРОГОВЫЕ ЗНАЧЕНИЯ ===
  // Статус обслуживания (в днях и километрах)
  static const int normalStatusDaysThreshold = 30;
  static const int warningStatusDaysThreshold = 7;
  static const int normalStatusKmThreshold = 1000;
  static const int warningStatusKmThreshold = 200;
  
  // Лимиты валидации
  static const int maxVehicleYear = 2030;
  static const int minVehicleYear = 1900;
  static const double maxMileage = 9999999.0;
  static const double maxFuelAmount = 999.0;
  static const double maxServiceCost = 999999.0;
  static const double maxMaintenanceCost = 999999.0;
  
  // === UI КОНСТАНТЫ ===
  // Размеры экранов
  static const double tabletBreakpoint = 600.0;
  static const double desktopBreakpoint = 1200.0;
  
  // Отступы и размеры
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 8.0;
  
  // Размеры кнопок (accessibility)
  static const double minTouchTarget = 48.0;
  static const double iconSize = 24.0;
  static const double largeIconSize = 32.0;
  
  // === ИНТЕРВАЛЫ ОБСЛУЖИВАНИЯ ===
  // Стандартные интервалы в километрах
  static const Map<String, int> defaultServiceIntervals = {
    'Замена масла': 10000,
    'Замена фильтра': 15000,
    'Замена тормозной жидкости': 40000,
    'Замена охлаждающей жидкости': 60000,
    'Замена свечей зажигания': 30000,
    'Проверка тормозов': 20000,
  };
  
  // Стандартные интервалы в днях
  static const Map<String, int> defaultTimeIntervals = {
    'Замена масла': 365,
    'Замена фильтра': 365,
    'Замена тормозной жидкости': 730, // 2 года
    'Замена охлаждающей жидкости': 1095, // 3 года
    'Проверка кондиционера': 365,
    'Техосмотр': 365,
  };
  
  // === ТИПЫ ТОПЛИВА ===
  static const List<String> fuelTypes = [
    'АИ-92',
    'АИ-95',
    'АИ-98',
    'ДТ',
    'Газ',
    'Электричество',
  ];
  
  // === СТАНДАРТНЫЕ ЦВЕТА АВТОМОБИЛЕЙ ===
  static const List<String> vehicleColors = [
    'Белый',
    'Черный',
    'Серый',
    'Серебристый',
    'Красный',
    'Синий',
    'Зеленый',
    'Желтый',
    'Оранжевый',
    'Фиолетовый',
    'Коричневый',
    'Бежевый',
    'Голубой',
    'Розовый',
    'Золотой',
  ];
  
  // === ЦВЕТА СТАТУСОВ ===
  static const Map<String, int> statusColors = {
    'normal': 0xFF4CAF50,    // Зеленый
    'warning': 0xFFFF9800,   // Оранжевый
    'critical': 0xFFF44336,  // Красный
    'unknown': 0xFF9E9E9E,   // Серый
  };
  
  // === НАСТРОЙКИ ПРОИЗВОДИТЕЛЬНОСТИ ===
  static const int maxListItemsPerPage = 50;
  static const int cacheExpirationHours = 24;
  static const int maxBackupFilesCount = 5;
  
  // === ФОРМАТЫ ДАННЫХ ===
  static const String dateFormat = 'dd.MM.yyyy';
  static const String dateTimeFormat = 'dd.MM.yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  
  // === НАСТРОЙКИ ЭКСПОРТА ===
  static const List<String> exportFormats = ['PDF', 'Excel', 'CSV'];
  static const String defaultExportFormat = 'PDF';
  
  // === НАСТРОЙКИ БЕЗОПАСНОСТИ ===
  static const int maxLoginAttempts = 3;
  static const int lockoutDurationMinutes = 15;
  static const bool requireBiometricAuth = false;
  
  // === СООБЩЕНИЯ ОБ ОШИБКАХ ===
  static const String errorDatabaseConnection = 'Ошибка подключения к базе данных';
  static const String errorNetworkConnection = 'Нет подключения к интернету';
  static const String errorValidation = 'Проверьте правильность введенных данных';
  static const String errorPermissionDenied = 'Недостаточно прав доступа';
  static const String errorFileNotFound = 'Файл не найден';
  
  // === СООБЩЕНИЯ УСПЕХА ===
  static const String successVehicleAdded = 'Автомобиль успешно добавлен';
  static const String successMaintenanceRecorded = 'Запись о техобслуживании сохранена';
  static const String successFuelRecorded = 'Заправка записана';
  static const String successDataExported = 'Данные успешно экспортированы';
}