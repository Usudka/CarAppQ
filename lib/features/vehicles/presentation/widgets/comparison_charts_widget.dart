import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui' show TextDirection;

import '../../../../shared/constants/app_theme.dart';
import '../../data/models/vehicle.dart';
import '../../../fuel/data/models/fuel_record.dart';
import '../../../maintenance/data/models/maintenance_record.dart';

/// Виджет сравнительных графиков
/// 
/// Отображает графики сравнения различных метрик автомобилей
class ComparisonChartsWidget extends StatelessWidget {
  final List<Vehicle> vehicles;
  final List<List<FuelRecord>> fuelRecords;
  final List<List<MaintenanceRecord>> maintenanceRecords;

  const ComparisonChartsWidget({
    super.key,
    required this.vehicles,
    required this.fuelRecords,
    required this.maintenanceRecords,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Заголовок
        Text(
          'Графики сравнения',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // График стоимости владения
        _buildOwnershipCostChart(context),
        
        const SizedBox(height: 24),
        
        // График расхода топлива
        _buildFuelConsumptionChart(context),
        
        const SizedBox(height: 24),
        
        // График расходов на техобслуживание
        _buildMaintenanceCostChart(context),
        
        const SizedBox(height: 24),
        
        // График пробега
        _buildMileageChart(context),
        
        const SizedBox(height: 24),
        
        // График возраста
        _buildAgeChart(context),
      ],
    );
  }

  /// График стоимости владения
  Widget _buildOwnershipCostChart(BuildContext context) {
    final ownershipCosts = List<double>.generate(vehicles.length, (index) {
      final vehicle = vehicles[index];
      final fuelCost = fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
      final maintenanceCost = maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
      final purchaseCost = vehicle.purchasePrice ?? 0;
      return purchaseCost + fuelCost + maintenanceCost;
    });

    return Card(
      elevation: 4,
      shadowColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.account_balance_wallet, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Стоимость владения',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: CustomPaint(
                size: const Size(double.infinity, 220),
                painter: BarChartPainter(
                  data: ownershipCosts,
                  labels: vehicles.map((v) => v.shortName).toList(),
                  color: AppTheme.primaryColor,
                  formatValue: (value) => '${NumberFormat('#,###', 'ru').format(value)} ₽',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// График расхода топлива
  Widget _buildFuelConsumptionChart(BuildContext context) {
    final fuelConsumptions = List<double>.generate(vehicles.length, (index) {
      final vehicle = vehicles[index];
      final records = fuelRecords[index];
      
      if (records.isEmpty || vehicle.currentMileage == 0) {
        return 0;
      }
      
      final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
      return (totalLiters / vehicle.currentMileage) * 100;
    });

    return Card(
      elevation: 4,
      shadowColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.local_gas_station, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Расход топлива',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: CustomPaint(
                size: const Size(double.infinity, 220),
                painter: BarChartPainter(
                  data: fuelConsumptions,
                  labels: vehicles.map((v) => v.shortName).toList(),
                  color: AppTheme.primaryColor,
                  formatValue: (value) => '${NumberFormat('#,###.##', 'ru').format(value)} л/100км',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// График расходов на техобслуживание
  Widget _buildMaintenanceCostChart(BuildContext context) {
    final maintenanceCosts = List<double>.generate(vehicles.length, (index) {
      return maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
    });

    return Card(
      elevation: 4,
      shadowColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.build, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Расходы на техобслуживание',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: CustomPaint(
                size: const Size(double.infinity, 220),
                painter: BarChartPainter(
                  data: maintenanceCosts,
                  labels: vehicles.map((v) => v.shortName).toList(),
                  color: AppTheme.primaryColor,
                  formatValue: (value) => '${NumberFormat('#,###', 'ru').format(value)} ₽',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// График пробега
  Widget _buildMileageChart(BuildContext context) {
    final mileages = vehicles.map((v) => v.currentMileage.toDouble()).toList();

    return Card(
      elevation: 4,
      shadowColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.speed, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Пробег',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: CustomPaint(
                size: const Size(double.infinity, 220),
                painter: BarChartPainter(
                  data: mileages,
                  labels: vehicles.map((v) => v.shortName).toList(),
                  color: AppTheme.primaryColor,
                  formatValue: (value) => '${NumberFormat('#,###', 'ru').format(value)} км',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// График возраста
  Widget _buildAgeChart(BuildContext context) {
    final ages = vehicles.map((v) => (DateTime.now().year - v.year).toDouble()).toList();

    return Card(
      elevation: 4,
      shadowColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.calendar_today, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Возраст',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: CustomPaint(
                size: const Size(double.infinity, 220),
                painter: BarChartPainter(
                  data: ages,
                  labels: vehicles.map((v) => v.shortName).toList(),
                  color: AppTheme.primaryColor,
                  formatValue: (value) => '${value.toInt()} лет',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Painter для гистограммы
class BarChartPainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;
  final Color color;
  final String Function(double) formatValue;

  BarChartPainter({
    required this.data,
    required this.labels,
    required this.color,
    required this.formatValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final maxValue = data.reduce((a, b) => a > b ? a : b);
    if (maxValue == 0) return;

    final chartWidth = size.width - 40; // Учитываем отступы
    final chartHeight = size.height - 60; // Учитываем отступы и подписи
    final barWidth = chartWidth / data.length * 0.6; // Ширина столбца
    final spacing = chartWidth / data.length * 0.4; // Расстояние между столбцами

    // Рисуем столбцы
    for (int i = 0; i < data.length; i++) {
      final value = data[i];
      final barHeight = (value / maxValue) * chartHeight;
      final x = 20 + i * (barWidth + spacing);
      final y = size.height - 40 - barHeight; // 40 для подписей снизу

      // Рисуем столбец с градиентом
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.8),
          color.withValues(alpha: 0.4),
        ],
      );

      final rect = Rect.fromLTWH(x, y, barWidth, barHeight);
      final gradientPaint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.fill;

      canvas.drawRect(rect, gradientPaint);

      // Рисуем значение над столбцом
      final valueText = formatValue(value);
      final textPainter = TextPainter(
        text: TextSpan(
          text: valueText,
          style: TextStyle(
            color: AppTheme.textPrimaryColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
      
      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(
          x + barWidth / 2 - textPainter.width / 2,
          y - 20,
        ),
      );

      // Рисуем подпись под столбцом
      final label = labels[i];
      final labelPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: AppTheme.textSecondaryColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
      
      labelPainter.layout();
      
      labelPainter.paint(
        canvas,
        Offset(
          x + barWidth / 2 - labelPainter.width / 2,
          size.height - 30,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}