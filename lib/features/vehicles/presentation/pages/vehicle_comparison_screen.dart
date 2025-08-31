import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../data/models/vehicle.dart';
import '../providers/vehicle_provider.dart';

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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  /// Загрузка данных автомобилей
  Future<void> _loadVehicles() async {
    try {
      final provider = context.read<VehicleProvider>();
      final vehicles = <Vehicle>[];
      
      for (final id in widget.vehicleIds) {
        final vehicle = provider.getVehicleById(id);
        if (vehicle != null) {
          vehicles.add(vehicle);
        }
      }
      
      setState(() {
        _vehicles = vehicles;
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
      appBar: AppBar(
        backgroundColor: AppTheme.vehiclesColor,
        foregroundColor: Colors.white,
        title: const Text('Сравнение автомобилей'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVehicles,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _vehicles.isEmpty
              ? _buildEmptyState()
              : _buildComparisonContent(),
    );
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

  /// Содержимое сравнения
  Widget _buildComparisonContent() {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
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
              
              // Таблица сравнения
              _buildComparisonTable(),
              
              const SizedBox(height: 24),
              
              // Сводка
              _buildSummarySection(),
            ],
          ),
        );
      },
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
          ],
        ),
      ),
    );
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