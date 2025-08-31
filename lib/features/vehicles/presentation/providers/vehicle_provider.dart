import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/cache_service.dart';
import '../../data/models/vehicle.dart';
import '../../data/repositories/vehicle_repository.dart';

/// Провайдер для управления состоянием автомобилей
/// 
/// Предоставляет методы для работы с автомобилями
/// и управляет состоянием загрузки и ошибок
class VehicleProvider extends ChangeNotifier {
  final VehicleRepository _repository;
  final Logger _logger = Logger();

  // Состояние данных
  List<Vehicle> _vehicles = [];
  Vehicle? _selectedVehicle;
  
  // Состояние загрузки
  bool _isLoading = false;
  bool _isAdding = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  
  // Состояние ошибок
  String? _errorMessage;
  
  // Поиск и фильтрация
  String _searchQuery = '';
  List<Vehicle> _filteredVehicles = [];
  String _sortBy = 'name'; // name, year, mileage, date
  String _filterBy = 'all'; // all, recent, old, highMileage
  int? _minYear;
  int? _maxYear;
  int? _maxMileage;
  String? _fuelTypeFilter;

  VehicleProvider({VehicleRepository? repository})
      : _repository = repository ?? VehicleRepository() {
    // Автоматическая загрузка автомобилей при инициализации
    loadVehicles();
  }

  // === ГЕТТЕРЫ ===
  
  /// Получение списка всех автомобилей
  List<Vehicle> get vehicles => _searchQuery.isEmpty ? _vehicles : _filteredVehicles;
  
  /// Получение выбранного автомобиля
  Vehicle? get selectedVehicle => _selectedVehicle;
  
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
  
  /// Получение текущей сортировки
  String get sortBy => _sortBy;
  
  /// Проверка наличия автомобилей
  bool get hasVehicles => _vehicles.isNotEmpty;
  
  /// Количество автомобилей
  int get vehicleCount => _vehicles.length;

  /// Получить автомобиль по ID
  /// 
  /// [id] ID автомобиля
  /// Возвращает автомобиль или null, если не найден
  Vehicle? getVehicleById(int id) {
    try {
      return _vehicles.firstWhere((vehicle) => vehicle.id == id);
    } catch (e) {
      _logger.w('Автомобиль с ID $id не найден в локальном кэше');
      return null;
    }
  }

  // === ОСНОВНЫЕ МЕТОДЫ ===

  /// Загрузка всех автомобилей из базы данных с кэшированием
  /// 
  /// Обновляет список автомобилей и уведомляет слушателей
  Future<void> loadVehicles({bool forceRefresh = false}) async {
    try {
      _logger.i('Загрузка списка автомобилей (forceRefresh: $forceRefresh)');
      _setLoading(true);
      _clearError();

      final cacheKey = CacheService.createListKey('vehicles');
      
      // Проверяем кэш, если не требуется принудительное обновление
      if (!forceRefresh) {
        final cachedVehicles = CacheService.instance.get<List<Vehicle>>(cacheKey);
        if (cachedVehicles != null) {
          _vehicles = cachedVehicles;
          _applySortAndSearch();
          _logger.i('Загружено ${_vehicles.length} автомобилей из кэша');
          _setLoading(false);
          return;
        }
      }

      // Загружаем из базы данных
      _vehicles = await _repository.getAllVehicles();
      
      // Сохраняем в кэш
      CacheService.instance.put(cacheKey, _vehicles, ttl: const Duration(minutes: 10));
      
      _applySortAndSearch();

      _logger.i('Загружено ${_vehicles.length} автомобилей из базы данных');
    } catch (e) {
      _logger.e('Ошибка загрузки автомобилей: $e');
      _setError('Не удалось загрузить список автомобилей');
    } finally {
      _setLoading(false);
    }
  }

