import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../data/models/fuel_record.dart';
import '../../data/repositories/fuel_repository.dart';

/// Провайдер для управления состоянием заправок
/// 
/// Предоставляет методы для работы с записями о заправках
/// и управляет состоянием загрузки и ошибок
class FuelProvider extends ChangeNotifier {
  final FuelRepository _repository;
  final Logger _logger = Logger();

  // Состояние данных
  List<FuelRecord> _fuelRecords = [];
  FuelRecord? _selectedRecord;
  
  // Состояние загрузки
  bool _isLoading = false;
  bool _isAdding = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  
  // Состояние ошибок
  String? _errorMessage;
  
  // Поиск и фильтрация
  String _searchQuery = '';
  List<FuelRecord> _filteredRecords = [];
  int? _selectedVehicleId;
  String? _selectedFuelType;

  FuelProvider({FuelRepository? repository})
      : _repository = repository ?? FuelRepository() {
    // Автоматическая загрузка записей при инициализации
    loadFuelRecords();
  }

  // === ГЕТТЕРЫ ===
  
  /// Получение списка всех записей о заправках
  List<FuelRecord> get fuelRecords => _searchQuery.isEmpty ? _fuelRecords : _filteredRecords;
  
  /// Получение выбранной записи
  FuelRecord? get selectedRecord => _selectedRecord;
  
  /// Проверка состояния загрузки
  bool get isLoading => _isLoading;
  bool get isAdding => _isAdding;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  
  /// Получение сообщения об ошибке
  String? get errorMessage => _errorMessage;
  
  /// Проверка наличия ошибки
  bool get hasError => _errorMessage != null;
  
  /// Получение текущего поискового запроса
  String get searchQuery => _searchQuery;
  
  /// Проверка наличия записей
  bool get hasRecords => _fuelRecords.isNotEmpty;
  
  /// Количество записей
  int get recordCount => _fuelRecords.length;
  
  /// Текущий выбранный автомобиль
  int? get selectedVehicleId => _selectedVehicleId;
  
  /// Текущий выбранный тип топлива
  String? get selectedFuelType => _selectedFuelType;
  
  /// Получение уникальных типов топлива
  List<String> get fuelTypes {
    final types = <String>{};
    for (final record in _fuelRecords) {
      if (record.fuelType != null && record.fuelType!.isNotEmpty) {
        types.add(record.fuelType!);
      }
    }
    return types.toList();
  }

  /// Получить запись по ID
  /// 
  /// [id] ID записи
  /// Возвращает запись или null, если не найдена
  FuelRecord? getRecordById(int id) {
    try {
      return _fuelRecords.firstWhere((record) => record.id == id);
    } catch (e) {
      _logger.w('Запись с ID $id не найдена в локальном кэше');
      return null;
    }
  }

  // === ОСНОВНЫЕ МЕТОДЫ ===

  /// Загрузка всех записей о заправках из базы данных
  /// 
  /// [vehicleId] ID автомобиля (необязательно)
  /// Обновляет список записей и уведомляет слушателей
  Future<void> loadFuelRecords({int? vehicleId}) async {
    try {
      _logger.i('Загрузка записей о заправках для vehicleId: $vehicleId');
      _setLoading(true);
      _clearError();
      
      _selectedVehicleId = vehicleId;
      _fuelRecords = await _repository.getAllFuelRecords(vehicleId: vehicleId);
      _applyFilters();

      _logger.i('Загружено ${_fuelRecords.length} записей о заправках');
    } catch (e) {
      _logger.e('Ошибка загрузки записей о заправках: $e');
      _setError('Не удалось загрузить записи о заправках');
    } finally {
      _setLoading(false);
    }
  }

  /// Добавление новой записи о заправке
  /// 
  /// [record] Данные новой записи
  /// Возвращает true при успешном добавлении
  Future<bool> addFuelRecord(FuelRecord record) async {
    try {
      _logger.i('Добавление новой записи о заправке');
      _setAdding(true);
      _clearError();

      final id = await _repository.addFuelRecord(record);
      final newRecord = record.copyWith(id: id);
      
      _fuelRecords.insert(0, newRecord); // Добавляем в начало списка
      _applyFilters();
      
      _logger.i('Запись о заправке добавлена с ID: $id');
      return true;
    } catch (e) {
      _logger.e('Ошибка добавления записи о заправке: $e');
      _setError('Не удалось добавить запись о заправке: ${e.toString()}');
      return false;
    } finally {
      _setAdding(false);
    }
  }

  /// Обновление существующей записи о заправке
  /// 
  /// [record] Обновленные данные записи
  /// Возвращает true при успешном обновлении
  Future<bool> updateFuelRecord(FuelRecord record) async {
    try {
      if (record.id == null) {
        _setError('Невозможно обновить запись без ID');
        return false;
      }

      _logger.i('Обновление записи о заправке ID: ${record.id}');
      _setUpdating(true);
      _clearError();

      final count = await _repository.updateFuelRecord(record);
      if (count > 0) {
        // Обновляем в локальном списке
        final index = _fuelRecords.indexWhere((r) => r.id == record.id);
        if (index != -1) {
          _fuelRecords[index] = record;
          _applyFilters();
        }
        
        // Обновляем выбранную запись если это она
        if (_selectedRecord?.id == record.id) {
          _selectedRecord = record;
        }
        
        _logger.i('Запись о заправке обновлена');
        return true;
      } else {
        _setError('Запись не найдена');
        return false;
      }
    } catch (e) {
      _logger.e('Ошибка обновления записи о заправке: $e');
      _setError('Не удалось обновить запись: ${e.toString()}');
      return false;
    } finally {
      _setUpdating(false);
    }
  }

