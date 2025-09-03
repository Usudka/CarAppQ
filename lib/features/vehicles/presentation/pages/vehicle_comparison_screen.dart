import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/services/export_service.dart';
import '../../data/models/vehicle.dart';
import '../providers/vehicle_provider.dart';
import '../../../fuel/presentation/providers/fuel_provider.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart';
import '../../../fuel/data/models/fuel_record.dart';
import '../../../maintenance/data/models/maintenance_record.dart';
import '../widgets/comparison_charts_widget.dart';

/// Экран сравнения автомобилей
/// 
/// Отображает сравнительную таблицу характеристик выбранных автомобилей
class VehicleComparisonScreen extends StatefulWidget {
  final List<int> vehicleIds;

  const VehicleComparisonScreen({
    super.key,
    required this.vehicleIds,
  });

  @override
  State<VehicleComparisonScreen> createState() => _VehicleComparisonScreenState();
}

class _VehicleComparisonScreenState extends State<VehicleComparisonScreen> {
  List<Vehicle> _vehicles = [];
  List<List<FuelRecord>> _fuelRecords = [];
  List<List<MaintenanceRecord>> _maintenanceRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVehiclesAndData();
  }

  /// Загрузка данных автомобилей и расходов
  Future<void> _loadVehiclesAndData() async {
    try {
      final vehicleProvider = context.read<VehicleProvider>();
      final fuelProvider = context.read<FuelProvider>();
      final maintenanceProvider = context.read<MaintenanceProvider>();
      
      final vehicles = <Vehicle>[];
      final fuelRecords = <List<FuelRecord>>[];
      final maintenanceRecords = <List<MaintenanceRecord>>[];
      
      for (final id in widget.vehicleIds) {
        final vehicle = vehicleProvider.getVehicleById(id);
        if (vehicle != null) {
          vehicles.add(vehicle);
          
          // Загрузка данных о заправках
          await fuelProvider.loadFuelRecords(vehicleId: id);
          fuelRecords.add(fuelProvider.fuelRecords);
          
          // Загрузка данных о техобслуживании
          await maintenanceProvider.loadMaintenanceRecords(id);
          maintenanceRecords.add(maintenanceProvider.records);
        }
      }
      
      setState(() {
        _vehicles = vehicles;
        _fuelRecords = fuelRecords;
        _maintenanceRecords = maintenanceRecords;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки данных: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Сравнение автомобилей',
        backgroundColor: AppTheme.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVehiclesAndData,
            tooltip: 'Обновить',
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Реализовать функцию обмена сравнением
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Функция обмена будет добавлена в следующих версиях'),
                ),
              );
            },
            tooltip: 'Поделиться',
          ),
          PopupMenuButton<String>(
            onSelected: _handleExport,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'csv',
                child: ListTile(
                  leading: Icon(Icons.table_chart),
                  title: Text('Экспорт в CSV'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'pdf',
                child: ListTile(
                  leading: Icon(Icons.picture_as_pdf),
                  title: Text('Экспорт в PDF'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'json',
                child: ListTile(
                  leading: Icon(Icons.code),
                  title: Text('Экспорт в JSON'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            icon: const Icon(Icons.download),
            tooltip: 'Экспорт',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _vehicles.isEmpty
              ? _buildEmptyState()
              : _buildComparisonContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showComparisonTips,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.lightbulb_outline),
        label: const Text('Советы'),
      ),
    );
  }

  /// Показать советы по сравнению
  void _showComparisonTips() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb,
                  color: AppTheme.infoColor,
                  size: 24,
                ),
                SizedBox(width: 12),
                Text(
                  'Советы по сравнению',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            SizedBox(height: 16),
            const Text(
              '• Сравнивайте автомобили по ключевым параметрам: расход топлива, стоимость обслуживания, общая стоимость владения\n'
              '• Используйте графики для визуального сравнения\n'
              '• Обращайте внимание на сводку внизу экрана\n'
              '• Экспортируйте результаты для дальнейшего анализа\n'
              '• Сравнивайте не более 4 автомобилей одновременно для лучшей читаемости',
              style: TextStyle(height: 1.5),
            ),
            SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Понятно'),
              ),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Содержимое сравнения
  Widget _buildComparisonContent() {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: ResponsiveUtils.getAdaptivePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок
              Text(
                'Сравнение ${_vehicles.length} автомобилей',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // Краткая информация
              Card(
                elevation: 2,
                shadowColor: AppTheme.vehiclesColor.withValues(alpha: 0.2),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info,
                            color: AppTheme.infoColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Информация о сравнении',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _buildInfoChip(
                            context,
                            'Автомобилей',
                            _vehicles.length.toString(),
                            AppTheme.vehiclesColor,
                          ),
                          _buildInfoChip(
                            context,
                            'Заправок',
                            _fuelRecords.fold<int>(0, (sum, records) => sum + records.length).toString(),
                            AppTheme.fuelColor,
                          ),
                          _buildInfoChip(
                            context,
                            'ТО',
                            _maintenanceRecords.fold<int>(0, (sum, records) => sum + records.length).toString(),
                            AppTheme.maintenanceColor,
                          ),
                          _buildInfoChip(
                            context,
                            'Общие расходы',
                            '${NumberFormat('#,###.##', 'ru').format(_calculateTotalSpending())} ₽',
                            AppTheme.successColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Таблица сравнения
              _buildComparisonTable(),
              
              const SizedBox(height: 24),
              
              // Графики сравнения
              ComparisonChartsWidget(
                vehicles: _vehicles,
                fuelRecords: _fuelRecords,
                maintenanceRecords: _maintenanceRecords,
              ),
              
              const SizedBox(height: 24),
              
              // Сводка
              _buildSummarySection(),
              
              const SizedBox(height: 24),
              
              // Рекомендации
              _buildRecommendationsSection(),
            ],
          ),
        );
      },
    );
  }

  /// Виджет информационного чипа
  Widget _buildInfoChip(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Секция рекомендаций
  Widget _buildRecommendationsSection() {
    return Card(
      elevation: 4,
      shadowColor: AppTheme.vehiclesColor.withValues(alpha: 0.2),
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
                    color: AppTheme.infoColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.recommend,
                    color: AppTheme.infoColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Рекомендации',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.infoColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.infoColor.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Text(
                _getComparisonRecommendation(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Вычислить общие расходы
  double _calculateTotalSpending() {
    double total = 0;
    
    // Добавляем расходы на топливо
    for (final records in _fuelRecords) {
      total += records.fold<double>(0, (sum, record) => sum + record.totalCost);
    }
    
    // Добавляем расходы на техобслуживание
    for (final records in _maintenanceRecords) {
      total += records.fold<double>(0, (sum, record) => sum + record.cost);
    }
    
    // Добавляем стоимость покупки
    for (final vehicle in _vehicles) {
      total += vehicle.purchasePrice ?? 0;
    }
    
    return total;
  }

  /// Получить рекомендацию по сравнению
  String _getComparisonRecommendation() {
    // Найти автомобиль с минимальной стоимостью владения
    double minOwnershipCost = double.infinity;
    Vehicle? bestValueVehicle;
    
    for (int i = 0; i < _vehicles.length; i++) {
      final vehicle = _vehicles[i];
      final fuelCost = _fuelRecords[i].fold<double>(0, (sum, record) => sum + record.totalCost);
      final maintenanceCost = _maintenanceRecords[i].fold<double>(0, (sum, record) => sum + record.cost);
      final purchaseCost = vehicle.purchasePrice ?? 0;
      final totalCost = purchaseCost + fuelCost + maintenanceCost;
      
      if (totalCost < minOwnershipCost) {
        minOwnershipCost = totalCost;
        bestValueVehicle = vehicle;
      }
    }
    
    if (bestValueVehicle != null) {
      return 'На основе анализа общих затрат, ${bestValueVehicle.make} ${bestValueVehicle.model} (${bestValueVehicle.year}) является наиболее экономичным выбором.';
    }
    
    return 'Для получения рекомендаций сравните автомобили по ключевым параметрам: расход топлива, стоимость обслуживания и общая стоимость владения.';
  }

  /// Обработка экспорта
  void _handleExport(String format) async {
    try {
      // Показываем индикатор прогресса
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Экспорт данных сравнения...'),
            ],
          ),
        ),
      );
      
      String filePath;
      if (format == 'csv') {
        filePath = await ExportService.instance.exportVehicleComparisonToCsv(
          vehicles: _vehicles,
          fuelRecords: _fuelRecords,
          maintenanceRecords: _maintenanceRecords,
        );
      } else if (format == 'json') {
        filePath = await ExportService.instance.exportVehicleComparisonToJson(
          vehicles: _vehicles,
          fuelRecords: _fuelRecords,
          maintenanceRecords: _maintenanceRecords,
        );
      } else {
        filePath = await ExportService.instance.exportVehicleComparisonToPdf(
          vehicles: _vehicles,
          fuelRecords: _fuelRecords,
          maintenanceRecords: _maintenanceRecords,
        );
      }
      
      // Закрываем индикатор прогресса
      Navigator.of(context).pop();
      
      // Показываем результат
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Данные сравнения экспортированы в: $filePath'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Закрываем индикатор прогресса
      Navigator.of(context).pop();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка экспорта: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Пустое состояние
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.compare_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Автомобили не найдены',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Назад'),
          ),
        ],
      ),
    );
  }

  /// Таблица сравнения
  Widget _buildComparisonTable() {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 20,
          horizontalMargin: 16,
          headingRowColor: MaterialStateProperty.all(
            AppTheme.vehiclesColor.withOpacity(0.1),
          ),
          columns: [
            const DataColumn(
              label: Text(
                'Параметр',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ..._vehicles.map((vehicle) => DataColumn(
              label: SizedBox(
                width: 120,
                child: Text(
                  vehicle.shortName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )),
          ],
          rows: [
            // Марка и модель
            _buildComparisonRow(
              'Марка и модель',
              _vehicles.map((v) => v.fullName).toList(),
            ),
            
            // Год выпуска
            _buildComparisonRow(
              'Год выпуска',
              _vehicles.map((v) => v.year.toString()).toList(),
            ),
            
            // Пробег
            _buildComparisonRow(
              'Пробег',
              _vehicles.map((v) => '${NumberFormat('#,###', 'ru').format(v.currentMileage)} км').toList(),
            ),
            
            // Возраст
            _buildComparisonRow(
              'Возраст',
              _vehicles.map((v) => '${DateTime.now().year - v.year} лет').toList(),
            ),
            
            // Тип топлива
            _buildComparisonRow(
              'Тип топлива',
              _vehicles.map((v) => v.fuelType ?? 'Не указан').toList(),
            ),
            
            // Тип двигателя
            _buildComparisonRow(
              'Двигатель',
              _vehicles.map((v) => v.engineType ?? 'Не указан').toList(),
            ),
            
            // Цвет
            _buildComparisonRow(
              'Цвет',
              _vehicles.map((v) => v.color ?? 'Не указан').toList(),
            ),
            
            // Дата покупки
            _buildComparisonRow(
              'Дата покупки',
              _vehicles.map((v) => v.purchaseDate != null 
                  ? DateFormat('dd.MM.yyyy', 'ru').format(v.purchaseDate!) 
                  : 'Не указана').toList(),
            ),
            
            // Цена покупки
            _buildComparisonRow(
              'Цена покупки',
              _vehicles.map((v) => v.purchasePrice != null 
                  ? '${NumberFormat('#,###.##', 'ru').format(v.purchasePrice)} ₽' 
                  : 'Не указана').toList(),
            ),
            
            // === Расходы на топливо ===
            const DataRow(
              cells: [
                DataCell(
                  Text(
                    'РАСХОДЫ НА ТОПЛИВО',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(Text('')),
                DataCell(Text('')),
                DataCell(Text('')),
                DataCell(Text('')),
              ],
            ),
            
            // Общая стоимость заправок
            _buildComparisonRow(
              'Общая стоимость',
              _fuelRecords.map((records) {
                final totalCost = records.fold<double>(0, (sum, record) => sum + record.totalCost);
                return '${NumberFormat('#,###.##', 'ru').format(totalCost)} ₽';
              }).toList(),
            ),
            
            // Общий объем топлива
            _buildComparisonRow(
              'Объем топлива',
              _fuelRecords.map((records) {
                final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
                return '${NumberFormat('#,###.##', 'ru').format(totalLiters)} л';
              }).toList(),
            ),
            
            // Средний расход топлива
            _buildComparisonRow(
              'Средний расход',
              List.generate(_vehicles.length, (index) {
                final vehicle = _vehicles[index];
                final records = _fuelRecords[index];
                
                if (records.isEmpty || vehicle.currentMileage == 0) {
                  return 'Н/Д';
                }
                
                final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
                final consumption = (totalLiters / vehicle.currentMileage) * 100;
                return '${NumberFormat('#,###.##', 'ru').format(consumption)} л/100км';
              }),
            ),
            
            // Минимальная цена за литр
            _buildComparisonRow(
              'Мин. цена за литр',
              List.generate(_vehicles.length, (index) {
                final records = _fuelRecords[index];
                
                if (records.isEmpty) {
                  return 'Н/Д';
                }
                
                final minPrice = records.map((r) => r.pricePerLiter).reduce(math.min);
                return '${NumberFormat('#,###.##', 'ru').format(minPrice)} ₽';
              }),
            ),
            
            // Максимальная цена за литр
            _buildComparisonRow(
              'Макс. цена за литр',
              List.generate(_vehicles.length, (index) {
                final records = _fuelRecords[index];
                
                if (records.isEmpty) {
                  return 'Н/Д';
                }
                
                final maxPrice = records.map((r) => r.pricePerLiter).reduce(math.max);
                return '${NumberFormat('#,###.##', 'ru').format(maxPrice)} ₽';
              }),
            ),
            
            // Средняя цена за литр
            _buildComparisonRow(
              'Средняя цена за литр',
              List.generate(_vehicles.length, (index) {
                final records = _fuelRecords[index];
                
                if (records.isEmpty) {
                  return 'Н/Д';
                }
                
                final totalCost = records.fold<double>(0, (sum, record) => sum + record.totalCost);
                final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
                final averagePrice = totalLiters > 0 ? totalCost / totalLiters : 0;
                return '${NumberFormat('#,###.##', 'ru').format(averagePrice)} ₽';
              }),
            ),
            
            // === Расходы на техобслуживание ===
            const DataRow(
              cells: [
                DataCell(
                  Text(
                    'РАСХОДЫ НА ТЕХОБСЛУЖИВАНИЕ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(Text('')),
                DataCell(Text('')),
                DataCell(Text('')),
                DataCell(Text('')),
              ],
            ),
            
            // Общая стоимость техобслуживания
            _buildComparisonRow(
              'Общая стоимость',
              _maintenanceRecords.map((records) {
                final totalCost = records.fold<double>(0, (sum, record) => sum + record.cost);
                return '${NumberFormat('#,###.##', 'ru').format(totalCost)} ₽';
              }).toList(),
            ),
            
            // Количество записей техобслуживания
            _buildComparisonRow(
              'Количество записей',
              _maintenanceRecords.map((records) => records.length.toString()).toList(),
            ),
            
            // Средняя стоимость обслуживания
            _buildComparisonRow(
              'Средняя стоимость',
              _maintenanceRecords.map((records) {
                if (records.isEmpty) return 'Н/Д';
                final totalCost = records.fold<double>(0, (sum, record) => sum + record.cost);
                final averageCost = totalCost / records.length;
                return '${NumberFormat('#,###.##', 'ru').format(averageCost)} ₽';
              }).toList(),
            ),
            
            // Самое дорогое ТО
            _buildComparisonRow(
              'Самое дорогое ТО',
              List.generate(_vehicles.length, (index) {
                final records = _maintenanceRecords[index];
                
                if (records.isEmpty) {
                  return 'Н/Д';
                }
                
                final maxCost = records.map((r) => r.cost).reduce(math.max);
                return '${NumberFormat('#,###.##', 'ru').format(maxCost)} ₽';
              }),
            ),
            
            // Самое дешевое ТО
            _buildComparisonRow(
              'Самое дешевое ТО',
              List.generate(_vehicles.length, (index) {
                final records = _maintenanceRecords[index];
                
                if (records.isEmpty) {
                  return 'Н/Д';
                }
                
                final minCost = records.map((r) => r.cost).reduce(math.min);
                return '${NumberFormat('#,###.##', 'ru').format(minCost)} ₽';
              }),
            ),
            
            // === Общая стоимость владения ===
            const DataRow(
              cells: [
                DataCell(
                  Text(
                    'ОБЩАЯ СТОИМОСТЬ ВЛАДЕНИЯ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(Text('')),
                DataCell(Text('')),
                DataCell(Text('')),
                DataCell(Text('')),
              ],
            ),
            
            // Общая стоимость владения
            _buildComparisonRow(
              'Общая стоимость',
              List.generate(_vehicles.length, (index) {
                final vehicle = _vehicles[index];
                final fuelCost = _fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
                final maintenanceCost = _maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
                final purchaseCost = vehicle.purchasePrice ?? 0;
                final totalCost = purchaseCost + fuelCost + maintenanceCost;
                
                return '${NumberFormat('#,###.##', 'ru').format(totalCost)} ₽';
              }),
            ),
            
            // Стоимость владения за км
            _buildComparisonRow(
              'Стоимость за км',
              List.generate(_vehicles.length, (index) {
                final vehicle = _vehicles[index];
                final fuelCost = _fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
                final maintenanceCost = _maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
                final purchaseCost = vehicle.purchasePrice ?? 0;
                final totalCost = purchaseCost + fuelCost + maintenanceCost;
                
                if (vehicle.currentMileage == 0) return 'Н/Д';
                
                final costPerKm = totalCost / vehicle.currentMileage;
                return '${NumberFormat('#,###.##', 'ru').format(costPerKm)} ₽/км';
              }),
            ),
            
            // Стоимость владения в месяц
            _buildComparisonRow(
              'Стоимость в месяц',
              List.generate(_vehicles.length, (index) {
                final vehicle = _vehicles[index];
                final fuelCost = _fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
                final maintenanceCost = _maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
                final purchaseCost = vehicle.purchasePrice ?? 0;
                final totalCost = purchaseCost + fuelCost + maintenanceCost;
                
                if (vehicle.purchaseDate == null) return 'Н/Д';
                
                final monthsOwned = DateTime.now().difference(vehicle.purchaseDate!).inDays / 30;
                if (monthsOwned <= 0) return 'Н/Д';
                
                final costPerMonth = totalCost / monthsOwned;
                return '${NumberFormat('#,###.##', 'ru').format(costPerMonth)} ₽/мес';
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// Строка сравнения
  DataRow _buildComparisonRow(String parameter, List<String> values) {
    return DataRow(
      cells: [
        DataCell(
          Text(
            parameter,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        ...values.map((value) => DataCell(
          Text(
            value,
            textAlign: TextAlign.center,
          ),
        )),
      ],
    );
  }

  /// Секция сводки
  Widget _buildSummarySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Сводка',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Самый новый автомобиль
            _buildSummaryItem(
              'Самый новый',
              _vehicles.reduce((a, b) => a.year > b.year ? a : b).fullName,
              Icons.calendar_today,
              Colors.blue,
            ),
            
            const SizedBox(height: 12),
            
            // С самым большим пробегом
            _buildSummaryItem(
              'Больше всего пробега',
              '${_vehicles.reduce((a, b) => a.currentMileage > b.currentMileage ? a : b).fullName} '
              '(${NumberFormat('#,###', 'ru').format(_vehicles.reduce((a, b) => a.currentMileage > b.currentMileage ? a : b).currentMileage)} км)',
              Icons.speed,
              Colors.green,
            ),
            
            const SizedBox(height: 12),
            
            // Самый старый автомобиль
            _buildSummaryItem(
              'Самый старый',
              _vehicles.reduce((a, b) => a.year < b.year ? a : b).fullName,
              Icons.history,
              Colors.orange,
            ),
            
            const SizedBox(height: 12),
            
            // Самые большие расходы на топливо
            _buildSummaryItem(
              'Самые большие расходы на топливо',
              _getVehicleWithHighestFuelCost(),
              Icons.local_gas_station,
              Colors.red,
            ),
            
            const SizedBox(height: 12),
            
            // Самые большие расходы на техобслуживание
            _buildSummaryItem(
              'Самые большие расходы на ТО',
              _getVehicleWithHighestMaintenanceCost(),
              Icons.build,
              Colors.red,
            ),
            
            const SizedBox(height: 12),
            
            // Самая высокая общая стоимость владения
            _buildSummaryItem(
              'Самая высокая стоимость владения',
              _getVehicleWithHighestOwnershipCost(),
              Icons.account_balance_wallet,
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  /// Получение автомобиля с самыми большими расходами на топливо
  String _getVehicleWithHighestFuelCost() {
    if (_vehicles.isEmpty || _fuelRecords.isEmpty) return 'Н/Д';
    
    double maxCost = 0;
    Vehicle? maxCostVehicle;
    
    for (int i = 0; i < _vehicles.length; i++) {
      final records = _fuelRecords[i];
      final totalCost = records.fold<double>(0, (sum, record) => sum + record.totalCost);
      
      if (totalCost > maxCost) {
        maxCost = totalCost;
        maxCostVehicle = _vehicles[i];
      }
    }
    
    if (maxCostVehicle == null) return 'Н/Д';
    
    return '${maxCostVehicle.fullName} (${NumberFormat('#,###.##', 'ru').format(maxCost)} ₽)';
  }

  /// Получение автомобиля с самыми большими расходами на техобслуживание
  String _getVehicleWithHighestMaintenanceCost() {
    if (_vehicles.isEmpty || _maintenanceRecords.isEmpty) return 'Н/Д';
    
    double maxCost = 0;
    Vehicle? maxCostVehicle;
    
    for (int i = 0; i < _vehicles.length; i++) {
      final records = _maintenanceRecords[i];
      final totalCost = records.fold<double>(0, (sum, record) => sum + record.cost);
      
      if (totalCost > maxCost) {
        maxCost = totalCost;
        maxCostVehicle = _vehicles[i];
      }
    }
    
    if (maxCostVehicle == null) return 'Н/Д';
    
    return '${maxCostVehicle.fullName} (${NumberFormat('#,###.##', 'ru').format(maxCost)} ₽)';
  }

  /// Получение автомобиля с самой высокой общей стоимостью владения
  String _getVehicleWithHighestOwnershipCost() {
    if (_vehicles.isEmpty) return 'Н/Д';
    
    double maxCost = 0;
    Vehicle? maxCostVehicle;
    
    for (int i = 0; i < _vehicles.length; i++) {
      final vehicle = _vehicles[i];
      final fuelCost = _fuelRecords[i].fold<double>(0, (sum, record) => sum + record.totalCost);
      final maintenanceCost = _maintenanceRecords[i].fold<double>(0, (sum, record) => sum + record.cost);
      final purchaseCost = vehicle.purchasePrice ?? 0;
      final totalCost = purchaseCost + fuelCost + maintenanceCost;
      
      if (totalCost > maxCost) {
        maxCost = totalCost;
        maxCostVehicle = vehicle;
      }
    }
    
    if (maxCostVehicle == null) return 'Н/Д';
    
    return '${maxCostVehicle.fullName} (${NumberFormat('#,###.##', 'ru').format(maxCost)} ₽)';
  }

  /// Элемент сводки
  Widget _buildSummaryItem(String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}