  /// Добавление нового автомобиля
  /// 
  /// [vehicle] Данные нового автомобиля
  /// Возвращает true при успешном добавлении
  Future<bool> addVehicle(Vehicle vehicle) async {
    try {
      _logger.i('Добавление нового автомобиля: ${vehicle.fullName}');
      _setAdding(true);
      _clearError();

      // Проверка уникальности номера
      if (vehicle.licensePlate != null && vehicle.licensePlate!.isNotEmpty) {
        final exists = await _repository.isLicensePlateExists(vehicle.licensePlate!);
        if (exists) {
          _setError('Автомобиль с таким номером уже существует');
          return false;
        }
      }

      final id = await _repository.addVehicle(vehicle);
      final newVehicle = vehicle.copyWith(id: id);
      
      _vehicles.insert(0, newVehicle); // Добавляем в начало списка
      _applySortAndSearch();
      
      // Очищаем кэш автомобилей
      _invalidateVehiclesCache();
      
      _logger.i('Автомобиль добавлен с ID: $id');
      return true;
    } catch (e) {
      _logger.e('Ошибка добавления автомобиля: $e');
      _setError('Не удалось добавить автомобиль: ${e.toString()}');
      return false;
    } finally {
      _setAdding(false);
    }
  }

  /// Обновление существующего автомобиля
  /// 
  /// [vehicle] Обновленные данные автомобиля
  /// Возвращает true при успешном обновлении
  Future<bool> updateVehicle(Vehicle vehicle) async {
    try {
      if (vehicle.id == null) {
        _setError('Невозможно обновить автомобиль без ID');
        return false;
      }

      _logger.i('Обновление автомобиля ID: ${vehicle.id}');
      _setUpdating(true);
      _clearError();

      // Проверка уникальности номера (исключая текущий автомобиль)
      if (vehicle.licensePlate != null && vehicle.licensePlate!.isNotEmpty) {
        final exists = await _repository.isLicensePlateExists(
          vehicle.licensePlate!,
          excludeId: vehicle.id,
        );
        if (exists) {
          _setError('Автомобиль с таким номером уже существует');
          return false;
        }
      }

      final count = await _repository.updateVehicle(vehicle);
      if (count > 0) {
        // Обновляем в локальном списке
        final index = _vehicles.indexWhere((v) => v.id == vehicle.id);
        if (index != -1) {
          _vehicles[index] = vehicle;
          _applySortAndSearch();
        }
        
        // Обновляем выбранный автомобиль если это он
        if (_selectedVehicle?.id == vehicle.id) {
          _selectedVehicle = vehicle;
        }
        
        // Очищаем кэш
        _invalidateVehiclesCache();
        
        _logger.i('Автомобиль обновлен: ${vehicle.fullName}');
        return true;
      } else {
        _setError('Автомобиль не найден');
        return false;
      }
    } catch (e) {
      _logger.e('Ошибка обновления автомобиля: $e');
      _setError('Не удалось обновить автомобиль: ${e.toString()}');
      return false;
    } finally {
      _setUpdating(false);
    }
  }

  /// Удаление автомобиля
  /// 
  /// [id] ID автомобиля для удаления
  /// Возвращает true при успешном удалении
  Future<bool> deleteVehicle(int id) async {
    try {
      _logger.i('Удаление автомобиля ID: $id');
      _setDeleting(true);
      _clearError();

      final count = await _repository.deleteVehicle(id);
      if (count > 0) {
        // Удаляем из локального списка
        _vehicles.removeWhere((vehicle) => vehicle.id == id);
        _applySortAndSearch();
        
        // Сбрасываем выбранный автомобиль если он удален
        if (_selectedVehicle?.id == id) {
          _selectedVehicle = null;
        }
        
        // Очищаем кэш
        _invalidateVehiclesCache();
        
        _logger.i('Автомобиль удален');
        return true;
      } else {
        _setError('Автомобиль не найден');
        return false;
      }
    } catch (e) {
      _logger.e('Ошибка удаления автомобиля: $e');
      _setError('Не удалось удалить автомобиль: ${e.toString()}');
      return false;
    } finally {
      _setDeleting(false);
    }
  }

