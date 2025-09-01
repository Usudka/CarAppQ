import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/analytics_data.dart';
import '../../../vehicles/data/models/vehicle.dart';
import '../../../fuel/data/models/fuel_record.dart';
import '../../../maintenance/data/models/maintenance_record.dart';

/// Виджет анализа эффективности автомобилей
/// 
/// Отображает сравнительную эффективность автомобилей по различным метрикам
class VehicleEfficiencyWidget extends StatelessWidget {
  final AnalyticsData data;
  final List<Vehicle> vehicles;
  final List<FuelRecord> fuelRecords;
  final List<MaintenanceRecord> maintenanceRecords;
  
  const VehicleEfficiencyWidget({
    super.key,
    required this.data,
    required this.vehicles,
    required this.fuelRecords,
    required this.maintenanceRecords,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.speed, color: AppTheme.vehiclesColor, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Эффективность автомобилей',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                _buildEfficiencyMetrics(context, constraints),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Метрики эффективности
  Widget _buildEfficiencyMetrics(BuildContext context, ResponsiveConstraints constraints) {
    final efficiencyData = _calculateVehicleEfficiency();
    
    if (efficiencyData.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text(
            'Недостаточно данных для анализа эффективности',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }
    
    // Сортируем по общей эффективности (чем меньше значение, тем эффективнее)
    efficiencyData.sort((a, b) => a.totalCostPerThousandKm.compareTo(b.totalCostPerThousandKm));
    
    return Column(
      children: [
        if (constraints.isTablet || constraints.isDesktop)
          _buildWideLayout(context, efficiencyData)
        else
          _buildCompactLayout(context, efficiencyData),
      ],
    );
  }

  /// Широкий макет
  Widget _buildWideLayout(BuildContext context, List<VehicleEfficiencyData> efficiencyData) {
    return Column(
      children: efficiencyData.map((data) => _buildEfficiencyRow(
        context,
        data.vehicleName,
        data.fuelEfficiency,
        data.maintenanceCostPerThousandKm,
        data.totalCostPerThousandKm,
        data.totalMileage,
        efficiencyData.indexOf(data) + 1,
        efficiencyData.length,
      )).toList(),
    );
  }

  /// Компактный макет
  Widget _buildCompactLayout(BuildContext context, List<VehicleEfficiencyData> efficiencyData) {
    return Column(
      children: efficiencyData.take(5).map((data) => _buildEfficiencyRow(
        context,
        data.vehicleName,
        data.fuelEfficiency,
        data.maintenanceCostPerThousandKm,
        data.totalCostPerThousandKm,
        data.totalMileage,
        efficiencyData.indexOf(data) + 1,
        efficiencyData.length,
      )).toList(),
    );
  }

  /// Строка эффективности
  Widget _buildEfficiencyRow(
    BuildContext context,
    String vehicleName,
    double fuelEfficiency,
    double maintenanceCost,
    double totalCost,
    int mileage,
    int rank,
    int total,
  ) {
    final isBest = rank == 1;
    final isWorst = rank == total;
    final color = isBest ? Colors.green : isWorst ? Colors.red : AppTheme.primaryColor;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Рейтинг
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // Название автомобиля
              Expanded(
                child: Text(
                  vehicleName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              
              // Общая эффективность
              Text(
                '${NumberFormat('#,###.##', 'ru').format(totalCost)} ₽/1000км',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Детали
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Расход: ${NumberFormat('#,###.##', 'ru').format(fuelEfficiency)} л/100км',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'Пробег: ${NumberFormat('#,###', 'ru').format(mileage)} км',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                'ТО: ${NumberFormat('#,###.##', 'ru').format(maintenanceCost)} ₽/1000км',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Расчет эффективности автомобилей
  List<VehicleEfficiencyData> _calculateVehicleEfficiency() {
    final efficiencyData = <VehicleEfficiencyData>[];
    
    for (final vehicle in vehicles) {
      // Получаем записи по конкретному автомобилю
      final vehicleFuelRecords = fuelRecords.where((record) => record.vehicleId == vehicle.id).toList();
      final vehicleMaintenanceRecords = maintenanceRecords.where((record) => record.vehicleId == vehicle.id).toList();
      
      if (vehicleFuelRecords.isEmpty && vehicleMaintenanceRecords.isEmpty) {
        continue;
      }
      
      // Расчет эффективности по топливу
      double fuelEfficiency = 0;
      if (vehicleFuelRecords.isNotEmpty) {
        final totalLiters = vehicleFuelRecords.fold<double>(0, (sum, record) => sum + record.liters);
        final totalMileage = vehicle.currentMileage.toDouble();
        fuelEfficiency = totalMileage > 0 ? (totalLiters / totalMileage) * 100 : 0;
      }
      
      // Расчет стоимости обслуживания на 1000 км
      double maintenanceCostPerThousandKm = 0;
      if (vehicleMaintenanceRecords.isNotEmpty && vehicle.currentMileage > 0) {
        final totalMaintenanceCost = vehicleMaintenanceRecords.fold<double>(0, (sum, record) => sum + (record.cost ?? 0));
        maintenanceCostPerThousandKm = (totalMaintenanceCost / vehicle.currentMileage) * 1000;
      }
      
      // Общая стоимость на 1000 км
      double totalCostPerThousandKm = fuelEfficiency * 50 + maintenanceCostPerThousandKm; // Примерная стоимость топлива 50₽/л
      
      efficiencyData.add(VehicleEfficiencyData(
        vehicleId: vehicle.id.toString(),
        vehicleName: '${vehicle.make} ${vehicle.model}',
        fuelEfficiency: fuelEfficiency,
        maintenanceCostPerThousandKm: maintenanceCostPerThousandKm,
        totalCostPerThousandKm: totalCostPerThousandKm,
        totalMileage: vehicle.currentMileage,
      ));
    }
    
    return efficiencyData;
  }
}

/// Данные эффективности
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