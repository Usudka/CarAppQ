import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/analytics_data.dart';

/// Виджет трендов и прогнозов
/// 
/// Отображает тренды расходов и прогнозы на будущие периоды
class TrendsChartsWidget extends StatelessWidget {
  final AnalyticsData data;
  final AnalyticsPeriod period;
  
  const TrendsChartsWidget({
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
            // Тренды общих расходов
            _buildExpensesTrendsSection(context, constraints),
            
            const SizedBox(height: 16),
            
            // Прогнозы расходов
            _buildForecastSection(context, constraints),
            
            const SizedBox(height: 16),
            
            // Сравнительный анализ
            _buildComparativeAnalysis(context, constraints),
            
            const SizedBox(height: 16),
            
            // Рекомендации на основе трендов
            _buildRecommendationsSection(context, constraints),
          ],
        );
      },
    );
  }

  /// Секция трендов расходов
  Widget _buildExpensesTrendsSection(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: AppTheme.primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Тренды расходов',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            _buildTrendsChart(context),
          ],
        ),
      ),
    );
  }

  /// График трендов
  Widget _buildTrendsChart(BuildContext context) {
    final trendData = _getTrendData();
    
    if (trendData.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text(
            'Недостаточно данных для анализа трендов',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }
    
    final maxValue = trendData.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    
    return Column(
      children: [
        // График линии тренда
        SizedBox(
          height: 200,
          child: CustomPaint(
            size: const Size(double.infinity, 200),
            painter: TrendLinePainter(trendData, maxValue),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Подписи месяцев
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: trendData.map((data) => Text(
            data.label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          )).toList(),
        ),
      ],
    );
  }

  /// Секция прогнозов
  Widget _buildForecastSection(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_graph, color: Colors.blue, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Прогнозы на будущее',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            _buildForecastMetrics(context, constraints),
          ],
        ),
      ),
    );
  }

  /// Метрики прогнозов
  Widget _buildForecastMetrics(BuildContext context, ResponsiveConstraints constraints) {
    final forecast = _calculateForecast();
    
    return Column(
      children: [
        if (constraints.isTablet || constraints.isDesktop)
          _buildForecastWideLayout(context, forecast)
        else
          _buildForecastCompactLayout(context, forecast),
        
        const SizedBox(height: 20),
        
        // Детальный прогноз
        _buildDetailedForecast(context, forecast),
      ],
    );
  }

  /// Широкий макет прогнозов
  Widget _buildForecastWideLayout(BuildContext context, Map<String, double> forecast) {
    return Row(
      children: [
        Expanded(
          child: _buildForecastCard(
            context,
            'Следующий месяц',
            '${NumberFormat('#,###', 'ru').format(forecast['nextMonth']!)} ₽',
            Icons.calendar_today,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildForecastCard(
            context,
            'Следующий квартал',
            '${NumberFormat('#,###', 'ru').format(forecast['nextQuarter']!)} ₽',
            Icons.calendar_view_month,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildForecastCard(
            context,
            'Следующий год',
            '${NumberFormat('#,###', 'ru').format(forecast['nextYear']!)} ₽',
            Icons.date_range,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  /// Компактный макет прогнозов
  Widget _buildForecastCompactLayout(BuildContext context, Map<String, double> forecast) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildForecastCard(
                context,
                'Следующий месяц',
                '${NumberFormat('#,###', 'ru').format(forecast['nextMonth']!)} ₽',
                Icons.calendar_today,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildForecastCard(
                context,
                'Квартал',
                '${NumberFormat('#,###', 'ru').format(forecast['nextQuarter']!)} ₽',
                Icons.calendar_view_month,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildForecastCard(
          context,
          'Следующий год',
          '${NumberFormat('#,###', 'ru').format(forecast['nextYear']!)} ₽',
          Icons.date_range,
          Colors.orange,
        ),
      ],
    );
  }

  /// Карточка прогноза
  Widget _buildForecastCard(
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
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Детальный прогноз
  Widget _buildDetailedForecast(BuildContext context, Map<String, double> forecast) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Детальный прогноз',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          
          _buildForecastRow('Топливо (месяц)', '${NumberFormat('#,###', 'ru').format(forecast['fuelNextMonth']!)} ₽'),
          _buildForecastRow('Обслуживание (месяц)', '${NumberFormat('#,###', 'ru').format(forecast['maintenanceNextMonth']!)} ₽'),
          _buildForecastRow('Экономия потенциал', '${NumberFormat('#,###', 'ru').format(forecast['savingsPotential']!)} ₽'),
        ],
      ),
    );
  }

  /// Строка прогноза
  Widget _buildForecastRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[700]),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// Сравнительный анализ
  Widget _buildComparativeAnalysis(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.compare_arrows, color: Colors.purple, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Сравнительный анализ',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            _buildComparisonMetrics(context),
          ],
        ),
      ),
    );
  }

  /// Метрики сравнения
  Widget _buildComparisonMetrics(BuildContext context) {
    final comparison = _getComparisonData();
    
    return Column(
      children: [
        _buildComparisonRow(
          'Расходы vs прошлый период',
          comparison['expensesChange']!,
          comparison['expensesChangePercent']!,
          Icons.trending_up,
        ),
        const SizedBox(height: 16),
        _buildComparisonRow(
          'Эффективность топлива',
          comparison['fuelEfficiencyChange']!,
          comparison['fuelEfficiencyPercent']!,
          Icons.local_gas_station,
        ),
        const SizedBox(height: 16),
        _buildComparisonRow(
          'Частота обслуживания',
          comparison['maintenanceFrequencyChange']!,
          comparison['maintenanceFrequencyPercent']!,
          Icons.build,
        ),
      ],
    );
  }

  /// Строка сравнения
  Widget _buildComparisonRow(String label, String change, String percent, IconData icon) {
    final isPositive = !change.startsWith('-');
    final color = isPositive ? Colors.green : Colors.red;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                change,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                percent,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Секция рекомендаций
  Widget _buildRecommendationsSection(BuildContext context, ResponsiveConstraints constraints) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Рекомендации',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            _buildRecommendationsList(context),
          ],
        ),
      ),
    );
  }

  /// Список рекомендаций
  Widget _buildRecommendationsList(BuildContext context) {
    final recommendations = _getRecommendations();
    
    return Column(
      children: recommendations.map((recommendation) => _buildRecommendationItem(
        context,
        recommendation['title']!,
        recommendation['description']!,
        recommendation['impact']!,
        recommendation['color'] as Color,
      )).toList(),
    );
  }

  /// Элемент рекомендации
  Widget _buildRecommendationItem(
    BuildContext context,
    String title,
    String description,
    String impact,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.recommend, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Эффект',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[500],
                ),
              ),
              Text(
                impact,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Получение данных трендов
  List<TrendPoint> _getTrendData() {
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
      
      return TrendPoint(
        label: monthName,
        value: total,
      );
    }).toList();
  }

  /// Расчет прогнозов
  Map<String, double> _calculateForecast() {
    final monthlyAverage = data.financialStatistics.monthlyAverageSpending;
    final fuelRatio = data.financialStatistics.fuelCostPercentage / 100;
    final maintenanceRatio = data.financialStatistics.maintenanceCostPercentage / 100;
    
    // Простое прогнозирование на основе средних значений с учетом сезонности
    final seasonalFactor = 1.1; // Учет сезонных колебаний
    
    return {
      'nextMonth': monthlyAverage * seasonalFactor,
      'nextQuarter': monthlyAverage * 3 * seasonalFactor,
      'nextYear': monthlyAverage * 12 * seasonalFactor,
      'fuelNextMonth': monthlyAverage * fuelRatio * seasonalFactor,
      'maintenanceNextMonth': monthlyAverage * maintenanceRatio * seasonalFactor,
      'savingsPotential': monthlyAverage * 0.15, // Потенциал экономии 15%
    };
  }

  /// Получение данных сравнения
  Map<String, String> _getComparisonData() {
    // Имитация данных сравнения (в реальном приложении на основе исторических данных)
    return {
      'expensesChange': '+2,340 ₽',
      'expensesChangePercent': '+12.5%',
      'fuelEfficiencyChange': '-0.3 л/100км',
      'fuelEfficiencyPercent': '-3.2%',
      'maintenanceFrequencyChange': '+1 услуга',
      'maintenanceFrequencyPercent': '+8.1%',
    };
  }

  /// Получение рекомендаций
  List<Map<String, dynamic>> _getRecommendations() {
    final avgConsumption = data.fuelStatistics.averageConsumption;
    final avgCostPerService = data.maintenanceStatistics.averageCostPerService;
    
    final recommendations = <Map<String, dynamic>>[];
    
    // Рекомендации по расходу топлива
    if (avgConsumption > 10) {
      recommendations.add({
        'title': 'Оптимизировать расход топлива',
        'description': 'Текущий расход выше среднего. Проверьте стиль вождения.',
        'impact': 'до 15%',
        'color': Colors.green,
      });
    }
    
    // Рекомендации по техобслуживанию
    if (avgCostPerService > 5000) {
      recommendations.add({
        'title': 'Планировать обслуживание',
        'description': 'Регулярное ТО поможет снизить затраты на ремонт.',
        'impact': 'до 20%',
        'color': Colors.blue,
      });
    }
    
    // Общие рекомендации
    recommendations.add({
      'title': 'Контролировать расходы',
      'description': 'Ведите учёт всех трат для лучшего планирования.',
      'impact': 'до 10%',
      'color': Colors.orange,
    });
    
    return recommendations;
  }
}

/// Класс точки тренда
class TrendPoint {
  final String label;
  final double value;
  
  const TrendPoint({
    required this.label,
    required this.value,
  });
}

/// Painter для линии тренда
class TrendLinePainter extends CustomPainter {
  final List<TrendPoint> data;
  final double maxValue;
  
  const TrendLinePainter(this.data, this.maxValue);
  
  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    
    final paint = Paint()
      ..color = AppTheme.primaryColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    
    final pointPaint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.fill;
    
    final path = Path();
    final width = size.width;
    final height = size.height;
    
    // Строим линию тренда
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * width;
      final y = height - (data[i].value / maxValue) * height;
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      
      // Рисуем точки
      canvas.drawCircle(Offset(x, y), 4, pointPaint);
    }
    
    canvas.drawPath(path, paint);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}