  /// Выбор автомобиля
  /// 
  /// [vehicle] Автомобиль для выбора
  void selectVehicle(Vehicle? vehicle) {
    _logger.d('Выбран автомобиль: ${vehicle?.fullName ?? 'None'}');
    _selectedVehicle = vehicle;
    notifyListeners();
  }

  /// Обновление пробега автомобиля
  /// 
  /// [id] ID автомобиля
  /// [newMileage] Новый пробег
  Future<bool> updateVehicleMileage(int id, int newMileage) async {
    try {
      _logger.i('Обновление пробега автомобиля ID: $id до $newMileage км');
      _clearError();

      await _repository.updateVehicleMileage(id, newMileage);
      
      // Обновляем в локальном списке
      final index = _vehicles.indexWhere((v) => v.id == id);
      if (index != -1) {
        _vehicles[index] = _vehicles[index].updateMileage(newMileage);
        _applySortAndSearch();
      }
      
      // Обновляем выбранный автомобиль если это он
      if (_selectedVehicle?.id == id) {
        _selectedVehicle = _selectedVehicle!.updateMileage(newMileage);
      }
      
      _logger.i('Пробег обновлен');
      return true;
    } catch (e) {
      _logger.e('Ошибка обновления пробега: $e');
      _setError('Не удалось обновить пробег: ${e.toString()}');
      return false;
    }
  }

  // === ПОИСК И ФИЛЬТРАЦИЯ ===

