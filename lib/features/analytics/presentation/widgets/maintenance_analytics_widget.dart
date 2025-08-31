import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/analytics_data.dart';

/// Виджет детальной аналитики по техобслуживанию
/// 
/// Отображает подробную статистику расходов на техобслуживание
class MaintenanceAnalyticsWidget extends StatelessWidget {
  final AnalyticsData data;
  final AnalyticsPeriod period;
  
  const MaintenanceAnalyticsWidget({
    super.key,
    required this.data,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            // Основные метрики техобслуживания
            _buildMaintenanceMetricsSection(context, constraints),
            
            const SizedBox(height: 16),
            
            // Распределение по типам услуг
            _buildServiceDistributionSection(context, constraints),
            
            const SizedBox(height: 16),
            
            // График затрат по месяцам
            _buildMonthlyCostsChart(context, constraints),
            
            const SizedBox(height: 16),
            
            // Анализ эффективности
            _buildEfficiencyAnalysis(context, constraints),
          ],
        );
      },
    );
  }

  /// Секция основных метрик
  Widget _buildMaintenanceMetricsSection(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.build, color: AppTheme.maintenanceColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Метрики техобслуживания',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            if (constraints.isTablet || constraints.isDesktop)
              _buildMetricsWideLayout(context)
            else
              _buildMetricsCompactLayout(context),
          ],
        ),
      ),
    );
  }

  /// Широкий макет метрик
  Widget _buildMetricsWideLayout(BuildContext context) {
    final avgInterval = data.maintenanceStatistics.totalRecords > 0 && data.vehicleStatistics.totalVehicles > 0
        ? (365 / (data.maintenanceStatistics.totalRecords / data.vehicleStatistics.totalVehicles))
        : 0;
    
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            context,
            'Всего услуг',
            '${data.maintenanceStatistics.totalRecords}',
            Icons.list_alt,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            context,
            'Общие затраты',
            '${NumberFormat('#,###', 'ru').format(data.maintenanceStatistics.totalCost)} ₽',
            Icons.attach_money,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            context,
            'Средняя стоимость',
            '${data.maintenanceStatistics.averageCostPerService.toStringAsFixed(0)} ₽',
            Icons.trending_up,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            context,
            'Интервал',
            '${avgInterval.toStringAsFixed(0)} дней',
            Icons.schedule,
            Colors.purple,
          ),
        ),
      ],
    );
  }

  /// Компактный макет метрик
  Widget _buildMetricsCompactLayout(BuildContext context) {
    final avgInterval = data.maintenanceStatistics.totalRecords > 0 && data.vehicleStatistics.totalVehicles > 0
        ? (365 / (data.maintenanceStatistics.totalRecords / data.vehicleStatistics.totalVehicles))
        : 0;
    
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                context,
                'Всего услуг',
                '${data.maintenanceStatistics.totalRecords}',
                Icons.list_alt,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                context,
                'Общие затраты',
                '${NumberFormat('#,###', 'ru').format(data.maintenanceStatistics.totalCost)} ₽',
                Icons.attach_money,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                context,
                'Средняя стоимость',
                '${data.maintenanceStatistics.averageCostPerService.toStringAsFixed(0)} ₽',
                Icons.trending_up,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                context,
                'Интервал',
                '${avgInterval.toStringAsFixed(0)} дней',
                Icons.schedule,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Карточка метрики
  Widget _buildMetricCard(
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
              Icon(icon, color: color, size: 20),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Секция распределения услуг
  Widget _buildServiceDistributionSection(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Распределение по типам услуг',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            _buildServicesList(context),
          ],
        ),
      ),
    );
  }

  /// Список услуг
  Widget _buildServicesList(BuildContext context) {
    final services = data.maintenanceStatistics.servicesByType;
    final totalServices = data.maintenanceStatistics.totalRecords;
    
    if (services.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text(
            'Нет данных о видах услуг',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }
    
    // Сортируем услуги по частоте
    final sortedServices = services.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Column(
      children: sortedServices.take(8).map((entry) {
        final percentage = totalServices > 0 ? (entry.value / totalServices) * 100 : 0;
        return _buildServiceRow(context, entry.key, entry.value, percentage.toDouble());
      }).toList(),
    );
  }

  /// Строка услуги
  Widget _buildServiceRow(BuildContext context, String service, int count, double percentage) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
              Row(
                children: [
                  Text('$count раз'),
                  const SizedBox(width: 8),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: AppTheme.maintenanceColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.maintenanceColor),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  /// График месячных затрат
  Widget _buildMonthlyCostsChart(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Затраты по месяцам',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            _buildMonthlyChart(context),
          ],
        ),
      ),
    );
  }

  /// Месячный график
  Widget _buildMonthlyChart(BuildContext context) {
    final monthlyData = _getMonthlyMaintenanceData();
    
    if (monthlyData.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text(
            'Недостаточно данных для отображения графика',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }
    
    final maxValue = monthlyData.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    
    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: monthlyData.map((data) {
          final percentage = maxValue > 0 ? data.value / maxValue : 0;
          return _buildCostBar(context, data.label, data.value, percentage.toDouble());
        }).toList(),
      ),
    );
  }

  /// Столбец затрат
  Widget _buildCostBar(BuildContext context, String month, double cost, double percentage) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Значение
            Text(
              NumberFormat('#,###', 'ru').format(cost),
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
                    AppTheme.maintenanceColor,
                    AppTheme.maintenanceColor.withOpacity(0.7),
                  ],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Подпись месяца
            Text(
              month,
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

  /// Анализ эффективности
  Widget _buildEfficiencyAnalysis(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Анализ эффективности',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            _buildEfficiencyMetrics(context),
          ],
        ),
      ),
    );
  }

  /// Метрики эффективности
  Widget _buildEfficiencyMetrics(BuildContext context) {
    final costPerVehicle = data.vehicleStatistics.totalVehicles > 0
        ? data.maintenanceStatistics.totalCost / data.vehicleStatistics.totalVehicles
        : 0;
    
    final costPerKm = data.vehicleStatistics.totalMileage > 0
        ? data.maintenanceStatistics.totalCost / data.vehicleStatistics.totalMileage
        : 0;
    
    final servicesPerVehicle = data.vehicleStatistics.totalVehicles > 0
        ? data.maintenanceStatistics.totalRecords / data.vehicleStatistics.totalVehicles
        : 0;
    
    return Column(
      children: [
        _buildEfficiencyRow(
          'Затраты на автомобиль',
          '${NumberFormat('#,###', 'ru').format(costPerVehicle)} ₽',
          Icons.directions_car,
          AppTheme.vehiclesColor,
          'В среднем за весь период',
        ),
        const SizedBox(height: 16),
        _buildEfficiencyRow(
          'Стоимость за километр',
          '${costPerKm.toStringAsFixed(2)} ₽/км',
          Icons.timeline,
          AppTheme.primaryColor,
          'Расходы на техобслуживание',
        ),
        const SizedBox(height: 16),
        _buildEfficiencyRow(
          'Услуг на автомобиль',
          '${servicesPerVehicle.toStringAsFixed(1)} услуг',
          Icons.build_circle,
          AppTheme.maintenanceColor,
          'В среднем за период',
        ),
        const SizedBox(height: 16),
        _buildEfficiencyRow(
          'Месячные расходы',
          '${NumberFormat('#,###', 'ru').format(data.maintenanceStatistics.totalCost / 12)} ₽',
          Icons.calendar_month,
          Colors.orange,
          'Среднемесячные затраты',
        ),
      ],
    );
  }

  /// Строка метрики эффективности
  Widget _buildEfficiencyRow(
    String label, 
    String value, 
    IconData icon, 
    Color color,
    String description,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  /// Получение месячных данных техобслуживания
  List<ChartData> _getMonthlyMaintenanceData() {
    final monthlySpending = data.maintenanceStatistics.monthlySpending;
    
    return monthlySpending.entries.take(6).map((entry) {
      final monthKey = entry.key;
      final spending = entry.value;
      
      // Преобразуем формат месяца для отображения
      final monthParts = monthKey.split('-');
      final monthName = monthParts.length == 2 
          ? '${monthParts[1]}.${monthParts[0].substring(2)}'
          : monthKey;
      
      return ChartData(
        label: monthName,
        value: spending,
      );
    }).toList();
  }
}

/// Класс данных для графиков
class ChartData {
  final String label;
  final double value;
  
  const ChartData({
    required this.label,
    required this.value,
  });
}