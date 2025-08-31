import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/analytics_data.dart';

/// Виджет обзора статистики
/// 
/// Отображает ключевые метрики в компактном формате
class StatsOverviewWidget extends StatelessWidget {
  final AnalyticsData data;
  
  const StatsOverviewWidget({
    super.key,
    required this.data,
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Общая статистика',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.analytics,
                      color: AppTheme.infoColor,
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                if (constraints.isTablet || constraints.isDesktop)
                  _buildWideLayout(context)
                else
                  _buildCompactLayout(context),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Широкий макет для планшетов и десктопа
  Widget _buildWideLayout(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Автомобили',
                '${data.vehicleStatistics.totalVehicles}',
                'шт',
                Icons.directions_car,
                AppTheme.vehiclesColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                'Общий пробег',
                NumberFormat('#,###', 'ru').format(data.vehicleStatistics.totalMileage),
                'км',
                Icons.speed,
                AppTheme.infoColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                'Заправок',
                '${data.fuelStatistics.totalRecords}',
                'раз',
                Icons.local_gas_station,
                AppTheme.fuelColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                'Обслуживание',
                '${data.maintenanceStatistics.totalRecords}',
                'раз',
                Icons.build,
                AppTheme.maintenanceColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Средний возраст',
                data.vehicleStatistics.averageAge.toStringAsFixed(1),
                'лет',
                Icons.calendar_today,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                'Общие расходы',
                NumberFormat('#,###', 'ru').format(data.financialStatistics.totalSpending),
                '₽',
                Icons.account_balance_wallet,
                Colors.red,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                'Средний расход',
                data.fuelStatistics.averageConsumption.toStringAsFixed(1),
                'л/100км',
                Icons.trending_down,
                Colors.green,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                'В месяц',
                NumberFormat('#,###', 'ru').format(data.financialStatistics.monthlyAverageSpending),
                '₽',
                Icons.calendar_month,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Компактный макет для мобильных устройств
  Widget _buildCompactLayout(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Автомобили',
                '${data.vehicleStatistics.totalVehicles}',
                'шт',
                Icons.directions_car,
                AppTheme.vehiclesColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Заправок',
                '${data.fuelStatistics.totalRecords}',
                'раз',
                Icons.local_gas_station,
                AppTheme.fuelColor,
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
                'Обслуживание',
                '${data.maintenanceStatistics.totalRecords}',
                'раз',
                Icons.build,
                AppTheme.maintenanceColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Общие расходы',
                NumberFormat('#,###', 'ru').format(data.financialStatistics.totalSpending),
                '₽',
                Icons.account_balance_wallet,
                Colors.red,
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
                'Пробег',
                NumberFormat('#,###', 'ru').format(data.vehicleStatistics.totalMileage),
                'км',
                Icons.speed,
                AppTheme.infoColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'В месяц',
                NumberFormat('#,###', 'ru').format(data.financialStatistics.monthlyAverageSpending),
                '₽',
                Icons.calendar_month,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Создание карточки статистики
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    String unit,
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
                size: 20,
              ),
              Text(
                unit,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}