import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../data/models/app_settings.dart';
import '../../data/services/settings_service.dart';

/// Провайдер для управления состоянием настроек
/// 
/// Предоставляет методы для работы с настройками приложения
/// и управляет состоянием загрузки и ошибок
class SettingsProvider extends ChangeNotifier {
  final SettingsService _settingsService;
  final Logger _logger = Logger();

  // Состояние данных
  AppSettings _settings = const AppSettings();
  
  // Состояние загрузки
  bool _isLoading = false;
  bool _isSaving = false;
  
  // Состояние ошибок
  String? _errorMessage;

  SettingsProvider({SettingsService? settingsService})
      : _settingsService = settingsService ?? SettingsService.instance {
    // Автоматическая загрузка настроек при инициализации
    loadSettings();
  }

  // === ГЕТТЕРЫ ===
  
  /// Получение текущих настроек
  AppSettings get settings => _settings;
  
  /// Проверка состояния загрузки
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  
  /// Получение сообщения об ошибке
  String? get errorMessage => _errorMessage;
  
  /// Проверка наличия ошибки
  bool get hasError => _errorMessage != null;

  // Быстрый доступ к часто используемым настройкам
  String get currency => _settings.currency;
  String get currencySymbol => _settings.currencySymbol;
  String get distanceUnit => _settings.distanceUnit;
  String get distanceUnitName => _settings.distanceUnitName;
  String get fuelUnit => _settings.fuelUnit;
  String get fuelUnitName => _settings.fuelUnitName;
  String get language => _settings.language;
  bool get isDarkTheme => _settings.isDarkTheme;
  bool get notificationsEnabled => _settings.notificationsEnabled;
  bool get maintenanceReminders => _settings.maintenanceReminders;
  bool get confirmDeleteActions => _settings.confirmDeleteActions;

  // === ОСНОВНЫЕ МЕТОДЫ ===

  /// Загрузка настроек из хранилища
  Future<void> loadSettings() async {
    try {
      _logger.i('Загрузка настроек приложения');
      _setLoading(true);
      _clearError();

      _settings = await _settingsService.loadSettings();
      
      _logger.i('Настройки загружены: ${_settings.language}, ${_settings.currency}');
    } catch (e) {
      _logger.e('Ошибка загрузки настроек: $e');
      _setError('Не удалось загрузить настройки');
    } finally {
      _setLoading(false);
    }
  }

  /// Сохранение настроек
  Future<bool> saveSettings(AppSettings newSettings) async {
    try {
      _logger.i('Сохранение настроек приложения');
      _setSaving(true);
      _clearError();

      if (!newSettings.isValid) {
        _setError('Настройки содержат некорректные значения');
        return false;
      }

      final success = await _settingsService.saveSettings(newSettings);
      
      if (success) {
        final oldSettings = _settings;
        _settings = newSettings;
        
        // Уведомляем об изменениях только после успешного сохранения
        notifyListeners();
        
        _logger.i('Настройки сохранены успешно');
        
        // Проверяем критические изменения
        _checkCriticalChanges(oldSettings, newSettings);
        
        return true;
      } else {
        _setError('Не удалось сохранить настройки');
        return false;
      }
    } catch (e) {
      _logger.e('Ошибка сохранения настроек: $e');
      _setError('Ошибка при сохранении настроек: ${e.toString()}');
      return false;
    } finally {
      _setSaving(false);
    }
  }

  /// Обновление конкретной настройки
  Future<bool> updateSetting<T>(T Function(AppSettings) getter, T newValue) async {
    try {
      AppSettings newSettings;
      
      // Определяем какую настройку обновляем и создаем новый объект
      if (getter(_settings) == _settings.currency && newValue is String) {
        newSettings = _settings.copyWith(currency: newValue);
      } else if (getter(_settings) == _settings.distanceUnit && newValue is String) {
        newSettings = _settings.copyWith(distanceUnit: newValue);
      } else if (getter(_settings) == _settings.fuelUnit && newValue is String) {
        newSettings = _settings.copyWith(fuelUnit: newValue);
      } else if (getter(_settings) == _settings.language && newValue is String) {
        newSettings = _settings.copyWith(language: newValue);
      } else if (getter(_settings) == _settings.isDarkTheme && newValue is bool) {
        newSettings = _settings.copyWith(isDarkTheme: newValue);
      } else if (getter(_settings) == _settings.notificationsEnabled && newValue is bool) {
        newSettings = _settings.copyWith(notificationsEnabled: newValue);
      } else if (getter(_settings) == _settings.maintenanceReminders && newValue is bool) {
        newSettings = _settings.copyWith(maintenanceReminders: newValue);
      } else if (getter(_settings) == _settings.fuelReminders && newValue is bool) {
        newSettings = _settings.copyWith(fuelReminders: newValue);
      } else if (getter(_settings) == _settings.confirmDeleteActions && newValue is bool) {
        newSettings = _settings.copyWith(confirmDeleteActions: newValue);
      } else {
        _logger.w('Неизвестная настройка для обновления');
        return false;
      }
      
      return await saveSettings(newSettings);
    } catch (e) {
      _logger.e('Ошибка обновления настройки: $e');
      return false;
    }
  }

