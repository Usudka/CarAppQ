import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../../../core/services/cache_service.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart';
import '../../../fuel/presentation/providers/fuel_provider.dart';
import '../../data/models/analytics_data.dart';

/// Провайдер аналитики для управления статистическими данными
/// 
/// Объединяет данные из различных источников и вычисляет метрики
class AnalyticsProvider extends ChangeNotifier {
  final Logger _logger = Logger();
  
  // Состояние загрузки
  bool _isLoading = false;
  String? _errorMessage;
  
  // Данные аналитики
  AnalyticsData? _analyticsData;
  
  // Провайдеры данных
  VehicleProvider? _vehicleProvider;
  MaintenanceProvider? _maintenanceProvider;
  FuelProvider? _fuelProvider;
  
  // === ГЕТТЕРЫ ===
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  AnalyticsData? get analyticsData => _analyticsData;
  
  /// Инициализация провайдеров
  void initialize({
    required VehicleProvider vehicleProvider,
    required MaintenanceProvider maintenanceProvider,
    required FuelProvider fuelProvider,
  }) {
    _vehicleProvider = vehicleProvider;
    _maintenanceProvider = maintenanceProvider;
    _fuelProvider = fuelProvider;
    
    // Автоматически загружаем аналитику при инициализации
    loadAnalytics();
  }
  
