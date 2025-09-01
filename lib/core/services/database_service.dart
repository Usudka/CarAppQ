import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:logger/logger.dart';

import '../constants/app_constants.dart';

/// Сервис для работы с локальной базой данных SQLite
/// 
/// Реализует паттерн Singleton для обеспечения единственного
/// экземпляра подключения к базе данных
class DatabaseService {
  static const String _databaseName = 'carappq.db';
  static const int _databaseVersion = 4; // Обновлена версия базы данных
  
  static DatabaseService? _instance;
  static Database? _database;
  
  final Logger _logger = Logger();
  
  // Приватный конструктор для Singleton
  DatabaseService._();
  
  /// Получить экземпляр сервиса базы данных
  factory DatabaseService() {
    _instance ??= DatabaseService._();
    return _instance!;
  }
  
  /// Получить подключение к базе данных
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }
  
  /// Инициализация базы данных
  Future<Database> _initDatabase() async {
    try {
      _logger.i('Initializing database');
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, _databaseName);
      
      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      _logger.e('Failed to initialize database: $e');
      rethrow;
    }
  }
  
  /// Создание схемы базы данных
  Future<void> _onCreate(Database db, int version) async {
    _logger.i('Creating database schema version $version');
    
    // Таблица автомобилей
    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        make TEXT NOT NULL,
        model TEXT NOT NULL,
        year INTEGER NOT NULL,
        license_plate TEXT,
        vin TEXT, // Добавлено поле VIN
        current_mileage INTEGER DEFAULT 0,
        purchase_date TEXT,
        color TEXT,
        engine_type TEXT,
        fuel_type TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    
    // Таблица записей техобслуживания
    await db.execute('''
      CREATE TABLE maintenance_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        service_type TEXT NOT NULL,
        description TEXT,
        cost REAL DEFAULT 0,
        mileage_at_service INTEGER NOT NULL,
        service_date TEXT NOT NULL,
        service_provider TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
      )
    ''');
    
    // Таблица записей заправок
    await db.execute('''
      CREATE TABLE fuel_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        odometer INTEGER NOT NULL,
        liters REAL NOT NULL,
        price_per_liter REAL NOT NULL,
        total_cost REAL NOT NULL,
        fuel_type TEXT,
        station TEXT,
        location TEXT,
        full_tank BOOLEAN DEFAULT 1,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
      )
    ''');
    
    // Таблица интервалов обслуживания
    await db.execute('''
      CREATE TABLE service_intervals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        service_type TEXT NOT NULL,
        mileage_interval INTEGER,
        time_interval_days INTEGER,
        last_service_mileage INTEGER DEFAULT 0,
        last_service_date TEXT,
        is_active BOOLEAN DEFAULT 1,
        created_at TEXT NOT NULL,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
      )
    ''');
    
    // Создание индексов для производительности
    await db.execute('CREATE INDEX idx_vehicles_make_model ON vehicles(make, model)');
    await db.execute('CREATE INDEX idx_maintenance_vehicle_date ON maintenance_records(vehicle_id, service_date)');
    await db.execute('CREATE INDEX idx_fuel_vehicle_date ON fuel_records(vehicle_id, date)');
    await db.execute('CREATE INDEX idx_service_intervals_vehicle ON service_intervals(vehicle_id, is_active)');
    
    _logger.i('Database schema created successfully');
  }
  
  /// Обновление схемы базы данных
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    _logger.i('Upgrading database from version $oldVersion to $newVersion');
    
    // Миграция с версии 1 на 2
    if (oldVersion < 2) {
      // Добавляем поле fuel_type в таблицу vehicles
      await db.execute('ALTER TABLE vehicles ADD COLUMN fuel_type TEXT');
      _logger.i('Added fuel_type column to vehicles table');
    }
    
    // Миграция с версии 2 на 3 - обновление таблицы заправок
    if (oldVersion < 3) {
      // Удаляем старую таблицу заправок и создаем новую
      await db.execute('DROP TABLE IF EXISTS fuel_records');
      
      // Создаем обновленную таблицу заправок
      await db.execute('''
        CREATE TABLE fuel_records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          vehicle_id INTEGER NOT NULL,
          date TEXT NOT NULL,
          odometer INTEGER NOT NULL,
          liters REAL NOT NULL,
          price_per_liter REAL NOT NULL,
          total_cost REAL NOT NULL,
          fuel_type TEXT,
          station TEXT,
          location TEXT,
          full_tank BOOLEAN DEFAULT 1,
          notes TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
        )
      ''');
      
      // Создаем индекс
      await db.execute('CREATE INDEX idx_fuel_vehicle_date ON fuel_records(vehicle_id, date)');
      
      _logger.i('Updated fuel_records table structure');
    }
    
    // Миграция с версии 3 на 4 - добавление поля VIN
    if (oldVersion < 4) {
      // Добавляем поле vin в таблицу vehicles
      await db.execute('ALTER TABLE vehicles ADD COLUMN vin TEXT');
      _logger.i('Added vin column to vehicles table');
    }
  }
  
  /// Выполнить запрос SELECT
  Future<List<Map<String, dynamic>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final db = await database;
    return db.query(
      table,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
    );
  }
  
  /// Вставить запись
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return db.insert(table, values);
  }
  
  /// Обновить запись
  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return db.update(
      table,
      values,
      where: where,
      whereArgs: whereArgs,
    );
  }
  
  /// Удалить запись
  Future<int> delete(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return db.delete(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }
  
  /// Закрыть подключение к базе данных
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      _logger.i('Database connection closed');
    }
  }
  
  /// Очистить все данные (для тестирования)
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('fuel_records');
      await txn.delete('maintenance_records');
      await txn.delete('service_intervals');
      await txn.delete('vehicles');
    });
    _logger.i('All data cleared from database');
  }
  
  /// Получение единственного экземпляра сервиса
  static DatabaseService get instance => DatabaseService();
  
  /// Закрытие базы данных
  Future<void> closeDatabase() async {
    await close();
  }
  
  /// Удаление базы данных
  Future<void> deleteDatabase() async {
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, _databaseName);
      await deleteDatabase();
      _logger.w('Database deleted');
    } catch (e) {
      _logger.e('Failed to delete database: $e');
    }
  }
  
  /// Проверка существования базы данных
  Future<bool> databaseExists() async {
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, _databaseName);
      final file = File(path);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }
}