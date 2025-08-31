import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/analytics_data.dart';

/// Виджет секции графиков
/// 
/// Отображает различные графики и диаграммы
class ChartsSectionWidget extends StatelessWidget {
  final AnalyticsData data;
  final AnalyticsPeriod period;
  final bool showDetailed;
  
  const ChartsSectionWidget({
    super.key,
    required this.data,
    required this.period,
    this.showDetailed = false,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            // Графики месячных трат
            _buildMonthlySpendingChart(context, constraints),
            
            if (showDetailed) ...[
              const SizedBox(height: 16),
              
              // Детальные графики
              _buildDetailedCharts(context, constraints),
            ],
          ],
        );
      },
    );
  }

  /// График месячных трат
  Widget _buildMonthlySpendingChart(BuildContext context, ResponsiveConstraints constraints) {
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
                  'Месячные расходы',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(
                  Icons.trending_up,
                  color: AppTheme.infoColor,
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Упрощенная визуализация трендов
            _buildSimpleChart(context, _getCombinedMonthlyData()),
          ],
        ),
      ),
    );
  }

  /// Детальные графики
  Widget _buildDetailedCharts(BuildContext context, ResponsiveConstraints constraints) {
    return Column(
      children: [
        // График распределения услуг
        if (data.maintenanceStatistics.servicesByType.isNotEmpty)
          _buildServicesDistributionChart(context),
        
        const SizedBox(height: 16),
        
        // Сравнительные графики
        _buildComparisonCharts(context, constraints),
      ],
    );
  }

  /// Упрощенный график (гистограмма)
  Widget _buildSimpleChart(BuildContext context, List<ChartData> chartData) {
    if (chartData.isEmpty) {
      return const Center(
        child: Text('Недостаточно данных для графика'),
      );
    }

    final maxValue = chartData.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    
    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: chartData.map((data) => _buildChartBar(
          context,
          data.label,
          data.value,
          maxValue,
        )).toList(),
      ),
    );
  }

  /// Столбец графика
  Widget _buildChartBar(BuildContext context, String label, double value, double maxValue) {
    final percentage = maxValue > 0 ? value / maxValue : 0;
    
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Значение над столбцом
            Text(
              NumberFormat('#,###', 'ru').format(value),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            
            // Столбец
            Container(
              width: double.infinity,
              height: (150 * percentage).toDouble(),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryColor.withOpacity(0.7),
                  ],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Подпись
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// График распределения услуг
  Widget _buildServicesDistributionChart(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Распределение услуг',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Список услуг с индикаторами
            ...data.maintenanceStatistics.servicesByType.entries
                .take(5)
                .map((entry) => _buildServiceRow(
                  context,
                  entry.key,
                  entry.value,
                  data.maintenanceStatistics.totalRecords,
                )),
          ],
        ),
      ),
    );
  }

  /// Строка услуги
  Widget _buildServiceRow(BuildContext context, String service, int count, int total) {
    final percentage = total > 0 ? (count / total) * 100 : 0;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  service,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Text('$count (${percentage.toStringAsFixed(1)}%)'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.maintenanceColor),
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  /// Сравнительные графики
  Widget _buildComparisonCharts(BuildContext context, ResponsiveConstraints constraints) {
    return Row(
      children: [
        Expanded(
          child: _buildAverageConsumptionCard(context),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildCostEfficiencyCard(context),
        ),
      ],
    );
  }

  /// Карточка среднего расхода
  Widget _buildAverageConsumptionCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_down, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Расход топлива',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${data.fuelStatistics.averageConsumption.toStringAsFixed(1)}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            Text(
              'л/100км',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Карточка эффективности затрат
  Widget _buildCostEfficiencyCard(BuildContext context) {
    final costPerKm = data.vehicleStatistics.totalMileage > 0
        ? data.financialStatistics.totalSpending / data.vehicleStatistics.totalMileage
        : 0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.monetization_on, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Стоимость км',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              costPerKm.toStringAsFixed(2),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            Text(
              '₽/км',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Получение объединенных месячных данных
  List<ChartData> _getCombinedMonthlyData() {
    final fuelData = data.fuelStatistics.monthlySpending;
    final maintenanceData = data.maintenanceStatistics.monthlySpending;
    
    final allMonths = {...fuelData.keys, ...maintenanceData.keys}.toList()
      ..sort();
    
    return allMonths.take(6).map((month) {
      final fuelCost = fuelData[month] ?? 0;
      final maintenanceCost = maintenanceData[month] ?? 0;
      final total = fuelCost + maintenanceCost;
      
      // Преобразуем формат месяца для отображения
      final monthParts = month.split('-');
      final monthName = monthParts.length == 2 
          ? '${monthParts[1]}.${monthParts[0].substring(2)}'
          : month;
      
      return ChartData(
        label: monthName,
        value: total,
      );
    }).toList();
  }
}