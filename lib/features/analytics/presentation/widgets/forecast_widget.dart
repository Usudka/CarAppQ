import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/analytics_data.dart';

/// Виджет прогнозирования расходов
/// 
/// Предоставляет прогнозы расходов на будущие периоды на основе исторических данных
class ForecastWidget extends StatelessWidget {
  final AnalyticsData data;
  
  const ForecastWidget({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            // Заголовок прогноза
            _buildForecastHeader(context),
            
            const SizedBox(height: 16),
            
            // Прогнозы по периодам
            _buildPeriodForecasts(context, constraints),
            
            const SizedBox(height: 16),
            
            // Детальный прогноз по категориям
            _buildCategoryForecasts(context, constraints),
            
            const SizedBox(height: 16),
            
            // Рекомендации по экономии
            _buildSavingsRecommendations(context),
          ],
        );
      },
    );
  }

  /// Заголовок прогноза
  Widget _buildForecastHeader(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_graph, color: AppTheme.infoColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Прогноз расходов',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'На основе исторических данных и текущих трендов',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// Прогнозы по периодам
  Widget _buildPeriodForecasts(BuildContext context, ResponsiveConstraints constraints) {
    final forecasts = _calculatePeriodForecasts();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: AppTheme.primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Прогнозы по периодам',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (constraints.isTablet || constraints.isDesktop)
              _buildForecastsWideLayout(context, forecasts)
            else
              _buildForecastsCompactLayout(context, forecasts),
          ],
        ),
      ),
    );
  }

  /// Широкий макет прогнозов
  Widget _buildForecastsWideLayout(BuildContext context, Map<String, double> forecasts) {
    return Row(
      children: [
        Expanded(
          child: _buildForecastCard(
            context,
            'Следующий месяц',
            '${NumberFormat('#,###', 'ru').format(forecasts['nextMonth']!)} ₽',
            Icons.calendar_today,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildForecastCard(
            context,
            'Следующий квартал',
            '${NumberFormat('#,###', 'ru').format(forecasts['nextQuarter']!)} ₽',
            Icons.calendar_view_day,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildForecastCard(
            context,
            'Следующий год',
            '${NumberFormat('#,###', 'ru').format(forecasts['nextYear']!)} ₽',
            Icons.calendar_today,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  /// Компактный макет прогнозов
  Widget _buildForecastsCompactLayout(BuildContext context, Map<String, double> forecasts) {
    return Column(
      children: [
        _buildForecastCard(
          context,
          'Следующий месяц',
          '${NumberFormat('#,###', 'ru').format(forecasts['nextMonth']!)} ₽',
          Icons.calendar_today,
          Colors.blue,
        ),
        const SizedBox(height: 12),
        _buildForecastCard(
          context,
          'Следующий квартал',
          '${NumberFormat('#,###', 'ru').format(forecasts['nextQuarter']!)} ₽',
          Icons.calendar_view_day,
          Colors.green,
        ),
        const SizedBox(height: 12),
        _buildForecastCard(
          context,
          'Следующий год',
          '${NumberFormat('#,###', 'ru').format(forecasts['nextYear']!)} ₽',
          Icons.calendar_today,
          Colors.orange,
        ),
      ],
    );
  }

  /// Карточка прогноза
  Widget _buildForecastCard(
    BuildContext context,
    String title,
    String amount,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Детальный прогноз по категориям
  Widget _buildCategoryForecasts(BuildContext context, ResponsiveConstraints constraints) {
    final categoryForecasts = _calculateCategoryForecasts();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, color: AppTheme.infoColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Прогноз по категориям',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildCategoryForecastItem(
              context,
              'Заправки',
              '${NumberFormat('#,###', 'ru').format(categoryForecasts['fuel']!)} ₽',
              Icons.local_gas_station,
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildCategoryForecastItem(
              context,
              'Техобслуживание',
              '${NumberFormat('#,###', 'ru').format(categoryForecasts['maintenance']!)} ₽',
              Icons.build,
              Colors.green,
            ),
            const SizedBox(height: 12),
            _buildCategoryForecastItem(
              context,
              'Другие расходы',
              '${NumberFormat('#,###', 'ru').format(categoryForecasts['other']!)} ₽',
              Icons.account_balance,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  /// Элемент прогноза по категории
  Widget _buildCategoryForecastItem(
    BuildContext context,
    String title,
    String amount,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Рекомендации по экономии
  Widget _buildSavingsRecommendations(BuildContext context) {
    final recommendations = _getSavingsRecommendations();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tips_and_updates, color: Colors.green, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Рекомендации по экономии',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recommendations.length,
              itemBuilder: (context, index) {
                final recommendation = recommendations[index];
                return _buildRecommendationItem(
                  context,
                  recommendation['title'] as String,
                  recommendation['description'] as String,
                  recommendation['savings'] as String,
                  recommendation['color'] as Color,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Элемент рекомендации
  Widget _buildRecommendationItem(
    BuildContext context,
    String title,
    String description,
    String savings,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Экономия: $savings',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // === МЕТОДЫ ВЫЧИСЛЕНИЙ ===

  /// Вычисление прогнозов по периодам
  Map<String, double> _calculatePeriodForecasts() {
    // Базовые данные
    final monthlyAverage = data.financialStatistics.monthlyAverageSpending;
    final fuelRatio = data.financialStatistics.fuelCostPercentage / 100;
    final maintenanceRatio = data.financialStatistics.maintenanceCostPercentage / 100;
    
    // Сезонный коэффициент (упрощенная имитация)
    final seasonalFactor = 1.0 + (0.1 * (DateTime.now().month ~/ 3) * 0.1);
    
    return {
      'nextMonth': monthlyAverage * seasonalFactor,
      'nextQuarter': monthlyAverage * 3 * seasonalFactor,
      'nextYear': monthlyAverage * 12 * seasonalFactor,
    };
  }

  /// Вычисление прогнозов по категориям
  Map<String, double> _calculateCategoryForecasts() {
    final periodForecasts = _calculatePeriodForecasts();
    final nextMonthForecast = periodForecasts['nextMonth']!;
    
    // Распределение по категориям на основе исторических данных
    final fuelPercentage = data.financialStatistics.fuelCostPercentage / 100;
    final maintenancePercentage = data.financialStatistics.maintenanceCostPercentage / 100;
    final otherPercentage = 1.0 - fuelPercentage - maintenancePercentage;
    
    return {
      'fuel': nextMonthForecast * fuelPercentage,
      'maintenance': nextMonthForecast * maintenancePercentage,
      'other': nextMonthForecast * otherPercentage,
    };
  }

  /// Получение рекомендаций по экономии
  List<Map<String, dynamic>> _getSavingsRecommendations() {
    final avgConsumption = data.fuelStatistics.averageConsumption;
    final avgCostPerService = data.maintenanceStatistics.averageCostPerService;
    
    final recommendations = <Map<String, dynamic>>[];
    
    // Рекомендации по расходу топлива
    if (avgConsumption > 10) {
      recommendations.add({
        'title': 'Оптимизировать расход топлива',
        'description': 'Текущий расход выше среднего. Проверьте стиль вождения и техническое состояние автомобиля.',
        'savings': 'до 15%',
        'color': Colors.green,
      });
    }
    
    // Рекомендации по техобслуживанию
    if (avgCostPerService > 5000) {
      recommendations.add({
        'title': 'Планировать обслуживание',
        'description': 'Регулярное ТО поможет снизить затраты на дорогостоящий ремонт.',
        'savings': 'до 20%',
        'color': Colors.blue,
      });
    }
    
    // Общие рекомендации
    recommendations.add({
      'title': 'Контролировать расходы',
      'description': 'Ведите учёт всех трат для лучшего планирования и выявления возможностей экономии.',
      'savings': 'до 10%',
      'color': Colors.orange,
    });
    
    // Рекомендации по выбору заправок
    recommendations.add({
      'title': 'Выбирать выгодные АЗС',
      'description': 'Сравнивайте цены на топливо перед каждой заправкой.',
      'savings': 'до 5%',
      'color': Colors.purple,
    });
    
    return recommendations;
  }
}