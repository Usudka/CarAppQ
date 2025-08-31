import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart';

/// Виджет прогресса техобслуживания
/// 
/// Показывает индикаторы прогресса для ключевых видов обслуживания
class MaintenanceProgressWidget extends StatelessWidget {
  const MaintenanceProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Прогресс техобслуживания',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.build_circle,
                      color: AppTheme.maintenanceColor,
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Consumer2<VehicleProvider, MaintenanceProvider>(
                  builder: (context, vehicleProvider, maintenanceProvider, child) {
                    if (vehicleProvider.vehicleCount == 0) {
                      return _buildEmptyState(context);
                    }
                    
                    return Column(
                      children: [
                        _buildProgressItem(
                          context,
                          'Замена масла',
                          Icons.oil_barrel,
                          _calculateOilChangeProgress(vehicleProvider, maintenanceProvider),
                          AppTheme.warningColor,
                        ),
                        const SizedBox(height: 16),
                        _buildProgressItem(
                          context,
                          'Техосмотр',
                          Icons.assignment_turned_in,
                          _calculateInspectionProgress(vehicleProvider, maintenanceProvider),
                          AppTheme.maintenanceColor,
                        ),
                        const SizedBox(height: 16),
                        _buildProgressItem(
                          context,
                          'Общее обслуживание',
                          Icons.build,
                          _calculateOverallProgress(vehicleProvider, maintenanceProvider),
                          AppTheme.primaryColor,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Пустое состояние
  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.directions_car_outlined,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            'Добавьте автомобили для отслеживания техобслуживания',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Создание элемента прогресса
  Widget _buildProgressItem(
    BuildContext context,
    String title,
    IconData icon,
    double progress,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: color.withOpacity(0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }

  /// Расчет прогресса замены масла
  double _calculateOilChangeProgress(VehicleProvider vehicleProvider, MaintenanceProvider maintenanceProvider) {
    final vehicleCount = vehicleProvider.vehicleCount;
    if (vehicleCount == 0) return 0.0;
    
    // Простая логика: считаем что 30% автомобилей нуждаются в замене масла
    final needOilChange = (vehicleCount * 0.3).round();
    final completed = maintenanceProvider.records
        .where((record) => record.serviceType.toLowerCase().contains('масло'))
        .length;
    
    if (needOilChange == 0) return 1.0;
    return (completed / needOilChange).clamp(0.0, 1.0);
  }

  /// Расчет прогресса техосмотра
  double _calculateInspectionProgress(VehicleProvider vehicleProvider, MaintenanceProvider maintenanceProvider) {
    final vehicleCount = vehicleProvider.vehicleCount;
    if (vehicleCount == 0) return 0.0;
    
    // Простая логика: каждый автомобиль должен проходить техосмотр раз в год
    final currentYear = DateTime.now().year;
    final inspectionsThisYear = maintenanceProvider.records
        .where((record) => 
            record.serviceType.toLowerCase().contains('техосмотр') &&
            record.serviceDate.year == currentYear)
        .length;
    
    return (inspectionsThisYear / vehicleCount).clamp(0.0, 1.0);
  }

  /// Расчет общего прогресса
  double _calculateOverallProgress(VehicleProvider vehicleProvider, MaintenanceProvider maintenanceProvider) {
    final vehicleCount = vehicleProvider.vehicleCount;
    if (vehicleCount == 0) return 0.0;
    
    // Общий прогресс основан на количестве записей обслуживания на автомобиль
    final totalRecords = maintenanceProvider.records.length;
    final averageRecords = totalRecords / vehicleCount;
    
    // Предполагаем, что 6 записей в год - это хороший показатель
    return (averageRecords / 6).clamp(0.0, 1.0);
  }
}