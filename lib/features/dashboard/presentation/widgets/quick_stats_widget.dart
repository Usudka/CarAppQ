import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart';
import '../../../fuel/presentation/providers/fuel_provider.dart';

/// Виджет быстрой статистики для главного экрана
/// 
/// Отображает ключевые метрики в компактном формате
class QuickStatsWidget extends StatelessWidget {
  const QuickStatsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        final isWideScreen = ResponsiveUtils.isTablet(context) || 
                           ResponsiveUtils.isDesktop(context);
        
        return Container(
          margin: const EdgeInsets.all(16),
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
                Text(
                  'Быстрая статистика',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                isWideScreen
                    ? _buildWideLayout(context)
                    : _buildCompactLayout(context),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Широкий макет для планшетов и десктопа
  Widget _buildWideLayout(BuildContext context) {
    return Consumer3<VehicleProvider, MaintenanceProvider, FuelProvider>(
      builder: (context, vehicleProvider, maintenanceProvider, fuelProvider, child) {
        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Автомобили',
                vehicleProvider.vehicleCount.toString(),
                Icons.directions_car,
                AppTheme.vehiclesColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Обслуживание',
                maintenanceProvider.records.length.toString(),
                Icons.build,
                AppTheme.maintenanceColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Заправки',
                fuelProvider.fuelRecords.length.toString(),
                Icons.local_gas_station,
                AppTheme.fuelColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Напоминания',
                _calculateReminders(vehicleProvider).toString(),
                Icons.notifications,
                AppTheme.warningColor,
              ),
            ),
          ],
        );
      },
    );
  }

  /// Компактный макет для мобильных устройств
  Widget _buildCompactLayout(BuildContext context) {
    return Consumer3<VehicleProvider, MaintenanceProvider, FuelProvider>(
      builder: (context, vehicleProvider, maintenanceProvider, fuelProvider, child) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Автомобили',
                    vehicleProvider.vehicleCount.toString(),
                    Icons.directions_car,
                    AppTheme.vehiclesColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Обслуживание',
                    maintenanceProvider.records.length.toString(),
                    Icons.build,
                    AppTheme.maintenanceColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Заправки',
                    fuelProvider.fuelRecords.length.toString(),
                    Icons.local_gas_station,
                    AppTheme.fuelColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Напоминания',
                    _calculateReminders(vehicleProvider).toString(),
                    Icons.notifications,
                    AppTheme.warningColor,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Создание карточки статистики
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Вычисление количества напоминаний
  int _calculateReminders(VehicleProvider vehicleProvider) {
    // Простая логика: каждый автомобиль может иметь 1-2 напоминания
    final vehicleCount = vehicleProvider.vehicleCount;
    if (vehicleCount == 0) return 0;
    return (vehicleCount * 1.5).round();
  }
}