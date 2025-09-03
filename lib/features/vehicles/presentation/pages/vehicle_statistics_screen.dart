import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../providers/vehicle_provider.dart';
import '../../data/models/vehicle.dart';

/// Экран статистики автомобилей
/// 
/// Отображает детальную аналитику по всем автомобилям
class VehicleStatisticsScreen extends StatefulWidget {
  const VehicleStatisticsScreen({super.key});

  @override
  State<VehicleStatisticsScreen> createState() => _VehicleStatisticsScreenState();
}

class _VehicleStatisticsScreenState extends State<VehicleStatisticsScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _statistics;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  /// Загрузка статистики
  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
    });

    final vehicleProvider = context.read<VehicleProvider>();
    await vehicleProvider.loadVehicles();
    final stats = await vehicleProvider.getStatistics();

    setState(() {
      _statistics = stats;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Статистика автомобилей',
        backgroundColor: AppTheme.vehiclesColor,
        actions: [
          IconButton(
            onPressed: _loadStatistics,
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Consumer<VehicleProvider>(
              builder: (context, vehicleProvider, child) {
                if (vehicleProvider.vehicles.isEmpty) {
                  return _buildEmptyState(context);
                }

                return RefreshIndicator(
                  onRefresh: _loadStatistics,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Общая статистика
                      _buildGeneralStats(context, vehicleProvider),
                      const SizedBox(height: 24),

                      // Статистика по возрасту
                      _buildAgeStats(context, vehicleProvider),
                      const SizedBox(height: 24),

                      // Статистика по маркам
                      _buildBrandStats(context, vehicleProvider),
                      const SizedBox(height: 24),

                      // Статистика по пробегу
                      _buildMileageStats(context, vehicleProvider),
                      const SizedBox(height: 24),

                      // Топ автомобили
                      _buildTopVehicles(context, vehicleProvider),
                    ],
                  ),
                );
              },
            ),
    );
  }

  /// Пустое состояние
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Нет данных для анализа',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Добавьте автомобили для просмотра статистики',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Общая статистика
  Widget _buildGeneralStats(BuildContext context, VehicleProvider provider) {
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
                    color: AppTheme.vehiclesColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.analytics, color: AppTheme.vehiclesColor),
                ),
                const SizedBox(width: 12),
                Text(
                  'Общая статистика',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Всего автомобилей',
                    provider.vehicleCount.toString(),
                    Icons.directions_car,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Общий пробег',
                    '${NumberFormat('#,###', 'ru').format(provider.totalMileage)} км',
                    Icons.speed,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Средний возраст',
                    '${provider.averageAge.toStringAsFixed(1)} лет',
                    Icons.calendar_today,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Популярная марка',
                    provider.mostPopularMake ?? 'Н/Д',
                    Icons.star,
                    Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Статистика по возрасту
  Widget _buildAgeStats(BuildContext context, VehicleProvider provider) {
    final ageGroups = <String, int>{
      'Новые (0-3 года)': 0,
      'Средние (4-7 лет)': 0,
      'Старые (8-15 лет)': 0,
      'Винтажные (15+ лет)': 0,
    };

    for (final vehicle in provider.vehicles) {
      final age = vehicle.age;
      if (age <= 3) {
        ageGroups['Новые (0-3 года)'] = ageGroups['Новые (0-3 года)']! + 1;
      } else if (age <= 7) {
        ageGroups['Средние (4-7 лет)'] = ageGroups['Средние (4-7 лет)']! + 1;
      } else if (age <= 15) {
        ageGroups['Старые (8-15 лет)'] = ageGroups['Старые (8-15 лет)']! + 1;
      } else {
        ageGroups['Винтажные (15+ лет)'] = ageGroups['Винтажные (15+ лет)']! + 1;
      }
    }

    return Card(
      elevation: 4,
      shadowColor: AppTheme.infoColor.withValues(alpha: 0.2),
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
                  child: Icon(Icons.calendar_view_day, color: AppTheme.infoColor),
                ),
                const SizedBox(width: 12),
                Text(
                  'Распределение по возрасту',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ...ageGroups.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildProgressRow(
                context,
                entry.key,
                entry.value,
                provider.vehicleCount,
                _getAgeGroupColor(entry.key),
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  /// Статистика по маркам
  Widget _buildBrandStats(BuildContext context, VehicleProvider provider) {
    final brandCount = <String, int>{};
    for (final vehicle in provider.vehicles) {
      brandCount[vehicle.make] = (brandCount[vehicle.make] ?? 0) + 1;
    }

    final sortedBrands = brandCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      elevation: 4,
      shadowColor: AppTheme.successColor.withValues(alpha: 0.2),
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
                    color: AppTheme.successColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.star, color: AppTheme.successColor),
                ),
                const SizedBox(width: 12),
                Text(
                  'Популярные марки',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ...sortedBrands.take(5).map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildProgressRow(
                context,
                entry.key,
                entry.value,
                provider.vehicleCount,
                _getBrandColor(entry.key),
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  /// Статистика по пробегу
  Widget _buildMileageStats(BuildContext context, VehicleProvider provider) {
    final mileageGroups = <String, int>{
      'Малый (0-50К км)': 0,
      'Средний (50-150К км)': 0,
      'Большой (150-300К км)': 0,
      'Очень большой (300К+ км)': 0,
    };

    for (final vehicle in provider.vehicles) {
      final mileage = vehicle.currentMileage;
      if (mileage <= 50000) {
        mileageGroups['Малый (0-50К км)'] = mileageGroups['Малый (0-50К км)']! + 1;
      } else if (mileage <= 150000) {
        mileageGroups['Средний (50-150К км)'] = mileageGroups['Средний (50-150К км)']! + 1;
      } else if (mileage <= 300000) {
        mileageGroups['Большой (150-300К км)'] = mileageGroups['Большой (150-300К км)']! + 1;
      } else {
        mileageGroups['Очень большой (300К+ км)'] = mileageGroups['Очень большой (300К+ км)']! + 1;
      }
    }

    return Card(
      elevation: 4,
      shadowColor: AppTheme.warningColor.withValues(alpha: 0.2),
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
                    color: AppTheme.warningColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.speed, color: AppTheme.warningColor),
                ),
                const SizedBox(width: 12),
                Text(
                  'Распределение по пробегу',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ...mileageGroups.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildProgressRow(
                context,
                entry.key,
                entry.value,
                provider.vehicleCount,
                _getMileageGroupColor(entry.key),
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  /// Топ автомобили
  Widget _buildTopVehicles(BuildContext context, VehicleProvider provider) {
    final sortedVehicles = provider.vehicles.toList()
      ..sort((a, b) => b.currentMileage.compareTo(a.currentMileage));

    return Card(
      elevation: 4,
      shadowColor: AppTheme.secondaryColor.withValues(alpha: 0.2),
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
                    color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.leaderboard, color: AppTheme.secondaryColor),
                ),
                const SizedBox(width: 12),
                Text(
                  'Топ по пробегу',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ...sortedVehicles.take(3).toList().asMap().entries.map((entry) {
              final index = entry.key;
              final vehicle = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildVehicleRankCard(
                  context,
                  index + 1,
                  vehicle,
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  /// Карточка статистики
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Строка с прогресс-баром
  Widget _buildProgressRow(
    BuildContext context,
    String label,
    int value,
    int total,
    Color color,
  ) {
    final percentage = total > 0 ? (value / total) : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              '$value (${(percentage * 100).toStringAsFixed(0)}%)',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  /// Карточка рейтинга автомобиля
  Widget _buildVehicleRankCard(
    BuildContext context,
    int rank,
    Vehicle vehicle,
  ) {
    Color rankColor;
    IconData rankIcon;
    
    switch (rank) {
      case 1:
        rankColor = Colors.amber;
        rankIcon = Icons.looks_one;
        break;
      case 2:
        rankColor = Colors.grey;
        rankIcon = Icons.looks_two;
        break;
      case 3:
        rankColor = Colors.brown;
        rankIcon = Icons.looks_3;
        break;
      default:
        rankColor = Colors.blue;
        rankIcon = Icons.star;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: rankColor.withOpacity(0.3)),
        color: rankColor.withOpacity(0.05),
      ),
      child: Row(
        children: [
          Icon(
            rankIcon,
            color: rankColor,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle.fullName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  '${NumberFormat('#,###', 'ru').format(vehicle.currentMileage)} км',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                if (vehicle.licensePlate != null)
                  Text(
                    vehicle.licensePlate!,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Цвет группы возраста
  Color _getAgeGroupColor(String group) {
    switch (group) {
      case 'Новые (0-3 года)':
        return Colors.green;
      case 'Средние (4-7 лет)':
        return Colors.blue;
      case 'Старые (8-15 лет)':
        return Colors.orange;
      case 'Винтажные (15+ лет)':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Цвет марки
  Color _getBrandColor(String brand) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.indigo,
    ];
    return colors[brand.hashCode % colors.length];
  }

  /// Цвет группы пробега
  Color _getMileageGroupColor(String group) {
    switch (group) {
      case 'Малый (0-50К км)':
        return Colors.green;
      case 'Средний (50-150К км)':
        return Colors.blue;
      case 'Большой (150-300К км)':
        return Colors.orange;
      case 'Очень большой (300К+ км)':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}