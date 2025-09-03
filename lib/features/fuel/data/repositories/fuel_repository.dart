import 'package:logger/logger.dart';

import '../../../../core/services/database_interface.dart';
import '../../../../core/services/database_service.dart';
import '../models/fuel_record.dart';

/// Repository для работы с записями о заправках
/// 
/// Обеспечивает доступ к данным заправок в базе данных
class FuelRepository {
  final DatabaseInterface _databaseService;
  final Logger _logger = Logger();

  FuelRepository({DatabaseInterface? databaseService})
      : _databaseService = databaseService ?? DatabaseService();

  /// Получение всех записей о заправках
  /// 
  /// [vehicleId] ID автомобиля (необязательно)
  /// Возвращает список всех заправок или заправок конкретного автомобиля
  Future<List<FuelRecord>> getAllFuelRecords({int? vehicleId}) async {
    try {
      _logger.d('Получение записей о заправках для vehicleId: $vehicleId');
      
      final db = await _databaseService.database;
      
      String whereClause = '';
      List<dynamic> whereArgs = [];
      
      if (vehicleId != null) {
        whereClause = 'WHERE vehicle_id = ?';
        whereArgs = [vehicleId];
      }
      
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT * FROM fuel_records 
        $whereClause 
        ORDER BY date DESC, odometer DESC
      ''', whereArgs);

      final records = maps.map((map) => FuelRecord.fromMap(map)).toList();
      _logger.i('Получено ${records.length} записей о заправках');
      
      return records;
    } catch (e) {
      _logger.e('Ошибка получения записей о заправках: $e');
      rethrow;
    }
  }

  /// Получение записи о заправке по ID
  /// 
  /// [id] ID записи
  /// Возвращает запись или null если не найдена
  Future<FuelRecord?> getFuelRecordById(int id) async {
    try {
      _logger.d('Получение записи о заправке с ID: $id');
      
      final db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'fuel_records',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        final record = FuelRecord.fromMap(maps.first);
        _logger.i('Найдена запись о заправке: ${record.station}');
        return record;
      }
      
      _logger.w('Запись о заправке с ID $id не найдена');
      return null;
    } catch (e) {
      _logger.e('Ошибка получения записи о заправке: $e');
      rethrow;
    }
  }

  /// Добавление новой записи о заправке
  /// 
  /// [record] Данные записи
  /// Возвращает ID созданной записи
  Future<int> addFuelRecord(FuelRecord record) async {
    try {
      _logger.i('Добавление записи о заправке: ${record.station}');
      
      final db = await _databaseService.database;
      final now = DateTime.now();
      
      final recordWithTimestamps = record.copyWith(
        createdAt: now,
        updatedAt: now,
      );
      
      final id = await db.insert(
        'fuel_records',
        recordWithTimestamps.toMap()..remove('id'),
      );
      
      _logger.i('Запись о заправке добавлена с ID: $id');
      return id;
    } catch (e) {
      _logger.e('Ошибка добавления записи о заправке: $e');
      rethrow;
    }
  }

  /// Обновление записи о заправке
  /// 
  /// [record] Обновленные данные записи
  /// Возвращает количество обновленных записей
  Future<int> updateFuelRecord(FuelRecord record) async {
    try {
      if (record.id == null) {
        throw ArgumentError('ID записи не может быть null при обновлении');
      }
      
      _logger.i('Обновление записи о заправке ID: ${record.id}');
      
      final db = await _databaseService.database;
      final recordWithTimestamp = record.copyWith(updatedAt: DateTime.now());
      
      final count = await db.update(
        'fuel_records',
        recordWithTimestamp.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );
      
      _logger.i('Обновлено $count записей о заправке');
      return count;
    } catch (e) {
      _logger.e('Ошибка обновления записи о заправке: $e');
      rethrow;
    }
  }

  /// Удаление записи о заправке
  /// 
  /// [id] ID записи для удаления
  /// Возвращает количество удаленных записей
  Future<int> deleteFuelRecord(int id) async {
    try {
      _logger.i('Удаление записи о заправке ID: $id');
      
      final db = await _databaseService.database;
      final count = await db.delete(
        'fuel_records',
        where: 'id = ?',
        whereArgs: [id],
      );
      
      _logger.i('Удалено $count записей о заправке');
      return count;
    } catch (e) {
      _logger.e('Ошибка удаления записи о заправке: $e');
      rethrow;
    }
  }

  /// Получение записей о заправках за период
  /// 
  /// [vehicleId] ID автомобиля
  /// [startDate] Начальная дата
  /// [endDate] Конечная дата
  Future<List<FuelRecord>> getFuelRecordsByPeriod(
    int vehicleId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      _logger.d('Получение заправок за период: $startDate - $endDate');
      
      final db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT * FROM fuel_records 
        WHERE vehicle_id = ? AND date BETWEEN ? AND ?
        ORDER BY date DESC
      ''', [vehicleId, startDate.toIso8601String(), endDate.toIso8601String()]);

      final records = maps.map((map) => FuelRecord.fromMap(map)).toList();
      _logger.i('Найдено ${records.length} заправок за период');
      
      return records;
    } catch (e) {
      _logger.e('Ошибка получения заправок за период: $e');
      rethrow;
    }
  }

  /// Получение статистики по заправкам
  /// 
  /// [vehicleId] ID автомобиля (необязательно)
  Future<Map<String, dynamic>> getFuelStatistics({int? vehicleId}) async {
    try {
      _logger.d('Получение статистики заправок для vehicleId: $vehicleId');
      
      final db = await _databaseService.database;
      
      String whereClause = '';
      List<dynamic> whereArgs = [];
      
      if (vehicleId != null) {
        whereClause = 'WHERE vehicle_id = ?';
        whereArgs = [vehicleId];
      }
      
      // Общая статистика
      final List<Map<String, dynamic>> totalResult = await db.rawQuery('''
        SELECT 
          COUNT(*) as total_records,
          SUM(liters) as total_liters,
          SUM(total_cost) as total_cost
        FROM fuel_records
        $whereClause
      ''', whereArgs);
      
      // Средние значения
      final List<Map<String, dynamic>> averageResult = await db.rawQuery('''
        SELECT 
          AVG(price_per_liter) as avg_price,
          AVG(liters) as avg_liters
        FROM fuel_records
        $whereClause
      ''', whereArgs);
      
      return {
        'totalRecords': totalResult.first['total_records'] as int? ?? 0,
        'totalLiters': totalResult.first['total_liters'] as double? ?? 0.0,
        'totalCost': totalResult.first['total_cost'] as double? ?? 0.0,
        'averagePrice': averageResult.first['avg_price'] as double? ?? 0.0,
        'averageLiters': averageResult.first['avg_liters'] as double? ?? 0.0,
      };
    } catch (e) {
      _logger.e('Ошибка получения статистики заправок: $e');
      rethrow;
    }
  }

  /// Импорт записей о заправках из списка
  /// 
  /// [records] Список записей для импорта
  /// Возвращает количество импортированных записей
  Future<int> importFuelRecords(List<FuelRecord> records) async {
    try {
      _logger.i('Импорт ${records.length} записей о заправках');
      
      int importedCount = 0;
      
      for (final record in records) {
        try {
          await addFuelRecord(record);
          importedCount++;
        } catch (e) {
          _logger.e('Ошибка импорта записи о заправке: $e');
        }
      }
      
      _logger.i('Импортировано $importedCount записей о заправках из ${records.length}');
      return importedCount;
    } catch (e) {
      _logger.e('Ошибка импорта записей о заправках: $e');
      rethrow;
    }
  }

  /// Получение последней заправки для автомобиля
  /// 
  /// [vehicleId] ID автомобиля
  Future<FuelRecord?> getLastFuelRecord(int vehicleId) async {
    try {
      _logger.d('Получение последней заправки для vehicleId: $vehicleId');
      
      final db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT * FROM fuel_records 
        WHERE vehicle_id = ? 
        ORDER BY date DESC, odometer DESC 
        LIMIT 1
      ''', [vehicleId]);

      if (maps.isNotEmpty) {
        final record = FuelRecord.fromMap(maps.first);
        _logger.i('Найдена последняя заправка: ${record.formattedDate}');
        return record;
      }
      
      return null;
    } catch (e) {
      _logger.e('Ошибка получения последней заправки: $e');
      rethrow;
    }
  }

  /// Получение уникальных АЗС
  Future<List<String>> getUniqueStations() async {
    try {
      final db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT DISTINCT station FROM fuel_records 
        WHERE station IS NOT NULL AND station != ''
        ORDER BY station
      ''');

      final stations = maps
          .map((map) => map['station'] as String)
          .toList();
      
      _logger.i('Найдено ${stations.length} уникальных АЗС');
      return stations;
    } catch (e) {
      _logger.e('Ошибка получения списка АЗС: $e');
      rethrow;
    }
  }

  /// Получение уникальных типов топлива
  Future<List<String>> getUniqueFuelTypes() async {
    try {
      final db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT DISTINCT fuel_type FROM fuel_records 
        WHERE fuel_type IS NOT NULL AND fuel_type != ''
        ORDER BY fuel_type
      ''');

      final fuelTypes = maps
          .map((map) => map['fuel_type'] as String)
          .toList();
      
      _logger.i('Найдено ${fuelTypes.length} типов топлива');
      return fuelTypes;
    } catch (e) {
      _logger.e('Ошибка получения типов топлива: $e');
      rethrow;
    }
  }
}