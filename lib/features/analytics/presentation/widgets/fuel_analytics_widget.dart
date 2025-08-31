import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/analytics_data.dart';

/// Виджет детальной аналитики по топливу
/// 
/// Отображает подробную статистику и графики расходов на топливо
class FuelAnalyticsWidget extends StatelessWidget {
  final AnalyticsData data;
  final AnalyticsPeriod period;
  
  const FuelAnalyticsWidget({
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
            // Основные метрики топлива
            _buildFuelMetricsSection(context, constraints),
            
            const SizedBox(height: 16),
            
            // Графики потребления
            _buildConsumptionCharts(context, constraints),
            
            const SizedBox(height: 16),
            
            // Тренды цен
            _buildPriceTrendsSection(context, constraints),
            
            const SizedBox(height: 16),
            
            // Эффективность
            _buildEfficiencySection(context, constraints),
          ],
        );
      },
    );
  }

  /// Секция основных метрик топлива
  Widget _buildFuelMetricsSection(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_gas_station, color: AppTheme.fuelColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Метрики топлива',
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
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            context,
            'Общий объём',
            '${data.fuelStatistics.totalLiters.toStringAsFixed(1)} л',
            Icons.opacity,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            context,
            'Общая стоимость',
            '${NumberFormat('#,###', 'ru').format(data.fuelStatistics.totalCost)} ₽',
            Icons.attach_money,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            context,
            'Средняя цена',
            '${data.fuelStatistics.averageCostPerLiter.toStringAsFixed(2)} ₽/л',
            Icons.trending_up,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildMetricCard(
            context,
            'Средний расход',
            '${data.fuelStatistics.averageConsumption.toStringAsFixed(1)} л/100км',
            Icons.speed,
            Colors.red,
          ),
        ),
      ],
    );
  }

  /// Компактный макет метрик
  Widget _buildMetricsCompactLayout(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                context,
                'Общий объём',
                '${data.fuelStatistics.totalLiters.toStringAsFixed(1)} л',
                Icons.opacity,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                context,
                'Общая стоимость',
                '${NumberFormat('#,###', 'ru').format(data.fuelStatistics.totalCost)} ₽',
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
                'Средняя цена',
                '${data.fuelStatistics.averageCostPerLiter.toStringAsFixed(2)} ₽/л',
                Icons.trending_up,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                context,
                'Средний расход',
                '${data.fuelStatistics.averageConsumption.toStringAsFixed(1)} л/100км',
                Icons.speed,
                Colors.red,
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

  /// Графики потребления
  Widget _buildConsumptionCharts(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'График потребления топлива',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Простой столбчатый график месячного потребления
            _buildMonthlyConsumptionChart(context),
          ],
        ),
      ),
    );
  }

  /// График месячного потребления
  Widget _buildMonthlyConsumptionChart(BuildContext context) {
    final monthlyData = _getMonthlyConsumptionData();
    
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
          return _buildConsumptionBar(context, data.label, data.value, percentage.toDouble());
        }).toList(),
      ),
    );
  }

  /// Столбец потребления
  Widget _buildConsumptionBar(BuildContext context, String month, double liters, double percentage) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Значение
            Text(
              liters.toStringAsFixed(0),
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
                    AppTheme.fuelColor,
                    AppTheme.fuelColor.withOpacity(0.7),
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

  /// Секция трендов цен
  Widget _buildPriceTrendsSection(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Тренды цен на топливо',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            _buildPriceTrendsList(context),
          ],
        ),
      ),
    );
  }

  /// Список трендов цен
  Widget _buildPriceTrendsList(BuildContext context) {
    final priceData = _getPriceTrendsData();
    
    return Column(
      children: priceData.map((trend) => _buildPriceTrendItem(
        context,
        trend['month']!,
        trend['price']!,
        trend['change']!,
      )).toList(),
    );
  }

  /// Элемент тренда цены
  Widget _buildPriceTrendItem(BuildContext context, String month, String price, String change) {
    final isPositive = change.startsWith('+');
    final color = isPositive ? Colors.red : Colors.green;
    final icon = isPositive ? Icons.trending_up : Icons.trending_down;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            month,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Row(
            children: [
              Text(
                price,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Icon(icon, color: color, size: 16),
                  Text(
                    change,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Секция эффективности
  Widget _buildEfficiencySection(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Эффективность использования топлива',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            _buildEfficiencyMetrics(context, constraints),
          ],
        ),
      ),
    );
  }

  /// Метрики эффективности
  Widget _buildEfficiencyMetrics(BuildContext context, ResponsiveConstraints constraints) {
    final costPerKm = data.vehicleStatistics.totalMileage > 0
        ? data.fuelStatistics.totalCost / data.vehicleStatistics.totalMileage
        : 0;
    
    final avgFillUp = data.fuelStatistics.totalRecords > 0
        ? data.fuelStatistics.totalLiters / data.fuelStatistics.totalRecords
        : 0;
    
    return Column(
      children: [
        _buildEfficiencyRow(
          'Стоимость топлива за км',
          '${costPerKm.toStringAsFixed(2)} ₽/км',
          Icons.timeline,
          AppTheme.primaryColor,
        ),
        const SizedBox(height: 16),
        _buildEfficiencyRow(
          'Средний объём заправки',
          '${avgFillUp.toStringAsFixed(1)} л',
          Icons.local_gas_station,
          AppTheme.fuelColor,
        ),
        const SizedBox(height: 16),
        _buildEfficiencyRow(
          'Частота заправок',
          '${(data.fuelStatistics.totalRecords / 12).toStringAsFixed(1)} раз/месяц',
          Icons.schedule,
          Colors.orange,
        ),
      ],
    );
  }

  /// Строка метрики эффективности
  Widget _buildEfficiencyRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Получение данных месячного потребления
  List<ChartData> _getMonthlyConsumptionData() {
    final monthlySpending = data.fuelStatistics.monthlySpending;
    final avgPricePerLiter = data.fuelStatistics.averageCostPerLiter;
    
    return monthlySpending.entries.take(6).map((entry) {
      final monthKey = entry.key;
      final spending = entry.value;
      final estimatedLiters = avgPricePerLiter > 0 ? spending / avgPricePerLiter : 0;
      
      // Преобразуем формат месяца для отображения
      final monthParts = monthKey.split('-');
      final monthName = monthParts.length == 2 
          ? '${monthParts[1]}.${monthParts[0].substring(2)}'
          : monthKey;
      
      return ChartData(
        label: monthName,
        value: estimatedLiters.toDouble(),
      );
    }).toList();
  }

  /// Получение данных трендов цен
  List<Map<String, String>> _getPriceTrendsData() {
    final monthlySpending = data.fuelStatistics.monthlySpending;
    final avgPrice = data.fuelStatistics.averageCostPerLiter;
    
    // Симуляция данных трендов (в реальном приложении это должны быть исторические данные)
    return [
      {
        'month': 'Декабрь 2024',
        'price': '${avgPrice.toStringAsFixed(2)} ₽/л',
        'change': '+2.3%',
      },
      {
        'month': 'Ноябрь 2024',
        'price': '${(avgPrice * 0.977).toStringAsFixed(2)} ₽/л',
        'change': '-1.1%',
      },
      {
        'month': 'Октябрь 2024',
        'price': '${(avgPrice * 0.988).toStringAsFixed(2)} ₽/л',
        'change': '+0.8%',
      },
    ];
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