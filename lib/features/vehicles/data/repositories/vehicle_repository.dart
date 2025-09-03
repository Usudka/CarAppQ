import 'package:sqflite/sqflite.dart';
import 'package:logger/logger.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/database_interface.dart';
import '../../../../core/services/database_service.dart';
import '../models/vehicle.dart';

/// Репозиторий для работы с данными автомобилей
/// 
/// Предоставляет методы для CRUD операций с автомобилями
/// в локальной базе данных SQLite
class VehicleRepository {
  final DatabaseInterface _databaseService;
  final Logger _logger = Logger();

  VehicleRepository({DatabaseInterface? databaseService})
      : _databaseService = databaseService ?? DatabaseService();

  /// Получение всех автомобилей пользователя
  /// 
  /// Возвращает список всех сохраненных автомобилей
  /// отсортированный по дате создания (новые первыми)
  Future<List<Vehicle>> getAllVehicles() async {
    try {
      _logger.d('Получение всех автомобилей из базы данных');
      
      final Database db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.query(
        AppConstants.vehiclesTable,
        orderBy: 'created_at DESC',
      );

      final vehicles = maps.map((map) => Vehicle.fromMap(map)).toList();
      
      _logger.i('Получено ${vehicles.length} автомобилей');
      return vehicles;
    } catch (e) {
      _logger.e('Ошибка получения автомобилей: $e');
      rethrow;
    }
  }

  /// Получение автомобиля по ID
  /// 
  /// [id] Идентификатор автомобиля
  /// Возвращает автомобиль или null если не найден
  Future<Vehicle?> getVehicleById(int id) async {
    try {
      _logger.d('Получение автомобиля с ID: $id');
      
      final Database db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.query(
        AppConstants.vehiclesTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isEmpty) {
        _logger.w('Автомобиль с ID $id не найден');
        return null;
      }

      final vehicle = Vehicle.fromMap(maps.first);
      _logger.d('Автомобиль найден: ${vehicle.fullName}');
      return vehicle;
    } catch (e) {
      _logger.e('Ошибка получения автомобиля по ID $id: $e');
      rethrow;
    }
  }

  /// Добавление нового автомобиля
  /// 
  /// [vehicle] Данные нового автомобиля
  /// Возвращает ID созданного автомобиля
  Future<int> addVehicle(Vehicle vehicle) async {
    try {
      _logger.d('Добавление нового автомобиля: ${vehicle.fullName}');
      
      // Валидация данных
      final validationErrors = vehicle.validate();
      if (validationErrors.isNotEmpty) {
        throw ArgumentError('Ошибки валидации: ${validationErrors.join(', ')}');
      }

      final Database db = await _databaseService.database;
      final vehicleMap = vehicle.toMap();
      
      // Удаляем ID для автоинкремента
      vehicleMap.remove('id');
      
      final int id = await db.insert(
        AppConstants.vehiclesTable,
        vehicleMap,
        conflictAlgorithm: ConflictAlgorithm.fail,
      );

      _logger.i('Автомобиль добавлен с ID: $id');
      return id;
    } catch (e) {
      _logger.e('Ошибка добавления автомобиля: $e');
      rethrow;
    }
  }

  /// Обновление существующего автомобиля
  /// 
  /// [vehicle] Обновленные данные автомобиля (должен содержать ID)
  /// Возвращает количество обновленных записей
  Future<int> updateVehicle(Vehicle vehicle) async {
    try {
      if (vehicle.id == null) {
        throw ArgumentError('ID автомобиля не может быть null для обновления');
      }

      _logger.d('Обновление автомобиля ID: ${vehicle.id}');
      
      // Валидация данных
      final validationErrors = vehicle.validate();
      if (validationErrors.isNotEmpty) {
        throw ArgumentError('Ошибки валидации: ${validationErrors.join(', ')}');
      }

      final Database db = await _databaseService.database;
      final vehicleMap = vehicle.toMap();
      
      final int count = await db.update(
        AppConstants.vehiclesTable,
        vehicleMap,
        where: 'id = ?',
        whereArgs: [vehicle.id],
      );

      if (count == 0) {
        _logger.w('Автомобиль с ID ${vehicle.id} не найден для обновления');
      } else {
        _logger.i('Автомобиль обновлен: ${vehicle.fullName}');
      }

      return count;
    } catch (e) {
      _logger.e('Ошибка обновления автомобиля: $e');
      rethrow;
    }
  }

