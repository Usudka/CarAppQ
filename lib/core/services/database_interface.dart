import 'package:sqflite/sqflite.dart';

/// Интерфейс для работы с базой данных
/// 
/// Позволяет использовать разные реализации базы данных (реальную и тестовую)
abstract class DatabaseInterface {
  /// Получить подключение к базе данных
  Future<Database> get database;

  /// Выполнить запрос SELECT
  Future<List<Map<String, dynamic>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
  });

  /// Вставить запись
  Future<int> insert(String table, Map<String, dynamic> values);

  /// Обновить запись
  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    String? where,
    List<dynamic>? whereArgs,
  });

  /// Удалить запись
  Future<int> delete(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
  });

  /// Закрыть подключение к базе данных
  Future<void> close();

  /// Очистить все данные (для тестирования)
  Future<void> clearAllData();
}