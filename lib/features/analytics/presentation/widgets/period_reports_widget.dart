import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../vehicles/data/models/vehicle.dart';
import '../../../fuel/data/models/fuel_record.dart';
import '../../../maintenance/data/models/maintenance_record.dart';
import '../../data/models/analytics_data.dart';
import '../../../../core/services/export_service.dart';

/// Виджет отчетов по периодам
/// 
/// Отображает детализированные отчеты по выбранному периоду
class PeriodReportsWidget extends StatelessWidget {
  final List<Vehicle> vehicles;
  final List<FuelRecord> fuelRecords;
  final List<MaintenanceRecord> maintenanceRecords;
  final AnalyticsPeriod period;
  
  const PeriodReportsWidget({
    super.key,
    required this.vehicles,
    required this.fuelRecords,
    required this.maintenanceRecords,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            // Заголовок отчета
            _buildReportHeader(context),
            
            const SizedBox(height: 16),
            
            // Сводка по периоду
            _buildPeriodSummary(context, constraints),
            
            const SizedBox(height: 16),
            
            // Детализация по автомобилям
            _buildVehicleDetails(context, constraints),
            
            const SizedBox(height: 16),
            
            // Финансовая сводка
            _buildFinancialSummary(context, constraints),
            
            const SizedBox(height: 16),
            
            // Экспорт отчета
            _buildExportSection(context),
          ],
        );
      },
    );
  }

  /// Заголовок отчета
  Widget _buildReportHeader(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: AppTheme.infoColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Отчет по периоду: ${period.displayName}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Сформирован: ${DateFormat('dd.MM.yyyy HH:mm', 'ru').format(DateTime.now())}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// Сводка по периоду
  Widget _buildPeriodSummary(BuildContext context, ResponsiveConstraints constraints) {
    final periodData = _calculatePeriodData();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: AppTheme.primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Сводка по периоду',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (constraints.isTablet || constraints.isDesktop)
              _buildSummaryWideLayout(context, periodData)
            else
              _buildSummaryCompactLayout(context, periodData),
          ],
        ),
      ),
    );
  }

  /// Широкий макет сводки
  Widget _buildSummaryWideLayout(BuildContext context, Map<String, dynamic> data) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            context,
            'Заправки',
            '${data['fuelCount']}',
            '${(data['fuelCost'] as double).toStringAsFixed(2)} ₽',
            Icons.local_gas_station,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            context,
            'Техобслуживание',
            '${data['maintenanceCount']}',
            '${(data['maintenanceCost'] as double).toStringAsFixed(2)} ₽',
            Icons.build,
            Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            context,
            'Общие расходы',
            '',
            '${(data['totalCost'] as double).toStringAsFixed(2)} ₽',
            Icons.account_balance_wallet,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  /// Компактный макет сводки
  Widget _buildSummaryCompactLayout(BuildContext context, Map<String, dynamic> data) {
    return Column(
      children: [
        _buildSummaryCard(
          context,
          'Заправки',
          '${data['fuelCount']}',
          '${(data['fuelCost'] as double).toStringAsFixed(2)} ₽',
          Icons.local_gas_station,
          Colors.blue,
        ),
        const SizedBox(height: 12),
        _buildSummaryCard(
          context,
          'Техобслуживание',
          '${data['maintenanceCount']}',
          '${(data['maintenanceCost'] as double).toStringAsFixed(2)} ₽',
          Icons.build,
          Colors.green,
        ),
        const SizedBox(height: 12),
        _buildSummaryCard(
          context,
          'Общие расходы',
          '',
          '${(data['totalCost'] as double).toStringAsFixed(2)} ₽',
          Icons.account_balance_wallet,
          Colors.orange,
        ),
      ],
    );
  }

  /// Карточка сводки
  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String count,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (count.isNotEmpty)
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          if (amount.isNotEmpty)
            Text(
              amount,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  /// Детализация по автомобилям
  Widget _buildVehicleDetails(BuildContext context, ResponsiveConstraints constraints) {
    if (vehicles.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(
                Icons.directions_car,
                size: 48,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              const Text(
                'Нет данных об автомобилях',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.directions_car, color: AppTheme.vehiclesColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Автомобили (${vehicles.length})',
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
              itemCount: vehicles.length,
              itemBuilder: (context, index) {
                final vehicle = vehicles[index];
                final vehicleData = _calculateVehicleData(vehicle);
                
                return _buildVehicleCard(context, vehicle, vehicleData);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Карточка автомобиля
  Widget _buildVehicleCard(
    BuildContext context, 
    Vehicle vehicle, 
    Map<String, dynamic> data
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.directions_car, color: AppTheme.vehiclesColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    vehicle.fullName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  '${(data['totalCost'] as double).toStringAsFixed(2)} ₽',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Детали по автомобилю
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Заправки',
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        '${data['fuelCount']} (${(data['fuelCost'] as double).toStringAsFixed(2)} ₽)',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Техобслуживание',
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        '${data['maintenanceCount']} (${(data['maintenanceCost'] as double).toStringAsFixed(2)} ₽)',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Пробег
            Row(
              children: [
                const Icon(Icons.speed, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Пробег: ${vehicle.currentMileage} км',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Финансовая сводка
  Widget _buildFinancialSummary(BuildContext context, ResponsiveConstraints constraints) {
    final financialData = _calculateFinancialData();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance, color: AppTheme.infoColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Финансовая сводка',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Диаграмма расходов
            SizedBox(
              height: 200,
              child: CustomPaint(
                size: const Size(double.infinity, 200),
                painter: ExpenseChartPainter(financialData),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Детализация расходов
            _buildExpenseBreakdown(context, financialData),
          ],
        ),
      ),
    );
  }

  /// Детализация расходов
  Widget _buildExpenseBreakdown(BuildContext context, Map<String, dynamic> data) {
    return Column(
      children: [
        _buildExpenseItem(
          context,
          'Заправки',
          data['fuelPercentage'],
          '${(data['fuelCost'] as double).toStringAsFixed(2)} ₽',
          Colors.blue,
        ),
        const SizedBox(height: 8),
        _buildExpenseItem(
          context,
          'Техобслуживание',
          data['maintenancePercentage'],
          '${(data['maintenanceCost'] as double).toStringAsFixed(2)} ₽',
          Colors.green,
        ),
        const SizedBox(height: 8),
        _buildExpenseItem(
          context,
          'Другие расходы',
          data['otherPercentage'],
          '${(data['otherCost'] as double).toStringAsFixed(2)} ₽',
          Colors.orange,
        ),
      ],
    );
  }

  /// Элемент расходов
  Widget _buildExpenseItem(
    BuildContext context,
    String title,
    double percentage,
    String amount,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title),
        ),
        Text('${percentage.toStringAsFixed(1)}%'),
        const SizedBox(width: 8),
        Text(
          amount,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  /// Секция экспорта
  Widget _buildExportSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.download, color: AppTheme.primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Экспорт отчета',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            const Text(
              'Сохраните отчет в удобном формате для дальнейшего анализа или передачи.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _exportReport(context, 'pdf'),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _exportReport(context, 'csv'),
                    icon: const Icon(Icons.table_chart),
                    label: const Text('CSV'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _exportReport(context, 'xlsx'),
                    icon: const Icon(Icons.grid_on),
                    label: const Text('Excel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Экспорт отчета
  void _exportReport(BuildContext context, String format) async {
    try {
      String filePath = '';
      
      switch (format) {
        case 'pdf':
          filePath = await ExportService.instance.exportPeriodReportToPdf(
            vehicles: vehicles,
            fuelRecords: fuelRecords,
            maintenanceRecords: maintenanceRecords,
            period: period,
          );
          break;
        case 'csv':
          filePath = await ExportService.instance.exportPeriodReportToCsv(
            vehicles: vehicles,
            fuelRecords: fuelRecords,
            maintenanceRecords: maintenanceRecords,
            period: period,
          );
          break;
        case 'xlsx':
          // TODO: Реализовать экспорт в Excel
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Экспорт в Excel будет реализован позже'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Отчет успешно экспортирован: $filePath'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка экспорта отчета: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  // === МЕТОДЫ ВЫЧИСЛЕНИЙ ===

  /// Вычисление данных по периоду
  Map<String, dynamic> _calculatePeriodData() {
    // Фильтрация записей по периоду
    final periodStart = _getPeriodStart();
    final filteredFuelRecords = fuelRecords.where((record) => record.date.isAfter(periodStart)).toList();
    final filteredMaintenanceRecords = maintenanceRecords.where((record) => record.serviceDate.isAfter(periodStart)).toList();
    
    final fuelCost = filteredFuelRecords.fold<double>(0, (sum, record) => sum + record.totalCost);
    final maintenanceCost = filteredMaintenanceRecords.fold<double>(0, (sum, record) => sum + record.cost);
    final totalCost = fuelCost + maintenanceCost;
    
    return {
      'fuelCount': filteredFuelRecords.length,
      'fuelCost': fuelCost,
      'maintenanceCount': filteredMaintenanceRecords.length,
      'maintenanceCost': maintenanceCost,
      'totalCost': totalCost,
    };
  }

  /// Получение начала периода
  DateTime _getPeriodStart() {
    final now = DateTime.now();
    switch (period) {
      case AnalyticsPeriod.week:
        return now.subtract(const Duration(days: 7));
      case AnalyticsPeriod.month:
        return DateTime(now.year, now.month - 1, now.day);
      case AnalyticsPeriod.quarter:
        return DateTime(now.year, now.month - 3, now.day);
      case AnalyticsPeriod.year:
        return DateTime(now.year - 1, now.month, now.day);
      case AnalyticsPeriod.all:
        return DateTime(2000); // Достаточно давно
    }
  }

  /// Вычисление данных по автомобилю
  Map<String, dynamic> _calculateVehicleData(Vehicle vehicle) {
    final periodStart = _getPeriodStart();
    
    // Фильтрация записей по автомобилю и периоду
    final vehicleFuelRecords = fuelRecords
        .where((record) => record.vehicleId == vehicle.id && record.date.isAfter(periodStart))
        .toList();
    
    final vehicleMaintenanceRecords = maintenanceRecords
        .where((record) => record.vehicleId == vehicle.id && record.serviceDate.isAfter(periodStart))
        .toList();
    
    final fuelCost = vehicleFuelRecords.fold<double>(0, (sum, record) => sum + record.totalCost);
    final maintenanceCost = vehicleMaintenanceRecords.fold<double>(0, (sum, record) => sum + record.cost);
    final totalCost = fuelCost + maintenanceCost;
    
    return {
      'fuelCount': vehicleFuelRecords.length,
      'fuelCost': fuelCost,
      'maintenanceCount': vehicleMaintenanceRecords.length,
      'maintenanceCost': maintenanceCost,
      'totalCost': totalCost,
    };
  }

  /// Вычисление финансовых данных
  Map<String, dynamic> _calculateFinancialData() {
    final periodData = _calculatePeriodData();
    final totalCost = periodData['totalCost'] as double;
    
    if (totalCost == 0) {
      return {
        'fuelCost': 0.0,
        'fuelPercentage': 0.0,
        'maintenanceCost': 0.0,
        'maintenancePercentage': 0.0,
        'otherCost': 0.0,
        'otherPercentage': 0.0,
      };
    }
    
    final fuelCost = periodData['fuelCost'] as double;
    final maintenanceCost = periodData['maintenanceCost'] as double;
    final otherCost = totalCost - fuelCost - maintenanceCost;
    
    return {
      'fuelCost': fuelCost,
      'fuelPercentage': (fuelCost / totalCost) * 100,
      'maintenanceCost': maintenanceCost,
      'maintenancePercentage': (maintenanceCost / totalCost) * 100,
      'otherCost': otherCost,
      'otherPercentage': (otherCost / totalCost) * 100,
    };
  }
}

/// Painter для диаграммы расходов
class ExpenseChartPainter extends CustomPainter {
  final Map<String, dynamic> data;
  
  const ExpenseChartPainter(this.data);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 2 * 0.8;
    
    final total = data['fuelCost'] + data['maintenanceCost'] + data['otherCost'];
    if (total == 0) return;
    
    double startAngle = -90 * (3.14159 / 180); // Начинаем с верха
    
    // Заправки (синий)
    final fuelSweep = (data['fuelCost'] / total) * 360 * (3.14159 / 180);
    paint.color = Colors.blue;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
      startAngle,
      fuelSweep,
      true,
      paint,
    );
    startAngle += fuelSweep;
    
    // Техобслуживание (зеленый)
    final maintenanceSweep = (data['maintenanceCost'] / total) * 360 * (3.14159 / 180);
    paint.color = Colors.green;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
      startAngle,
      maintenanceSweep,
      true,
      paint,
    );
    startAngle += maintenanceSweep;
    
    // Другие расходы (оранжевый)
    final otherSweep = (data['otherCost'] / total) * 360 * (3.14159 / 180);
    paint.color = Colors.orange;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
      startAngle,
      otherSweep,
      true,
      paint,
    );
    
    // Легенда
    _drawLegend(canvas, size, centerX, centerY, radius);
  }
  
  /// Рисование легенды
  void _drawLegend(Canvas canvas, Size size, double centerX, double centerY, double radius) {
    final legendPaint = Paint()..style = PaintingStyle.fill;
    final textPainter = TextPainter(
      textAlign: TextAlign.left,
    );
    
    // Позиция легенды справа от диаграммы
    final legendX = centerX + radius + 20;
    double legendY = centerY - 30;
    
    // Заправки
    legendPaint.color = Colors.blue;
    canvas.drawRect(Rect.fromLTWH(legendX, legendY, 12, 12), legendPaint);
    
    textPainter.text = TextSpan(
      text: 'Заправки',
      style: const TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(legendX + 20, legendY - 2));
    
    legendY += 25;
    
    // Техобслуживание
    legendPaint.color = Colors.green;
    canvas.drawRect(Rect.fromLTWH(legendX, legendY, 12, 12), legendPaint);
    
    textPainter.text = TextSpan(
      text: 'Техобслуживание',
      style: const TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(legendX + 20, legendY - 2));
    
    legendY += 25;
    
    // Другие расходы
    legendPaint.color = Colors.orange;
    canvas.drawRect(Rect.fromLTWH(legendX, legendY, 12, 12), legendPaint);
    
    textPainter.text = TextSpan(
      text: 'Другие',
      style: const TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(legendX + 20, legendY - 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}