  /// Удаление записи о заправке
  /// 
  /// [id] ID записи для удаления
  /// Возвращает true при успешном удалении
  Future<bool> deleteFuelRecord(int id) async {
    try {
      _logger.i('Удаление записи о заправке ID: $id');
      _setDeleting(true);
      _clearError();

      final count = await _repository.deleteFuelRecord(id);
      if (count > 0) {
        // Удаляем из локального списка
        _fuelRecords.removeWhere((record) => record.id == id);
        _applyFilters();
        
        // Сбрасываем выбранную запись если она удалена
        if (_selectedRecord?.id == id) {
          _selectedRecord = null;
        }
        
        _logger.i('Запись о заправке удалена');
        return true;
      } else {
        _setError('Запись не найдена');
        return false;
      }
    } catch (e) {
      _logger.e('Ошибка удаления записи о заправке: $e');
      _setError('Не удалось удалить запись: ${e.toString()}');
      return false;
    } finally {
      _setDeleting(false);
    }
  }

  /// Выбор записи
  /// 
  /// [record] Запись для выбора
  void selectRecord(FuelRecord? record) {
    _logger.d('Выбрана запись: ${record?.id}');
    _selectedRecord = record;
    notifyListeners();
  }

  // === ПОИСК И ФИЛЬТРАЦИЯ ===

  /// Установка поискового запроса
  /// 
  /// [query] Строка для поиска
  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    _applyFilters();
    _logger.d('Установлен поисковый запрос: "$_searchQuery"');
  }

  /// Очистка поискового запроса
  void clearSearch() {
    _searchQuery = '';
    _applyFilters();
    _logger.d('Поиск очищен');
  }
  
  /// Очистка всех фильтров
  void clearFilters() {
    _searchQuery = '';
    _selectedVehicleId = null;
    _selectedFuelType = null;
    _applyFilters();
    _logger.d('Фильтры очищены');
  }
  
  /// Установка фильтра по типу топлива
  void setFuelTypeFilter(String? fuelType) {
    _selectedFuelType = fuelType;
    _applyFilters();
    _logger.d('Установлен фильтр по типу топлива: $fuelType');
  }
  
  /// Установка фильтра по автомобилю
  void setVehicleFilter(int? vehicleId) {
    _selectedVehicleId = vehicleId;
    _applyFilters();
    _logger.d('Установлен фильтр по автомобилю: $vehicleId');
  }

  /// Применение всех фильтров
  void _applyFilters() {
    List<FuelRecord> filtered = _fuelRecords;
    
    // Применяем фильтр по поиску
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((record) {
        return (record.station?.toLowerCase().contains(query) ?? false) ||
               (record.fuelType?.toLowerCase().contains(query) ?? false) ||
               (record.location?.toLowerCase().contains(query) ?? false) ||
               record.formattedCost.contains(query);
      }).toList();
    }
    
    // Применяем фильтр по типу топлива
    if (_selectedFuelType != null) {
      filtered = filtered.where((record) => record.fuelType == _selectedFuelType).toList();
    }
    
    // Применяем фильтр по автомобилю
    if (_selectedVehicleId != null) {
      filtered = filtered.where((record) => record.vehicleId == _selectedVehicleId).toList();
    }
    
    _filteredRecords = filtered;
    notifyListeners();
  }

  // === СТАТИСТИКА ===

  /// Получение статистики заправок
  Future<Map<String, dynamic>?> getStatistics({int? vehicleId}) async {
    try {
      _logger.d('Получение статистики заправок');
      return await _repository.getFuelStatistics(vehicleId: vehicleId);
    } catch (e) {
      _logger.e('Ошибка получения статистики: $e');
      return null;
    }
  }

  /// Получение общей стоимости всех заправок
  double get totalCost {
    return _fuelRecords.fold(0.0, (sum, record) => sum + record.totalCost);
  }

  /// Получение общего количества литров
  double get totalLiters {
    return _fuelRecords.fold(0.0, (sum, record) => sum + record.liters);
  }

  /// Получение средней цены за литр
  double get averagePricePerLiter {
    if (_fuelRecords.isEmpty) return 0.0;
    
    final totalPrice = _fuelRecords.fold(0.0, (sum, record) => sum + record.pricePerLiter);
    return totalPrice / _fuelRecords.length;
  }

  /// Получение самой популярной АЗС
  String? get mostPopularStation {
    if (_fuelRecords.isEmpty) return null;
    
    final stationCount = <String, int>{};
    for (final record in _fuelRecords) {
      if (record.station != null && record.station!.isNotEmpty) {
        stationCount[record.station!] = (stationCount[record.station!] ?? 0) + 1;
      }
    }
    
    if (stationCount.isEmpty) return null;
    
    return stationCount.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  /// Обновление данных
  Future<void> refresh() async {
    await loadFuelRecords(vehicleId: _selectedVehicleId);
  }

  // === ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ===

  /// Получение уникальных АЗС
  Future<List<String>> getUniqueStations() {
    return _repository.getUniqueStations();
  }

  /// Получение уникальных типов топлива
  Future<List<String>> getUniqueFuelTypes() {
    return _repository.getUniqueFuelTypes();
  }

  /// Получение последней заправки для автомобиля
  Future<FuelRecord?> getLastFuelRecord(int vehicleId) {
    return _repository.getLastFuelRecord(vehicleId);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setAdding(bool adding) {
    _isAdding = adding;
    notifyListeners();
  }

  void _setUpdating(bool updating) {
    _isUpdating = updating;
    notifyListeners();
  }

  void _setDeleting(bool deleting) {
    _isDeleting = deleting;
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
    _logger.d('FuelProvider disposed');
    super.dispose();
  }
}