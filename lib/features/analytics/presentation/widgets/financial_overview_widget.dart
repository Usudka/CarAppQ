import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/analytics_data.dart';

/// Виджет финансового обзора
/// 
/// Отображает распределение расходов и финансовые метрики
class FinancialOverviewWidget extends StatelessWidget {
  final AnalyticsData data;
  
  const FinancialOverviewWidget({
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
                      'Финансовый обзор',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.account_balance_wallet,
                      color: Colors.green,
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

  /// Широкий макет
  Widget _buildWideLayout(BuildContext context) {
    return Row(
      children: [
        // Диаграмма распределения расходов
        Expanded(
          flex: 2,
          child: _buildExpenseDistribution(context),
        ),
        const SizedBox(width: 24),
        // Детальная информация
        Expanded(
          flex: 3,
          child: _buildFinancialDetails(context),
        ),
      ],
    );
  }

  /// Компактный макет
  Widget _buildCompactLayout(BuildContext context) {
    return Column(
      children: [
        _buildExpenseDistribution(context),
        const SizedBox(height: 20),
        _buildFinancialDetails(context),
      ],
    );
  }

  /// Распределение расходов (упрощенная диаграмма)
  Widget _buildExpenseDistribution(BuildContext context) {
    final fuelPercentage = data.financialStatistics.fuelCostPercentage;
    final maintenancePercentage = data.financialStatistics.maintenanceCostPercentage;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Распределение расходов',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        // Визуальная полоса распределения
        Container(
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Row(
              children: [
                if (fuelPercentage > 0)
                  Expanded(
                    flex: (fuelPercentage * 100).round(),
                    child: Container(
                      color: AppTheme.fuelColor,
                      child: Center(
                        child: Text(
                          '${fuelPercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (maintenancePercentage > 0)
                  Expanded(
                    flex: (maintenancePercentage * 100).round(),
                    child: Container(
                      color: AppTheme.maintenanceColor,
                      child: Center(
                        child: Text(
                          '${maintenancePercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Легенда
        Row(
          children: [
            _buildLegendItem(
              'Топливо',
              AppTheme.fuelColor,
              '${NumberFormat('#,###', 'ru').format(data.fuelStatistics.totalCost)} ₽',
            ),
            const SizedBox(width: 16),
            _buildLegendItem(
              'Обслуживание',
              AppTheme.maintenanceColor,
              '${NumberFormat('#,###', 'ru').format(data.maintenanceStatistics.totalCost)} ₽',
            ),
          ],
        ),
      ],
    );
  }

  /// Элемент легенды
  Widget _buildLegendItem(String label, Color color, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Детальная финансовая информация
  Widget _buildFinancialDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Финансовые показатели',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        _buildFinancialRow(
          'Общие затраты',
          '${NumberFormat('#,###', 'ru').format(data.financialStatistics.totalSpending)} ₽',
          Icons.account_balance_wallet,
          Colors.red,
        ),
        
        const SizedBox(height: 12),
        
        _buildFinancialRow(
          'В месяц в среднем',
          '${NumberFormat('#,###', 'ru').format(data.financialStatistics.monthlyAverageSpending)} ₽',
          Icons.calendar_month,
          Colors.blue,
        ),
        
        const SizedBox(height: 12),
        
        _buildFinancialRow(
          'Стоимость за литр',
          '${data.fuelStatistics.averageCostPerLiter.toStringAsFixed(2)} ₽/л',
          Icons.local_gas_station,
          AppTheme.fuelColor,
        ),
        
        const SizedBox(height: 12),
        
        _buildFinancialRow(
          'За обслуживание',
          '${data.maintenanceStatistics.averageCostPerService.toStringAsFixed(0)} ₽',
          Icons.build,
          AppTheme.maintenanceColor,
        ),
        
        if (data.vehicleStatistics.totalVehicles > 0) ...[
          const SizedBox(height: 12),
          _buildFinancialRow(
            'На автомобиль',
            '${(data.financialStatistics.totalSpending / data.vehicleStatistics.totalVehicles).toStringAsFixed(0)} ₽',
            Icons.directions_car,
            AppTheme.vehiclesColor,
          ),
        ],
      ],
    );
  }

  /// Строка финансовой информации
  Widget _buildFinancialRow(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}