import 'dart:async';
import 'package:logger/logger.dart';

/// Сервис кэширования данных
/// 
/// Обеспечивает быстрый доступ к часто используемым данным
/// и уменьшает количество обращений к базе данных
class CacheService {
  static final CacheService _instance = CacheService._internal();
  final Logger _logger = Logger();
  
  /// Кэш данных с временными метками
  final Map<String, CacheEntry> _cache = {};
  
  /// Время жизни кэша по умолчанию (5 минут)
  static const Duration defaultTtl = Duration(minutes: 5);
  
  /// Максимальный размер кэша
  static const int maxCacheSize = 100;
  
  CacheService._internal();
  
  /// Получение единственного экземпляра сервиса
  static CacheService get instance => _instance;
  
  /// Добавление данных в кэш
  /// 
  /// [key] Ключ для кэша
  /// [data] Данные для кэширования
  /// [ttl] Время жизни кэша (по умолчанию 5 минут)
  void put<T>(String key, T data, {Duration? ttl}) {
    try {
      // Проверяем размер кэша и очищаем старые записи при необходимости
      _cleanupIfNeeded();
      
      final expiresAt = DateTime.now().add(ttl ?? defaultTtl);
      _cache[key] = CacheEntry<T>(data, expiresAt);
      
      _logger.d('Данные добавлены в кэш: $key (TTL: ${ttl ?? defaultTtl})');
    } catch (e) {
      _logger.e('Ошибка добавления в кэш: $e');
    }
  }
  
  /// Получение данных из кэша
  /// 
  /// [key] Ключ для поиска в кэше
  /// Возвращает данные или null, если они не найдены или устарели
  T? get<T>(String key) {
    try {
      final entry = _cache[key];
      if (entry == null) {
        _logger.d('Данные не найдены в кэше: $key');
        return null;
      }
      
      // Проверяем, не устарели ли данные
      if (entry.isExpired) {
        _cache.remove(key);
        _logger.d('Данные устарели и удалены из кэша: $key');
        return null;
      }
      
      _logger.d('Данные получены из кэша: $key');
      return entry.data as T;
    } catch (e) {
      _logger.e('Ошибка получения из кэша: $e');
      return null;
    }
  }
  
  /// Проверка наличия данных в кэше
  /// 
  /// [key] Ключ для проверки
  /// Возвращает true, если данные есть и не устарели
  bool has(String key) {
    final entry = _cache[key];
    if (entry == null) return false;
    
    if (entry.isExpired) {
      _cache.remove(key);
      return false;
    }
    
    return true;
  }
  
  /// Удаление данных из кэша
  /// 
  /// [key] Ключ для удаления
  void remove(String key) {
    _cache.remove(key);
    _logger.d('Данные удалены из кэша: $key');
  }
  
  /// Очистка всего кэша
  void clear() {
    _cache.clear();
    _logger.i('Кэш полностью очищен');
  }
  
  /// Очистка устаревших данных
  void cleanupExpired() {
    final expiredKeys = <String>[];
    
    for (final entry in _cache.entries) {
      if (entry.value.isExpired) {
        expiredKeys.add(entry.key);
      }
    }
    
    for (final key in expiredKeys) {
      _cache.remove(key);
    }
    
    if (expiredKeys.isNotEmpty) {
      _logger.i('Удалено ${expiredKeys.length} устаревших записей из кэша');
    }
  }
  
  /// Получение размера кэша
  int get size => _cache.length;
  
  /// Получение статистики кэша
  CacheStatistics get statistics {
    final now = DateTime.now();
    int validEntries = 0;
    int expiredEntries = 0;
    
    for (final entry in _cache.values) {
      if (entry.expiresAt.isAfter(now)) {
        validEntries++;
      } else {
        expiredEntries++;
      }
    }
    
    return CacheStatistics(
      totalEntries: _cache.length,
      validEntries: validEntries,
      expiredEntries: expiredEntries,
    );
  }
  
  /// Очистка кэша при превышении максимального размера
  void _cleanupIfNeeded() {
    if (_cache.length >= maxCacheSize) {
      // Удаляем устаревшие записи
      cleanupExpired();
      
      // Если кэш всё ещё переполнен, удаляем самые старые записи
      if (_cache.length >= maxCacheSize) {
        final sortedEntries = _cache.entries.toList()
          ..sort((a, b) => a.value.createdAt.compareTo(b.value.createdAt));
        
        final toRemove = _cache.length - maxCacheSize ~/ 2;
        for (int i = 0; i < toRemove; i++) {
          _cache.remove(sortedEntries[i].key);
        }
        
        _logger.i('Удалено $toRemove старых записей из переполненного кэша');
      }
    }
  }
  
  /// Создание ключа для списка данных
  static String createListKey(String prefix, {Map<String, dynamic>? params}) {
    if (params == null || params.isEmpty) {
      return '${prefix}_list';
    }
    
    final sortedParams = params.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    
    final paramString = sortedParams
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    
    return '${prefix}_list_$paramString';
  }
  
  /// Создание ключа для единичного объекта
  static String createItemKey(String prefix, dynamic id) {
    return '${prefix}_item_$id';
  }
}

/// Запись кэша
class CacheEntry<T> {
  final T data;
  final DateTime expiresAt;
  final DateTime createdAt;
  
  CacheEntry(this.data, this.expiresAt) : createdAt = DateTime.now();
  
  /// Проверка, устарела ли запись
  bool get isExpired => DateTime.now().isAfter(expiresAt);
  
  /// Время до истечения срока действия
  Duration get timeToExpire => expiresAt.difference(DateTime.now());
}

/// Статистика кэша
class CacheStatistics {
  final int totalEntries;
  final int validEntries;
  final int expiredEntries;
  
  const CacheStatistics({
    required this.totalEntries,
    required this.validEntries,
    required this.expiredEntries,
  });
  
  /// Коэффициент попаданий в кэш
  double get hitRatio => totalEntries > 0 ? validEntries / totalEntries : 0.0;
  
  @override
  String toString() {
    return 'CacheStatistics{total: $totalEntries, valid: $validEntries, expired: $expiredEntries, hitRatio: ${(hitRatio * 100).toStringAsFixed(1)}%}';
  }
}