  /// Методы для обновления конкретных настроек
  Future<bool> setCurrency(String currency) async {
    return await saveSettings(_settings.copyWith(currency: currency));
  }

  Future<bool> setDistanceUnit(String unit) async {
    return await saveSettings(_settings.copyWith(distanceUnit: unit));
  }

  Future<bool> setFuelUnit(String unit) async {
    return await saveSettings(_settings.copyWith(fuelUnit: unit));
  }

  Future<bool> setLanguage(String language) async {
    return await saveSettings(_settings.copyWith(language: language));
  }

  Future<bool> setDarkTheme(bool enabled) async {
    return await saveSettings(_settings.copyWith(isDarkTheme: enabled));
  }

  Future<bool> setNotifications(bool enabled) async {
    return await saveSettings(_settings.copyWith(notificationsEnabled: enabled));
  }

  Future<bool> setMaintenanceReminders(bool enabled) async {
    return await saveSettings(_settings.copyWith(maintenanceReminders: enabled));
  }

  Future<bool> setFuelReminders(bool enabled) async {
    return await saveSettings(_settings.copyWith(fuelReminders: enabled));
  }

  Future<bool> setReminderDaysBefore(int days) async {
    return await saveSettings(_settings.copyWith(reminderDaysBefore: days));
  }

  Future<bool> setConfirmDeleteActions(bool enabled) async {
    return await saveSettings(_settings.copyWith(confirmDeleteActions: enabled));
  }

  /// Сброс настроек к значениям по умолчанию
  Future<bool> resetToDefaults() async {
    try {
      _logger.i('Сброс настроек к значениям по умолчанию');
      _setSaving(true);
      _clearError();

      final success = await _settingsService.resetSettings();
      
      if (success) {
        _settings = const AppSettings();
        notifyListeners();
        _logger.i('Настройки сброшены к значениям по умолчанию');
        return true;
      } else {
        _setError('Не удалось сбросить настройки');
        return false;
      }
    } catch (e) {
      _logger.e('Ошибка сброса настроек: $e');
      _setError('Ошибка при сбросе настроек: ${e.toString()}');
      return false;
    } finally {
      _setSaving(false);
    }
  }

  /// Экспорт настроек
  Future<String?> exportSettings() async {
    try {
      _logger.i('Экспорт настроек');
      return await _settingsService.exportSettings();
    } catch (e) {
      _logger.e('Ошибка экспорта настроек: $e');
      _setError('Не удалось экспортировать настройки');
      return null;
    }
  }

  /// Импорт настроек
  Future<bool> importSettings(String settingsJson) async {
    try {
      _logger.i('Импорт настроек');
      _setSaving(true);
      _clearError();

      final success = await _settingsService.importSettings(settingsJson);
      
      if (success) {
        // Перезагружаем настройки после успешного импорта
        await loadSettings();
        _logger.i('Настройки импортированы успешно');
        return true;
      } else {
        _setError('Не удалось импортировать настройки');
        return false;
      }
    } catch (e) {
      _logger.e('Ошибка импорта настроек: $e');
      _setError('Ошибка при импорте настроек: ${e.toString()}');
      return false;
    } finally {
      _setSaving(false);
    }
  }

  /// Получение диагностической информации
  Future<Map<String, dynamic>> getDiagnosticInfo() async {
    try {
      return await _settingsService.getDiagnosticInfo();
    } catch (e) {
      _logger.e('Ошибка получения диагностической информации: $e');
      return {'error': e.toString()};
    }
  }

  /// Обновление настроек
  Future<void> refresh() async {
    await loadSettings();
  }

  // === ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ===

  /// Проверка критических изменений настроек
  void _checkCriticalChanges(AppSettings old, AppSettings newSettings) {
    if (old.language != newSettings.language) {
      _logger.i('Изменен язык приложения: ${old.language} -> ${newSettings.language}');
      // Здесь можно добавить логику для перезагрузки локализации
    }
    
    if (old.isDarkTheme != newSettings.isDarkTheme) {
      _logger.i('Изменена тема приложения: ${old.isDarkTheme} -> ${newSettings.isDarkTheme}');
      // Здесь можно добавить логику для смены темы
    }
    
    if (old.currency != newSettings.currency) {
      _logger.i('Изменена валюта: ${old.currency} -> ${newSettings.currency}');
      // Здесь можно добавить логику для пересчета сумм
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setSaving(bool saving) {
    _isSaving = saving;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _logger.d('SettingsProvider disposed');
    super.dispose();
  }
}