import 'package:logger/logger.dart';

import '../../../../core/services/database_interface.dart';
import '../models/maintenance_record.dart';

/// Репозиторий для работы с записями техобслуживания
/// 
/// Обеспечивает CRUD операции для MaintenanceRecord
class MaintenanceRepository {
  final DatabaseInterface _databaseService;
  final Logger _logger = Logger();

  MaintenanceRepository(this._databaseService);

  /// Получить все записи техобслуживания для автомобиля
  /// 
  /// [vehicleId] ID автомобиля
  /// Возвращает список записей, отсортированных по дате (новые первыми)
  Future<List<MaintenanceRecord>> getMaintenanceRecords(int vehicleId) async {
    try {
      _logger.d('Получение записей техобслуживания для автомобиля $vehicleId');
      
      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'maintenance_records',
        where: 'vehicle_id = ?',
        whereArgs: [vehicleId],
        orderBy: 'service_date DESC',
      );

      return maps.map((map) => MaintenanceRecord.fromMap(map)).toList();
    } catch (e) {
      _logger.e('Ошибка получения записей техобслуживания: $e');
      throw Exception('Не удалось загрузить записи техобслуживания');
    }
  }

  /// Получить все записи техобслуживания
  /// 
  /// Возвращает список всех записей
  Future<List<MaintenanceRecord>> getAllMaintenanceRecords() async {
    try {
      _logger.d('Получение всех записей техобслуживания');
      
      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'maintenance_records',
        orderBy: 'service_date DESC',
      );

      return maps.map((map) => MaintenanceRecord.fromMap(map)).toList();
    } catch (e) {
      _logger.e('Ошибка получения всех записей техобслуживания: $e');
      throw Exception('Не удалось загрузить записи техобслуживания');
    }
  }

  /// Получить запись техобслуживания по ID
  /// 
  /// [id] Уникальный идентификатор записи
  /// Возвращает запись или null, если не найдена
  Future<MaintenanceRecord?> getMaintenanceRecord(int id) async {
    try {
      _logger.d('Получение записи техобслуживания с ID: $id');
      
      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'maintenance_records',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return MaintenanceRecord.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      _logger.e('Ошибка получения записи техобслуживания: $e');
      throw Exception('Не удалось получить запись техобслуживания');
    }
  }

  /// Добавить новую запись техобслуживания
  /// 
  /// [record] Запись для добавления
  /// Возвращает ID созданной записи
  Future<int> addMaintenanceRecord(MaintenanceRecord record) async {
    try {
      _logger.d('Добавление записи техобслуживания: ${record.serviceType}');
      
      if (!record.isValid) {
        throw Exception('Некорректные данные записи техобслуживания');
      }

      final id = await _databaseService.insert(
        'maintenance_records',
        record.toMap(),
      );

      _logger.i('Запись техобслуживания добавлена с ID: $id');
      return id;
    } catch (e) {
      _logger.e('Ошибка добавления записи техобслуживания: $e');
      throw Exception('Не удалось добавить запись техобслуживания');
    }
  }

  /// Обновить запись техобслуживания
  /// 
  /// [record] Обновленная запись
  /// Возвращает количество обновленных записей
  Future<int> updateMaintenanceRecord(MaintenanceRecord record) async {
    try {
      _logger.d('Обновление записи техобслуживания ID: ${record.id}');
      
      if (record.id == null) {
        throw Exception('ID записи не может быть null при обновлении');
      }

      if (!record.isValid) {
        throw Exception('Некорректные данные записи техобслуживания');
      }

      final count = await _databaseService.update(
        'maintenance_records',
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );

      _logger.i('Обновлено записей техобслуживания: $count');
      return count;
    } catch (e) {
      _logger.e('Ошибка обновления записи техобслуживания: $e');
      throw Exception('Не удалось обновить запись техобслуживания');
    }
  }

  /// Удалить запись техобслуживания
  /// 
  /// [id] ID записи для удаления
  /// Возвращает количество удаленных записей
  Future<int> deleteMaintenanceRecord(int id) async {
    try {
      _logger.d('Удаление записи техобслуживания ID: $id');
      
      final count = await _databaseService.delete(
        'maintenance_records',
        where: 'id = ?',
        whereArgs: [id],
      );

      _logger.i('Удалено записей техобслуживания: $count');
      return count;
    } catch (e) {
      _logger.e('Ошибка удаления записи техобслуживания: $e');
      throw Exception('Не удалось удалить запись техобслуживания');
    }
  }

  /// Получить записи по типу обслуживания
  /// 
  /// [vehicleId] ID автомобиля
  /// [serviceType] Тип обслуживания
  Future<List<MaintenanceRecord>> getRecordsByServiceType(
    int vehicleId,
    String serviceType,
  ) async {
    try {
      _logger.d('Получение записей по типу: $serviceType для автомобиля $vehicleId');
      
      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'maintenance_records',
        where: 'vehicle_id = ? AND service_type = ?',
        whereArgs: [vehicleId, serviceType],
        orderBy: 'service_date DESC',
      );

      return maps.map((map) => MaintenanceRecord.fromMap(map)).toList();
    } catch (e) {
      _logger.e('Ошибка получения записей по типу обслуживания: $e');
      throw Exception('Не удалось получить записи техобслуживания');
    }
  }

  /// Получить общую стоимость техобслуживания для автомобиля
  /// 
  /// [vehicleId] ID автомобиля
  /// [startDate] Начальная дата (необязательно)
  /// [endDate] Конечная дата (необязательно)
  Future<double> getTotalMaintenanceCost(
    int vehicleId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      _logger.d('Расчет общей стоимости техобслуживания для автомобиля $vehicleId');
      
      String whereClause = 'vehicle_id = ?';
      List<dynamic> whereArgs = [vehicleId];

      if (startDate != null) {
        whereClause += ' AND service_date >= ?';
        whereArgs.add(startDate.toIso8601String());
      }

      if (endDate != null) {
        whereClause += ' AND service_date <= ?';
        whereArgs.add(endDate.toIso8601String());
      }

      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'maintenance_records',
        where: whereClause,
        whereArgs: whereArgs,
      );

      double totalCost = 0.0;
      for (final map in maps) {
        totalCost += (map['cost'] as num?)?.toDouble() ?? 0.0;
      }

      return totalCost;
    } catch (e) {
      _logger.e('Ошибка расчета общей стоимости: $e');
      throw Exception('Не удалось рассчитать общую стоимость');
    }
  }

  /// Получение последней записи обслуживания для автомобиля
  /// 
  /// [vehicleId] ID автомобиля
  /// Возвращает последнюю запись обслуживания или null
  Future<MaintenanceRecord?> getLastMaintenanceRecord(int vehicleId) async {
    try {
      _logger.d('Получение последней записи обслуживания для автомобиля ID: $vehicleId');
      
      final db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT * FROM maintenance_records 
        WHERE vehicle_id = ? 
        ORDER BY service_date DESC 
        LIMIT 1
      ''', [vehicleId]);

      if (maps.isNotEmpty) {
        final record = MaintenanceRecord.fromMap(maps.first);
        _logger.d('Найдена последняя запись обслуживания: ${record.serviceType}');
        return record;
      }
      
      _logger.d('Записи обслуживания для автомобиля ID $vehicleId не найдены');
      return null;
    } catch (e) {
      _logger.e('Ошибка получения последней записи обслуживания: $e');
      throw Exception('Не удалось получить последнюю запись обслуживания');
    }
  }

  /// Импорт записей о техобслуживании из списка
  /// 
  /// [records] Список записей для импорта
  /// Возвращает количество импортированных записей
  Future<int> importMaintenanceRecords(List<MaintenanceRecord> records) async {
    try {
      _logger.i('Импорт ${records.length} записей о техобслуживании');
      
      int importedCount = 0;
      
      for (final record in records) {
        try {
          await addMaintenanceRecord(record);
          importedCount++;
        } catch (e) {
          _logger.e('Ошибка импорта записи о техобслуживании: $e');
        }
      }
      
      _logger.i('Импортировано $importedCount записей о техобслуживании из ${records.length}');
      return importedCount;
    } catch (e) {
      _logger.e('Ошибка импорта записей о техобслуживании: $e');
      rethrow;
    }
  }

  /// Получить последнюю запись обслуживания определенного типа
  /// 
  /// [vehicleId] ID автомобиля
  /// [serviceType] Тип обслуживания
  Future<MaintenanceRecord?> getLastServiceRecord(
    int vehicleId,
    String serviceType,
  ) async {
    try {
      _logger.d('Получение последней записи типа $serviceType для автомобиля $vehicleId');
      
      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'maintenance_records',
        where: 'vehicle_id = ? AND service_type = ?',
        whereArgs: [vehicleId, serviceType],
        orderBy: 'service_date DESC',
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return MaintenanceRecord.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      _logger.e('Ошибка получения последней записи обслуживания: $e');
      throw Exception('Не удалось получить последнюю запись обслуживания');
    }
  }

  /// Получить записи техобслуживания за период
  /// 
  /// [vehicleId] ID автомобиля
  /// [startDate] Начальная дата
  /// [endDate] Конечная дата
  Future<List<MaintenanceRecord>> getMaintenanceRecordsByPeriod(
    int vehicleId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      _logger.d('Получение записей техобслуживания за период для автомобиля $vehicleId');
      
      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'maintenance_records',
        where: 'vehicle_id = ? AND service_date >= ? AND service_date <= ?',
        whereArgs: [
          vehicleId,
          startDate.toIso8601String(),
          endDate.toIso8601String()
        ],
        orderBy: 'service_date DESC',
      );

      return maps.map((map) => MaintenanceRecord.fromMap(map)).toList();
    } catch (e) {
      _logger.e('Ошибка получения записей техобслуживания за период: $e');
      throw Exception('Не удалось получить записи техобслуживания за период');
    }
  }

  /// Получить статистику техобслуживания
  /// 
  /// [vehicleId] ID автомобиля
  Future<Map<String, dynamic>> getMaintenanceStatistics({
    required int vehicleId,
  }) async {
    try {
      _logger.d('Получение статистики техобслуживания для автомобиля $vehicleId');
      
      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'maintenance_records',
        where: 'vehicle_id = ?',
        whereArgs: [vehicleId],
      );

      double totalCost = 0.0;
      for (final map in maps) {
        totalCost += (map['cost'] as num?)?.toDouble() ?? 0.0;
      }

      final averageCost = maps.isNotEmpty ? totalCost / maps.length : 0.0;

      return {
        'totalRecords': maps.length,
        'totalCost': totalCost,
        'averageCost': averageCost,
      };
    } catch (e) {
      _logger.e('Ошибка получения статистики техобслуживания: $e');
      throw Exception('Не удалось получить статистику техобслуживания');
    }
  }
}