  /// Удаление автомобиля
  /// 
  /// [id] ID автомобиля для удаления
  /// Возвращает количество удаленных записей
  Future<int> deleteVehicle(int id) async {
    try {
      _logger.d('Удаление автомобиля с ID: $id');
      
      final Database db = await _databaseService.database;
      
      final int count = await db.delete(
        AppConstants.vehiclesTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      
      // Если автомобиль был удален, получаем его данные для логирования
      if (count > 0) {
        _logger.i('Автомобиль с ID $id удален');
      } else {
        _logger.w('Автомобиль с ID $id не найден для удаления');
      }

      return count;
    } catch (e) {
      _logger.e('Ошибка удаления автомобиля: $e');
      rethrow;
    }
  }

  /// Обновление пробега автомобиля
  /// 
  /// [id] ID автомобиля
  /// [newMileage] Новый пробег
  Future<void> updateVehicleMileage(int id, int newMileage) async {
    try {
      _logger.d('Обновление пробега автомобиля ID: $id до $newMileage км');
      
      if (newMileage < 0) {
        throw ArgumentError('Пробег не может быть отрицательным');
      }

      final Database db = await _databaseService.database;
      
      final int count = await db.update(
        AppConstants.vehiclesTable,
        {
          'current_mileage': newMileage,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      
      if (count == 0) {
        _logger.w('Автомобиль с ID $id не найден для обновления пробега');
        throw Exception('Автомобиль не найден');
      }
      
      _logger.i('Пробег автомобиля ID $id обновлен до $newMileage км');
    } catch (e) {
      _logger.e('Ошибка обновления пробега автомобиля: $e');
      rethrow;
    }
  }

  /// Импорт автомобилей из списка
  /// 
  /// [vehicles] Список автомобилей для импорта
  /// Возвращает количество импортированных автомобилей
  Future<int> importVehicles(List<Vehicle> vehicles) async {
    try {
      _logger.i('Импорт ${vehicles.length} автомобилей');
      
      int importedCount = 0;
      
      for (final vehicle in vehicles) {
        // Валидация данных
        final validationErrors = vehicle.validate();
        if (validationErrors.isNotEmpty) {
          _logger.w('Пропущен автомобиль ${vehicle.fullName} из-за ошибок валидации: ${validationErrors.join(', ')}');
          continue;
        }
        
        try {
          await addVehicle(vehicle);
          importedCount++;
        } catch (e) {
          _logger.e('Ошибка импорта автомобиля ${vehicle.fullName}: $e');
        }
      }
      
      _logger.i('Импортировано $importedCount автомобилей из ${vehicles.length}');
      return importedCount;
    } catch (e) {
      _logger.e('Ошибка импорта автомобилей: $e');
      rethrow;
    }
  }

  /// Поиск автомобилей по марке и модели
  /// 
  /// [searchQuery] Строка поиска (поиск по марке и модели)
  /// Возвращает список найденных автомобилей
  Future<List<Vehicle>> searchVehicles(String searchQuery) async {
    try {
      _logger.d('Поиск автомобилей по запросу: $searchQuery');
      
      if (searchQuery.trim().isEmpty) {
        return await getAllVehicles();
      }

      final Database db = await _databaseService.database;
      final String query = '%${searchQuery.toLowerCase()}%';
      
      final List<Map<String, dynamic>> maps = await db.query(
        AppConstants.vehiclesTable,
        where: 'LOWER(make) LIKE ? OR LOWER(model) LIKE ? OR license_plate LIKE ?',
        whereArgs: [query, query, query],
        orderBy: 'created_at DESC',
      );

      final vehicles = maps.map((map) => Vehicle.fromMap(map)).toList();
      
      _logger.i('Найдено ${vehicles.length} автомобилей по запросу "$searchQuery"');
      return vehicles;
    } catch (e) {
      _logger.e('Ошибка поиска автомобилей: $e');
      rethrow;
    }
  }

  /// Получение автомобилей по году выпуска
  /// 
  /// [fromYear] Начальный год
  /// [toYear] Конечный год
  Future<List<Vehicle>> getVehiclesByYear(int fromYear, int toYear) async {
    try {
      _logger.d('Получение автомобилей с $fromYear по $toYear год');
      
      final Database db = await _databaseService.database;
      final List<Map<String, dynamic>> maps = await db.query(
        AppConstants.vehiclesTable,
        where: 'year >= ? AND year <= ?',
        whereArgs: [fromYear, toYear],
        orderBy: 'year DESC',
      );

      final vehicles = maps.map((map) => Vehicle.fromMap(map)).toList();
      
      _logger.d('Найдено ${vehicles.length} автомобилей');
      return vehicles;
    } catch (e) {
      _logger.e('Ошибка получения автомобилей по году: $e');
      rethrow;
    }
  }

  /// Получение статистики автомобилей
  /// 
  /// Возвращает общую статистику по автомобилям пользователя
  Future<Map<String, dynamic>> getVehicleStatistics() async {
    try {
      _logger.d('Получение статистики автомобилей');
      
      final Database db = await _databaseService.database;
      
      // Общее количество автомобилей
      final totalCountResult = await db.rawQuery(
        'SELECT COUNT(*) as total FROM ${AppConstants.vehiclesTable}'
      );
      final totalCount = totalCountResult.first['total'] as int;
      
      // Средний возраст автомобилей
      final currentYear = DateTime.now().year;
      final avgAgeResult = await db.rawQuery(
        'SELECT AVG($currentYear - year) as avg_age FROM ${AppConstants.vehiclesTable}'
      );
      final avgAge = (avgAgeResult.first['avg_age'] as double?)?.round() ?? 0;
      
      // Общий пробег всех автомобилей
      final totalMileageResult = await db.rawQuery(
        'SELECT SUM(current_mileage) as total_mileage FROM ${AppConstants.vehiclesTable}'
      );
      final totalMileage = totalMileageResult.first['total_mileage'] as int? ?? 0;
      
      // Самая популярная марка
      final popularMakeResult = await db.rawQuery(
        'SELECT make, COUNT(*) as count FROM ${AppConstants.vehiclesTable} GROUP BY make ORDER BY count DESC LIMIT 1'
      );
      final popularMake = popularMakeResult.isNotEmpty 
          ? popularMakeResult.first['make'] as String
          : null;

      final statistics = {
        'totalVehicles': totalCount,
        'averageAge': avgAge,
        'totalMileage': totalMileage,
        'popularMake': popularMake,
      };
      
      _logger.i('Статистика получена: $statistics');
      return statistics;
    } catch (e) {
      _logger.e('Ошибка получения статистики: $e');
      rethrow;
    }
  }

  /// Проверка существования автомобиля с таким же номером
  /// 
  /// [licensePlate] Государственный номер
  /// [excludeId] ID автомобиля для исключения (при обновлении)
  Future<bool> isLicensePlateExists(String licensePlate, {int? excludeId}) async {
    try {
      if (licensePlate.trim().isEmpty) return false;
      
      _logger.d('Проверка существования номера: $licensePlate');
      
      final Database db = await _databaseService.database;
      
      String whereClause = 'license_plate = ?';
      List<dynamic> whereArgs = [licensePlate.trim()];
      
      if (excludeId != null) {
        whereClause += ' AND id != ?';
        whereArgs.add(excludeId);
      }
      
      final List<Map<String, dynamic>> maps = await db.query(
        AppConstants.vehiclesTable,
        where: whereClause,
        whereArgs: whereArgs,
        limit: 1,
      );

      final exists = maps.isNotEmpty;
      _logger.d('Номер $licensePlate ${exists ? 'уже существует' : 'доступен'}');
      
      return exists;
    } catch (e) {
      _logger.e('Ошибка проверки номера: $e');
      return false;
    }
  }
}