import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

import '../models/app_settings.dart';

/// Сервис для работы с настройками приложения
/// 
/// Обеспечивает сохранение и загрузку настроек из SharedPreferences
class SettingsService {
  static const String _settingsKey = 'app_settings';
  
  final Logger _logger = Logger();
  SharedPreferences? _prefs;

  static SettingsService? _instance;
  
  /// Singleton pattern
  static SettingsService get instance {
    _instance ??= SettingsService._();
    return _instance!;
  }

  SettingsService._();

  /// Инициализация сервиса
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _logger.i('SettingsService инициализирован');
    } catch (e) {
      _logger.e('Ошибка инициализации SettingsService: $e');
      rethrow;
    }
  }

  /// Загрузка настроек
  Future<AppSettings> loadSettings() async {
    try {
      await _ensureInitialized();
      
      final settingsJson = _prefs!.getString(_settingsKey);
      
      if (settingsJson != null) {
        final settingsMap = jsonDecode(settingsJson) as Map<String, dynamic>;
        final settings = AppSettings.fromMap(settingsMap);
        _logger.i('Настройки загружены: ${settings.language}, ${settings.currency}');
        return settings;
      } else {
        _logger.i('Настройки не найдены, используются значения по умолчанию');
        return const AppSettings();
      }
    } catch (e) {
      _logger.e('Ошибка загрузки настроек: $e');
      return const AppSettings();
    }
  }

  /// Сохранение настроек
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      await _ensureInitialized();
      
      if (!settings.isValid) {
        _logger.w('Попытка сохранить невалидные настройки');
        return false;
      }
      
      final settingsJson = jsonEncode(settings.toMap());
      final success = await _prefs!.setString(_settingsKey, settingsJson);
      
      if (success) {
        _logger.i('Настройки сохранены успешно');
      } else {
        _logger.w('Не удалось сохранить настройки');
      }
      
      return success;
    } catch (e) {
      _logger.e('Ошибка сохранения настроек: $e');
      return false;
    }
  }

  /// Сброс настроек к значениям по умолчанию
  Future<bool> resetSettings() async {
    try {
      await _ensureInitialized();
      
      final success = await _prefs!.remove(_settingsKey);
      
      if (success) {
        _logger.i('Настройки сброшены к значениям по умолчанию');
      } else {
        _logger.w('Не удалось сбросить настройки');
      }
      
      return success;
    } catch (e) {
      _logger.e('Ошибка сброса настроек: $e');
      return false;
    }
  }

  /// Получение конкретной настройки
  Future<T?> getSetting<T>(String key) async {
    try {
      await _ensureInitialized();
      
      if (T == String) {
        return _prefs!.getString(key) as T?;
      } else if (T == bool) {
        return _prefs!.getBool(key) as T?;
      } else if (T == int) {
        return _prefs!.getInt(key) as T?;
      } else if (T == double) {
        return _prefs!.getDouble(key) as T?;
      } else {
        _logger.w('Неподдерживаемый тип настройки: $T');
        return null;
      }
    } catch (e) {
      _logger.e('Ошибка получения настройки $key: $e');
      return null;
    }
  }

  /// Установка конкретной настройки
  Future<bool> setSetting<T>(String key, T value) async {
    try {
      await _ensureInitialized();
      
      bool success = false;
      
      if (value is String) {
        success = await _prefs!.setString(key, value);
      } else if (value is bool) {
        success = await _prefs!.setBool(key, value);
      } else if (value is int) {
        success = await _prefs!.setInt(key, value);
      } else if (value is double) {
        success = await _prefs!.setDouble(key, value);
      } else {
        _logger.w('Неподдерживаемый тип значения: ${value.runtimeType}');
        return false;
      }
      
      if (success) {
        _logger.d('Настройка $key сохранена: $value');
      } else {
        _logger.w('Не удалось сохранить настройку $key');
      }
      
      return success;
    } catch (e) {
      _logger.e('Ошибка установки настройки $key: $e');
      return false;
    }
  }

  /// Проверка существования настройки
  Future<bool> hasSetting(String key) async {
    try {
      await _ensureInitialized();
      return _prefs!.containsKey(key);
    } catch (e) {
      _logger.e('Ошибка проверки настройки $key: $e');
      return false;
    }
  }

  /// Получение всех ключей настроек
  Future<Set<String>> getAllKeys() async {
    try {
      await _ensureInitialized();
      return _prefs!.getKeys();
    } catch (e) {
      _logger.e('Ошибка получения ключей настроек: $e');
      return {};
    }
  }

  /// Экспорт настроек в JSON
  Future<String?> exportSettings() async {
    try {
      final settings = await loadSettings();
      return jsonEncode(settings.toMap());
    } catch (e) {
      _logger.e('Ошибка экспорта настроек: $e');
      return null;
    }
  }

  /// Импорт настроек из JSON
  Future<bool> importSettings(String settingsJson) async {
    try {
      final settingsMap = jsonDecode(settingsJson) as Map<String, dynamic>;
      final settings = AppSettings.fromMap(settingsMap);
      
      if (settings.isValid) {
        return await saveSettings(settings);
      } else {
        _logger.w('Импортируемые настройки невалидны');
        return false;
      }
    } catch (e) {
      _logger.e('Ошибка импорта настроек: $e');
      return false;
    }
  }

  /// Очистка всех настроек
  Future<bool> clearAllSettings() async {
    try {
      await _ensureInitialized();
      final success = await _prefs!.clear();
      
      if (success) {
        _logger.i('Все настройки очищены');
      } else {
        _logger.w('Не удалось очистить настройки');
      }
      
      return success;
    } catch (e) {
      _logger.e('Ошибка очистки настроек: $e');
      return false;
    }
  }

  /// Получение размера данных настроек
  Future<int> getSettingsSize() async {
    try {
      final settingsJson = await exportSettings();
      if (settingsJson != null) {
        return settingsJson.length;
      }
      return 0;
    } catch (e) {
      _logger.e('Ошибка получения размера настроек: $e');
      return 0;
    }
  }

  /// Проверка инициализации
  Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await initialize();
    }
  }

  /// Диагностическая информация
  Future<Map<String, dynamic>> getDiagnosticInfo() async {
    try {
      await _ensureInitialized();
      
      final keys = await getAllKeys();
      final settingsSize = await getSettingsSize();
      
      return {
        'initialized': _prefs != null,
        'total_keys': keys.length,
        'settings_size_bytes': settingsSize,
        'has_main_settings': await hasSetting(_settingsKey),
        'keys': keys.toList(),
      };
    } catch (e) {
      _logger.e('Ошибка получения диагностической информации: $e');
      return {
        'initialized': false,
        'error': e.toString(),
      };
    }
  }
}