  /// Загрузка аналитических данных
  Future<void> loadAnalytics({bool forceRefresh = false}) async {
    try {
      _logger.i('Загрузка аналитических данных (forceRefresh: $forceRefresh)');
      _setLoading(true);
      _clearError();
      
      const cacheKey = 'analytics_data';
      
      // Проверяем кэш если не требуется принудительное обновление
      if (!forceRefresh) {
        final cachedData = CacheService.instance.get<AnalyticsData>(cacheKey);
        if (cachedData != null) {
          _analyticsData = cachedData;
          _logger.i('Аналитические данные загружены из кэша');
          _setLoading(false);
          return;
        }
      }
      
      // Проверяем наличие провайдеров
      if (_vehicleProvider == null || _maintenanceProvider == null || _fuelProvider == null) {
        throw Exception('Провайдеры не инициализированы');
      }
      
      // Вычисляем аналитические данные
      _analyticsData = await _calculateAnalytics();
      
      // Сохраняем в кэш
      CacheService.instance.put(cacheKey, _analyticsData!, ttl: const Duration(minutes: 15));
      
      _logger.i('Аналитические данные успешно загружены');
    } catch (e) {
      _logger.e('Ошибка загрузки аналитических данных: $e');
      _setError('Не удалось загрузить аналитику: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  
  /// Вычисление аналитических данных
  Future<AnalyticsData> _calculateAnalytics() async {
    final vehicles = _vehicleProvider!.vehicles;
    final maintenanceRecords = _maintenanceProvider!.records;
    final fuelRecords = _fuelProvider!.fuelRecords;
    
    // Общая статистика по автомобилям
    final vehicleStats = VehicleStatistics(
      totalVehicles: vehicles.length,
      averageAge: _calculateAverageAge(vehicles),
      totalMileage: _calculateTotalMileage(vehicles),
      averageMileage: _calculateAverageMileage(vehicles),
      mostPopularMake: _getMostPopularMake(vehicles),
      newestVehicleYear: vehicles.isNotEmpty ? vehicles.map((v) => v.year).reduce((a, b) => a > b ? a : b) : 0,
      oldestVehicleYear: vehicles.isNotEmpty ? vehicles.map((v) => v.year).reduce((a, b) => a < b ? a : b) : 0,
    );
    
    // Статистика по топливу
    final fuelStats = FuelStatistics(
      totalRecords: fuelRecords.length,
      totalLiters: _calculateTotalLiters(fuelRecords),
      totalCost: _calculateTotalFuelCost(fuelRecords),
      averageCostPerLiter: _calculateAverageCostPerLiter(fuelRecords),
      averageConsumption: _calculateAverageConsumption(fuelRecords, vehicles),
      monthlySpending: _calculateMonthlyFuelSpending(fuelRecords),
    );
    
    // Статистика по обслуживанию
    final maintenanceStats = MaintenanceStatistics(
      totalRecords: maintenanceRecords.length,
      totalCost: _calculateTotalMaintenanceCost(maintenanceRecords),
      averageCostPerService: _calculateAverageMaintenanceCost(maintenanceRecords),
      mostCommonService: _getMostCommonService(maintenanceRecords),
      monthlySpending: _calculateMonthlyMaintenanceSpending(maintenanceRecords),
      servicesByType: _getServicesByType(maintenanceRecords),
    );
    
    // Общие финансовые метрики
    final financialStats = FinancialStatistics(
      totalSpending: fuelStats.totalCost + maintenanceStats.totalCost,
      monthlyAverageSpending: _calculateMonthlyAverageSpending(fuelStats.monthlySpending, maintenanceStats.monthlySpending),
      fuelCostPercentage: _calculateFuelCostPercentage(fuelStats.totalCost, maintenanceStats.totalCost),
      maintenanceCostPercentage: _calculateMaintenanceCostPercentage(fuelStats.totalCost, maintenanceStats.totalCost),
    );
    
    return AnalyticsData(
      vehicleStatistics: vehicleStats,
      fuelStatistics: fuelStats,
      maintenanceStatistics: maintenanceStats,
      financialStatistics: financialStats,
      lastUpdated: DateTime.now(),
    );
  }
  
  // === МЕТОДЫ ВЫЧИСЛЕНИЯ СТАТИСТИКИ ===
  
  double _calculateAverageAge(List vehicles) {
    if (vehicles.isEmpty) return 0;
    final currentYear = DateTime.now().year;
    final totalAge = vehicles.fold<int>(0, (sum, v) => sum + (currentYear - v.year as int));
    return totalAge / vehicles.length;
  }
  
  int _calculateTotalMileage(List vehicles) {
    return vehicles.fold<int>(0, (sum, v) => sum + (v.currentMileage as int));
  }
  
  double _calculateAverageMileage(List vehicles) {
    if (vehicles.isEmpty) return 0;
    return _calculateTotalMileage(vehicles) / vehicles.length;
  }
  
  String? _getMostPopularMake(List vehicles) {
    if (vehicles.isEmpty) return null;
    
    final makeCount = <String, int>{};
    for (final vehicle in vehicles) {
      makeCount[vehicle.make] = (makeCount[vehicle.make] ?? 0) + 1;
    }
    
    return makeCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }
  
  double _calculateTotalLiters(List fuelRecords) {
    return fuelRecords.fold<double>(0, (sum, record) => sum + record.liters);
  }
  
  double _calculateTotalFuelCost(List fuelRecords) {
    return fuelRecords.fold<double>(0, (sum, record) => sum + record.totalCost);
  }
  
  double _calculateAverageCostPerLiter(List fuelRecords) {
    if (fuelRecords.isEmpty) return 0;
    final totalCost = _calculateTotalFuelCost(fuelRecords);
    final totalLiters = _calculateTotalLiters(fuelRecords);
    return totalLiters > 0 ? totalCost / totalLiters : 0;
  }
  
  double _calculateAverageConsumption(List fuelRecords, List vehicles) {
    // Упрощенный расчет - среднее потребление на 100км
    if (fuelRecords.isEmpty || vehicles.isEmpty) return 0;
    
    final totalLiters = _calculateTotalLiters(fuelRecords);
    final totalMileage = _calculateTotalMileage(vehicles);
    
    return totalMileage > 0 ? (totalLiters / totalMileage) * 100 : 0;
  }
  
  Map<String, double> _calculateMonthlyFuelSpending(List fuelRecords) {
    final monthlySpending = <String, double>{};
    
    for (final record in fuelRecords) {
      final monthKey = '${record.date.year}-${record.date.month.toString().padLeft(2, '0')}';
      monthlySpending[monthKey] = (monthlySpending[monthKey] ?? 0) + record.totalCost;
    }
    
    return monthlySpending;
  }
  
  double _calculateTotalMaintenanceCost(List maintenanceRecords) {
    return maintenanceRecords.fold<double>(0, (sum, record) => sum + (record.cost ?? 0));
  }
  
  double _calculateAverageMaintenanceCost(List maintenanceRecords) {
    if (maintenanceRecords.isEmpty) return 0;
    return _calculateTotalMaintenanceCost(maintenanceRecords) / maintenanceRecords.length;
  }
  
  String? _getMostCommonService(List maintenanceRecords) {
    if (maintenanceRecords.isEmpty) return null;
    
    final serviceCount = <String, int>{};
    for (final record in maintenanceRecords) {
      serviceCount[record.serviceType] = (serviceCount[record.serviceType] ?? 0) + 1;
    }
    
    return serviceCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }
  
  Map<String, double> _calculateMonthlyMaintenanceSpending(List maintenanceRecords) {
    final monthlySpending = <String, double>{};
    
    for (final record in maintenanceRecords) {
      final monthKey = '${record.serviceDate.year}-${record.serviceDate.month.toString().padLeft(2, '0')}';
      monthlySpending[monthKey] = (monthlySpending[monthKey] ?? 0) + (record.cost ?? 0);
    }
    
    return monthlySpending;
  }
  
  Map<String, int> _getServicesByType(List maintenanceRecords) {
    final servicesByType = <String, int>{};
    
    for (final record in maintenanceRecords) {
      servicesByType[record.serviceType] = (servicesByType[record.serviceType] ?? 0) + 1;
    }
    
    return servicesByType;
  }
  
  double _calculateMonthlyAverageSpending(Map<String, double> fuelSpending, Map<String, double> maintenanceSpending) {
    final allMonths = {...fuelSpending.keys, ...maintenanceSpending.keys};
    if (allMonths.isEmpty) return 0;
    
    double totalSpending = 0;
    for (final month in allMonths) {
      totalSpending += (fuelSpending[month] ?? 0) + (maintenanceSpending[month] ?? 0);
    }
    
    return totalSpending / allMonths.length;
  }
  
  double _calculateFuelCostPercentage(double fuelCost, double maintenanceCost) {
    final total = fuelCost + maintenanceCost;
    return total > 0 ? (fuelCost / total) * 100 : 0;
  }
  
  double _calculateMaintenanceCostPercentage(double fuelCost, double maintenanceCost) {
    final total = fuelCost + maintenanceCost;
    return total > 0 ? (maintenanceCost / total) * 100 : 0;
  }
  
  // === УПРАВЛЕНИЕ СОСТОЯНИЕМ ===
  
  void _setLoading(bool loading) {
    _isLoading = loading;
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
    await loadAnalytics(forceRefresh: true);
  }
  
  /// Очистка кэша аналитики
  void invalidateCache() {
    CacheService.instance.remove('analytics_data');
    _logger.d('Кэш аналитики очищен');
  }
  
  @override
  void dispose() {
    _logger.d('AnalyticsProvider disposed');
    super.dispose();
  }
}