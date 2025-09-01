import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../../data/models/maintenance_record.dart';
import '../../data/repositories/maintenance_repository.dart';

/// Provider для управления состоянием техобслуживания
/// 
/// Обеспечивает связь между UI и данными техобслуживания
class MaintenanceProvider extends ChangeNotifier {
  final MaintenanceRepository _repository;
  final Logger _logger = Logger();

  List<MaintenanceRecord> _records = [];
  List<MaintenanceRecord> _filteredRecords = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String? _selectedServiceType;
  int? _selectedVehicleId;

  MaintenanceProvider(this._repository);

  // Геттеры
  List<MaintenanceRecord> get records => _filteredRecords;
  bool get isLoading => _isLoading;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  bool get hasRecords => _filteredRecords.isNotEmpty;
  String get searchQuery => _searchQuery;
  String? get selectedServiceType => _selectedServiceType;
  int get recordCount => _filteredRecords.length;

  /// Загрузить записи техобслуживания для автомобиля
  /// 
  /// [vehicleId] ID автомобиля (необязательно, если null - загружаются все записи)
  Future<void> loadMaintenanceRecords([int? vehicleId]) async {
    _logger.i('Загрузка записей техобслуживания для автомобиля: $vehicleId');
    _setLoading(true);
    _clearError();
    _selectedVehicleId = vehicleId;

    try {
      if (vehicleId != null) {
        _records = await _repository.getMaintenanceRecords(vehicleId);
      } else {
        _records = await _repository.getAllMaintenanceRecords();
      }
      
      _applyFilters();
      _logger.i('Загружено записей техобслуживания: ${_records.length}');
    } catch (e) {
      _logger.e('Ошибка загрузки записей техобслуживания: $e');
      _setError('Не удалось загрузить записи техобслуживания');
    } finally {
      _setLoading(false);
    }
  }

  /// Добавить новую запись техобслуживания
  /// 
  /// [record] Запись для добавления
  Future<bool> addMaintenanceRecord(MaintenanceRecord record) async {
    _logger.i('Добавление записи техобслуживания: ${record.serviceType}');
    _setLoading(true);
    _clearError();

    try {
      final id = await _repository.addMaintenanceRecord(record);
      final newRecord = record.copyWith(id: id);
      
      _records.insert(0, newRecord); // Добавляем в начало (новые записи сверху)
      _applyFilters();
      
      _logger.i('Запись техобслуживания добавлена успешно');
      return true;
    } catch (e) {
      _logger.e('Ошибка добавления записи техобслуживания: $e');
      _setError('Не удалось добавить запись техобслуживания');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Обновить запись техобслуживания
  /// 
  /// [record] Обновленная запись
  Future<bool> updateMaintenanceRecord(MaintenanceRecord record) async {
    _logger.i('Обновление записи техобслуживания ID: ${record.id}');
    _setLoading(true);
    _clearError();

    try {
      await _repository.updateMaintenanceRecord(record);
      
      final index = _records.indexWhere((r) => r.id == record.id);
      if (index != -1) {
        _records[index] = record;
        _applyFilters();
      }
      
      _logger.i('Запись техобслуживания обновлена успешно');
      return true;
    } catch (e) {
      _logger.e('Ошибка обновления записи техобслуживания: $e');
      _setError('Не удалось обновить запись техобслуживания');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Удалить запись техобслуживания
  /// 
  /// [id] ID записи для удаления
  Future<bool> deleteMaintenanceRecord(int id) async {
    _logger.i('Удаление записи техобслуживания ID: $id');
    _setLoading(true);
    _clearError();

    try {
      await _repository.deleteMaintenanceRecord(id);
      
      _records.removeWhere((record) => record.id == id);
      _applyFilters();
      
      _logger.i('Запись техобслуживания удалена успешно');
      return true;
    } catch (e) {
      _logger.e('Ошибка удаления записи техобслуживания: $e');
      _setError('Не удалось удалить запись техобслуживания');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Обновить данные
  Future<void> refresh() async {
    await loadMaintenanceRecords(_selectedVehicleId);
  }

  /// Установить поисковый запрос
  /// 
  /// [query] Текст для поиска
  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      _applyFilters();
      _logger.d('Установлен поисковый запрос: $query');
    }
  }

  /// Очистить поиск
  void clearSearch() {
    setSearchQuery('');
  }

  /// Установить фильтр по типу обслуживания
  /// 
  /// [serviceType] Тип обслуживания для фильтрации
  void setServiceTypeFilter(String? serviceType) {
    if (_selectedServiceType != serviceType) {
      _selectedServiceType = serviceType;
      _applyFilters();
      _logger.d('Установлен фильтр по типу обслуживания: $serviceType');
    }
  }

  /// Очистить все фильтры
  void clearFilters() {
    _searchQuery = '';
    _selectedServiceType = null;
    _applyFilters();
    _logger.d('Фильтры очищены');
  }

  /// Получить общую стоимость отфильтрованных записей
  double get totalCost {
    return _filteredRecords.fold(0.0, (sum, record) => sum + record.cost);
  }

  /// Получить уникальные типы обслуживания
  List<String> get serviceTypes {
    final types = _records.map((record) => record.serviceType).toSet().toList();
    types.sort();
    return types;
  }

  /// Получить записи по месяцам для аналитики
  Map<String, List<MaintenanceRecord>> get recordsByMonth {
    final Map<String, List<MaintenanceRecord>> grouped = {};
    
    for (final record in _filteredRecords) {
      final monthKey = '${record.serviceDate.year}-${record.serviceDate.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(monthKey, () => []).add(record);
    }
    
    return grouped;
  }

  /// Применить фильтры к записям
  void _applyFilters() {
    _filteredRecords = _records.where((record) {
      // Фильтр по поисковому запросу
      bool matchesSearch = true;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        matchesSearch = record.serviceType.toLowerCase().contains(query) ||
                       (record.description?.toLowerCase().contains(query) ?? false) ||
                       (record.serviceProvider?.toLowerCase().contains(query) ?? false);
      }

      // Фильтр по типу обслуживания
      bool matchesServiceType = true;
      if (_selectedServiceType != null) {
        matchesServiceType = record.serviceType == _selectedServiceType;
      }

      return matchesSearch && matchesServiceType;
    }).toList();

    notifyListeners();
  }

  /// Установить состояние загрузки
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  /// Установить ошибку
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Очистить ошибку
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Очистить ошибку вручную
  void clearError() {
    _clearError();
  }

  /// Получить все записи техобслуживания
  /// 
  /// Возвращает список всех записей
  List<MaintenanceRecord> getAllRecords() {
    return _records;
  }

  /// Получить запись техобслуживания по ID
  /// 
  /// [id] Уникальный идентификатор записи
  /// Возвращает запись или null, если не найдена
  Future<MaintenanceRecord?> getMaintenanceRecord(int id) async {
    try {
      _logger.d('Получение записи техобслуживания с ID: $id');
      return await _repository.getMaintenanceRecord(id);
    } catch (e) {
      _logger.e('Ошибка получения записи: $e');
      _setError('Не удалось загрузить запись техобслуживания');
      return null;
    }
  }
}