/// Модель настроек приложения
/// 
/// Содержит все настройки пользователя и конфигурацию приложения
class AppSettings {
  // Основные настройки
  final String currency;
  final String distanceUnit; // km, miles
  final String fuelUnit; // liters, gallons
  final String language; // ru, en
  
  // Настройки темы
  final bool isDarkTheme;
  final String accentColor;
  
  // Настройки уведомлений
  final bool notificationsEnabled;
  final bool maintenanceReminders;
  final bool fuelReminders;
  final int reminderDaysBefore;
  
  // Настройки резервного копирования
  final bool autoBackup;
  final int backupFrequency; // дни
  final String backupLocation;
  
  // Настройки конфиденциальности
  final bool analyticsEnabled;
  final bool crashReportsEnabled;
  
  // Прочие настройки
  final bool showWelcomeScreen;
  final String defaultVehicleView; // list, grid, cards
  final bool confirmDeleteActions;

  const AppSettings({
    this.currency = 'RUB',
    this.distanceUnit = 'km',
    this.fuelUnit = 'liters',
    this.language = 'ru',
    this.isDarkTheme = false,
    this.accentColor = 'blue',
    this.notificationsEnabled = true,
    this.maintenanceReminders = true,
    this.fuelReminders = false,
    this.reminderDaysBefore = 7,
    this.autoBackup = false,
    this.backupFrequency = 7,
    this.backupLocation = 'local',
    this.analyticsEnabled = true,
    this.crashReportsEnabled = true,
    this.showWelcomeScreen = true,
    this.defaultVehicleView = 'list',
    this.confirmDeleteActions = true,
  });

  /// Создание копии с изменениями
  AppSettings copyWith({
    String? currency,
    String? distanceUnit,
    String? fuelUnit,
    String? language,
    bool? isDarkTheme,
    String? accentColor,
    bool? notificationsEnabled,
    bool? maintenanceReminders,
    bool? fuelReminders,
    int? reminderDaysBefore,
    bool? autoBackup,
    int? backupFrequency,
    String? backupLocation,
    bool? analyticsEnabled,
    bool? crashReportsEnabled,
    bool? showWelcomeScreen,
    String? defaultVehicleView,
    bool? confirmDeleteActions,
  }) {
    return AppSettings(
      currency: currency ?? this.currency,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      fuelUnit: fuelUnit ?? this.fuelUnit,
      language: language ?? this.language,
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      accentColor: accentColor ?? this.accentColor,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      maintenanceReminders: maintenanceReminders ?? this.maintenanceReminders,
      fuelReminders: fuelReminders ?? this.fuelReminders,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      autoBackup: autoBackup ?? this.autoBackup,
      backupFrequency: backupFrequency ?? this.backupFrequency,
      backupLocation: backupLocation ?? this.backupLocation,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      crashReportsEnabled: crashReportsEnabled ?? this.crashReportsEnabled,
      showWelcomeScreen: showWelcomeScreen ?? this.showWelcomeScreen,
      defaultVehicleView: defaultVehicleView ?? this.defaultVehicleView,
      confirmDeleteActions: confirmDeleteActions ?? this.confirmDeleteActions,
    );
  }

  /// Преобразование в Map для сохранения
  Map<String, dynamic> toMap() {
    return {
      'currency': currency,
      'distance_unit': distanceUnit,
      'fuel_unit': fuelUnit,
      'language': language,
      'is_dark_theme': isDarkTheme,
      'accent_color': accentColor,
      'notifications_enabled': notificationsEnabled,
      'maintenance_reminders': maintenanceReminders,
      'fuel_reminders': fuelReminders,
      'reminder_days_before': reminderDaysBefore,
      'auto_backup': autoBackup,
      'backup_frequency': backupFrequency,
      'backup_location': backupLocation,
      'analytics_enabled': analyticsEnabled,
      'crash_reports_enabled': crashReportsEnabled,
      'show_welcome_screen': showWelcomeScreen,
      'default_vehicle_view': defaultVehicleView,
      'confirm_delete_actions': confirmDeleteActions,
    };
  }

  /// Создание из Map
  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      currency: map['currency'] ?? 'RUB',
      distanceUnit: map['distance_unit'] ?? 'km',
      fuelUnit: map['fuel_unit'] ?? 'liters',
      language: map['language'] ?? 'ru',
      isDarkTheme: map['is_dark_theme'] ?? false,
      accentColor: map['accent_color'] ?? 'blue',
      notificationsEnabled: map['notifications_enabled'] ?? true,
      maintenanceReminders: map['maintenance_reminders'] ?? true,
      fuelReminders: map['fuel_reminders'] ?? false,
      reminderDaysBefore: map['reminder_days_before'] ?? 7,
      autoBackup: map['auto_backup'] ?? false,
      backupFrequency: map['backup_frequency'] ?? 7,
      backupLocation: map['backup_location'] ?? 'local',
      analyticsEnabled: map['analytics_enabled'] ?? true,
      crashReportsEnabled: map['crash_reports_enabled'] ?? true,
      showWelcomeScreen: map['show_welcome_screen'] ?? true,
      defaultVehicleView: map['default_vehicle_view'] ?? 'list',
      confirmDeleteActions: map['confirm_delete_actions'] ?? true,
    );
  }

  /// Получение символа валюты
  String get currencySymbol {
    switch (currency) {
      case 'RUB':
        return '₽';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'UAH':
        return '₴';
      case 'KZT':
        return '₸';
      default:
        return currency;
    }
  }

  /// Получение названия единицы расстояния
  String get distanceUnitName {
    switch (distanceUnit) {
      case 'km':
        return 'км';
      case 'miles':
        return 'миль';
      default:
        return distanceUnit;
    }
  }

  /// Получение названия единицы топлива
  String get fuelUnitName {
    switch (fuelUnit) {
      case 'liters':
        return 'л';
      case 'gallons':
        return 'галл';
      default:
        return fuelUnit;
    }
  }

  /// Получение названия языка
  String get languageName {
    switch (language) {
      case 'ru':
        return 'Русский';
      case 'en':
        return 'English';
      default:
        return language;
    }
  }

  /// Проверка валидности настроек
  bool get isValid {
    return currency.isNotEmpty &&
           distanceUnit.isNotEmpty &&
           fuelUnit.isNotEmpty &&
           language.isNotEmpty &&
           reminderDaysBefore > 0 &&
           backupFrequency > 0;
  }

  @override
  String toString() {
    return 'AppSettings{currency: $currency, language: $language, '
           'isDarkTheme: $isDarkTheme, notificationsEnabled: $notificationsEnabled}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is AppSettings &&
      other.currency == currency &&
      other.distanceUnit == distanceUnit &&
      other.fuelUnit == fuelUnit &&
      other.language == language &&
      other.isDarkTheme == isDarkTheme &&
      other.accentColor == accentColor &&
      other.notificationsEnabled == notificationsEnabled &&
      other.maintenanceReminders == maintenanceReminders &&
      other.fuelReminders == fuelReminders &&
      other.reminderDaysBefore == reminderDaysBefore;
  }

  @override
  int get hashCode {
    return currency.hashCode ^
      distanceUnit.hashCode ^
      fuelUnit.hashCode ^
      language.hashCode ^
      isDarkTheme.hashCode ^
      accentColor.hashCode ^
      notificationsEnabled.hashCode ^
      maintenanceReminders.hashCode ^
      fuelReminders.hashCode ^
      reminderDaysBefore.hashCode;
  }
}