  /// Установка поискового запроса
  /// 
  /// [query] Строка для поиска
  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    _applySearch();
    _logger.d('Установлен поисковый запрос: "$_searchQuery"');
  }

  /// Очистка поискового запроса
  void clearSearch() {
    _searchQuery = '';
    _filteredVehicles.clear();
    notifyListeners();
    _logger.d('Поиск очищен');
  }

  /// Установка сортировки
  /// 
  /// [sortBy] Тип сортировки: name, year, mileage, date
  void setSortBy(String sortBy) {
    if (_sortBy != sortBy) {
      _sortBy = sortBy;
      _applySortAndSearch();
      _logger.d('Установлена сортировка: $sortBy');
    }
  }

  /// Применение поискового фильтра
  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredVehicles.clear();
    } else {
      final query = _searchQuery.toLowerCase();
      List<Vehicle> vehiclesToFilter = List.from(_vehicles);
      
      // Применяем расширенную фильтрацию
      vehiclesToFilter = _applyExtendedFilters(vehiclesToFilter);
      
      // Применяем поиск
      _filteredVehicles = vehiclesToFilter.where((vehicle) {
        return vehicle.make.toLowerCase().contains(query) ||
               vehicle.model.toLowerCase().contains(query) ||
               (vehicle.licensePlate?.toLowerCase().contains(query) ?? false);
      }).toList();
      
      _sortVehicles(_filteredVehicles);
    }
    notifyListeners();
  }

  /// Применение сортировки и поиска
  void _applySortAndSearch() {
    _sortVehicles(_vehicles);
    _applySearch();
  }

  /// Сортировка списка автомобилей
  void _sortVehicles(List<Vehicle> vehicles) {
    _logger.d('Применение сортировки: $_sortBy');
    
    switch (_sortBy) {
      case 'name':
        vehicles.sort((a, b) => '${a.make} ${a.model}'.compareTo('${b.make} ${b.model}'));
        _logger.d('Сортировка по названию применена');
        break;
      case 'year':
        vehicles.sort((a, b) => b.year.compareTo(a.year)); // Новые сначала
        _logger.d('Сортировка по году применена (новые сначала)');
        break;
      case 'mileage':
        vehicles.sort((a, b) => a.currentMileage.compareTo(b.currentMileage)); // Меньший пробег сначала
        _logger.d('Сортировка по пробегу применена (меньший сначала)');
        break;
      case 'date':
        vehicles.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Новые записи сначала
        _logger.d('Сортировка по дате добавления применена (новые сначала)');
        break;
    }
  }

  // === СТАТИСТИКА ===

  /// Получение статистики автомобилей
  Future<Map<String, dynamic>?> getStatistics() async {
    try {
      _logger.d('Получение статистики автомобилей');
      return await _repository.getVehicleStatistics();
    } catch (e) {
      _logger.e('Ошибка получения статистики: $e');
      return null;
    }
  }

  /// Получение среднего возраста автомобилей
  double get averageAge {
    if (_vehicles.isEmpty) return 0;
    final totalAge = _vehicles.fold(0, (sum, vehicle) => sum + vehicle.age);
    return totalAge / _vehicles.length;
  }

  /// Получение общего пробега всех автомобилей
  int get totalMileage {
    return _vehicles.fold(0, (sum, vehicle) => sum + vehicle.currentMileage);
  }

  /// Получение самой популярной марки
  String? get mostPopularMake {
    if (_vehicles.isEmpty) return null;
    
    final makeCount = <String, int>{};
    for (final vehicle in _vehicles) {
      makeCount[vehicle.make] = (makeCount[vehicle.make] ?? 0) + 1;
    }
    
    return makeCount.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  // === ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ===

  /// Проверка существования автомобиля с номером
  Future<bool> isLicensePlateExists(String licensePlate, {int? excludeId}) {
    return _repository.isLicensePlateExists(licensePlate, excludeId: excludeId);
  }

  /// Получение автомобилей по году
  Future<List<Vehicle>> getVehiclesByYear(int fromYear, int toYear) {
    return _repository.getVehiclesByYear(fromYear, toYear);
  }

  // === УПРАВЛЕНИЕ СОСТОЯНИЕМ ===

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

  /// Очистка всех ошибок (для UI)
  void clearError() {
    _clearError();
  }

  /// Обновление данных (pull to refresh)
  Future<void> refresh() async {
    await loadVehicles(forceRefresh: true);
  }

  /// Очистка кэша автомобилей
  void _invalidateVehiclesCache() {
    final cacheKey = CacheService.createListKey('vehicles');
    CacheService.instance.remove(cacheKey);
    _logger.d('Кэш автомобилей очищен');
  }

  // === МЕТОДЫ РАСШИРЕННОЙ ФИЛЬТРАЦИИ ===

  /// Установка фильтра
  void setFilter(String filterBy, {int? minYear, int? maxYear, int? maxMileage, String? fuelType}) {
    _filterBy = filterBy;
    _minYear = minYear;
    _maxYear = maxYear;
    _maxMileage = maxMileage;
    _fuelTypeFilter = fuelType;
    _applySortAndSearch();
  }

  /// Очистка фильтров
  void clearFilters() {
    _filterBy = 'all';
    _minYear = null;
    _maxYear = null;
    _maxMileage = null;
    _fuelTypeFilter = null;
    _applySortAndSearch();
  }

  /// Применение расширенных фильтров
  List<Vehicle> _applyExtendedFilters(List<Vehicle> vehicles) {
    List<Vehicle> filtered = vehicles;

    // Предустановленные фильтры
    final currentYear = DateTime.now().year;
    switch (_filterBy) {
      case 'recent':
        filtered = filtered.where((v) => currentYear - v.year < 5).toList();
        break;
      case 'old':
        filtered = filtered.where((v) => currentYear - v.year > 10).toList();
        break;
      case 'highMileage':
        filtered = filtered.where((v) => v.currentMileage > 100000).toList();
        break;
    }

    // Пользовательские фильтры
    if (_minYear != null) {
      filtered = filtered.where((v) => v.year >= _minYear!).toList();
    }
    if (_maxYear != null) {
      filtered = filtered.where((v) => v.year <= _maxYear!).toList();
    }
    if (_maxMileage != null) {
      filtered = filtered.where((v) => v.currentMileage <= _maxMileage!).toList();
    }
    if (_fuelTypeFilter != null && _fuelTypeFilter!.isNotEmpty) {
      filtered = filtered.where((v) => v.fuelType == _fuelTypeFilter).toList();
    }

    return filtered;
  }

  @override
  void dispose() {
    _logger.d('VehicleProvider disposed');
    super.dispose();
  }
}