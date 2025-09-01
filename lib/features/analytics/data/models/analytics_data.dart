/// Модели данных для аналитики приложения CarAppQ

/// Основной класс аналитических данных
class AnalyticsData {
  final VehicleStatistics vehicleStatistics;
  final FuelStatistics fuelStatistics;
  final MaintenanceStatistics maintenanceStatistics;
  final FinancialStatistics financialStatistics;
  final DateTime lastUpdated;
  
  const AnalyticsData({
    required this.vehicleStatistics,
    required this.fuelStatistics,
    required this.maintenanceStatistics,
    required this.financialStatistics,
    required this.lastUpdated,
  });
}

/// Статистика по автомобилям
class VehicleStatistics {
  final int totalVehicles;
  final double averageAge;
  final int totalMileage;
  final double averageMileage;
  final String? mostPopularMake;
  final int newestVehicleYear;
  final int oldestVehicleYear;
  
  const VehicleStatistics({
    required this.totalVehicles,
    required this.averageAge,
    required this.totalMileage,
    required this.averageMileage,
    this.mostPopularMake,
    required this.newestVehicleYear,
    required this.oldestVehicleYear,
  });
}

/// Статистика по топливу
class FuelStatistics {
  final int totalRecords;
  final double totalLiters;
  final double totalCost;
  final double averageCostPerLiter;
  final double averageConsumption; // л/100км
  final Map<String, double> monthlySpending;
  
  const FuelStatistics({
    required this.totalRecords,
    required this.totalLiters,
    required this.totalCost,
    required this.averageCostPerLiter,
    required this.averageConsumption,
    required this.monthlySpending,
  });
}

/// Статистика по техобслуживанию
class MaintenanceStatistics {
  final int totalRecords;
  final double totalCost;
  final double averageCostPerService;
  final String? mostCommonService;
  final Map<String, double> monthlySpending;
  final Map<String, int> servicesByType;
  
  const MaintenanceStatistics({
    required this.totalRecords,
    required this.totalCost,
    required this.averageCostPerService,
    this.mostCommonService,
    required this.monthlySpending,
    required this.servicesByType,
  });
}

/// Финансовая статистика
class FinancialStatistics {
  final double totalSpending;
  final double monthlyAverageSpending;
  final double fuelCostPercentage;
  final double maintenanceCostPercentage;
  
  const FinancialStatistics({
    required this.totalSpending,
    required this.monthlyAverageSpending,
    required this.fuelCostPercentage,
    required this.maintenanceCostPercentage,
  });
}

/// Данные для графиков
class ChartData {
  final String label;
  final double value;
  final DateTime? date;
  
  const ChartData({
    required this.label,
    required this.value,
    this.date,
  });
}

/// Трендовые данные
class TrendData {
  final List<ChartData> fuelConsumptionTrend;
  final List<ChartData> maintenanceCostTrend;
  final List<ChartData> monthlySpendingTrend;
  
  const TrendData({
    required this.fuelConsumptionTrend,
    required this.maintenanceCostTrend,
    required this.monthlySpendingTrend,
  });
}

/// Данные эффективности автомобиля
class VehicleEfficiencyData {
  final String vehicleId;
  final String vehicleName;
  final double fuelEfficiency; // л/100км
  final double maintenanceCostPerThousandKm; // ₽/1000км
  final double totalCostPerThousandKm; // ₽/1000км
  final int totalMileage;
  
  const VehicleEfficiencyData({
    required this.vehicleId,
    required this.vehicleName,
    required this.fuelEfficiency,
    required this.maintenanceCostPerThousandKm,
    required this.totalCostPerThousandKm,
    required this.totalMileage,
  });
}

/// Период для аналитики
enum AnalyticsPeriod {
  week,
  month,
  quarter,
  year,
  all,
}

extension AnalyticsPeriodExtension on AnalyticsPeriod {
  String get displayName {
    switch (this) {
      case AnalyticsPeriod.week:
        return 'Неделя';
      case AnalyticsPeriod.month:
        return 'Месяц';
      case AnalyticsPeriod.quarter:
        return 'Квартал';
      case AnalyticsPeriod.year:
        return 'Год';
      case AnalyticsPeriod.all:
        return 'Всё время';
    }
  }
  
  Duration get duration {
    switch (this) {
      case AnalyticsPeriod.week:
        return const Duration(days: 7);
      case AnalyticsPeriod.month:
        return const Duration(days: 30);
      case AnalyticsPeriod.quarter:
        return const Duration(days: 90);
      case AnalyticsPeriod.year:
        return const Duration(days: 365);
      case AnalyticsPeriod.all:
        return const Duration(days: 365 * 10); // 10 лет
    }
  }
}