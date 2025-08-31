import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart';
import '../../../fuel/presentation/providers/fuel_provider.dart';

/// Виджет последних активностей
/// 
/// Отображает последние добавленные записи по всем категориям
class RecentActivityWidget extends StatelessWidget {
  const RecentActivityWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Последняя активность',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.timeline,
                      color: AppTheme.primaryColor,
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Consumer3<VehicleProvider, MaintenanceProvider, FuelProvider>(
                  builder: (context, vehicleProvider, maintenanceProvider, fuelProvider, child) {
                    final activities = _getRecentActivities(
                      vehicleProvider,
                      maintenanceProvider,
                      fuelProvider,
                    );
                    
                    if (activities.isEmpty) {
                      return _buildEmptyState(context);
                    }
                    
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activities.length > 5 ? 5 : activities.length,
                      separatorBuilder: (context, index) => const Divider(height: 16),
                      itemBuilder: (context, index) {
                        final activity = activities[index];
                        return _buildActivityItem(context, activity);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Пустое состояние
  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.timeline_outlined,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            'Пока нет активности',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Добавьте автомобили и записи обслуживания',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  /// Создание элемента активности
  Widget _buildActivityItem(BuildContext context, ActivityItem activity) {
    return InkWell(
      onTap: () {
        // Здесь можно добавить навигацию к детальной информации
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: activity.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                activity.icon,
                color: activity.color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    activity.subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              activity.timeAgo,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Получение списка последних активностей
  List<ActivityItem> _getRecentActivities(
    VehicleProvider vehicleProvider,
    MaintenanceProvider maintenanceProvider,
    FuelProvider fuelProvider,
  ) {
    final List<ActivityItem> activities = [];
    
    // Добавляем автомобили
    for (final vehicle in vehicleProvider.vehicles.take(2)) {
      activities.add(ActivityItem(
        title: 'Добавлен автомобиль',
        subtitle: '${vehicle.make} ${vehicle.model}',
        icon: Icons.directions_car,
        color: AppTheme.vehiclesColor,
        date: vehicle.createdAt,
        timeAgo: _getTimeAgo(vehicle.createdAt),
      ));
    }
    
    // Добавляем записи обслуживания
    for (final record in maintenanceProvider.records.take(3)) {
      final vehicle = vehicleProvider.getVehicleById(record.vehicleId);
      activities.add(ActivityItem(
        title: record.serviceType,
        subtitle: vehicle?.shortName ?? 'Автомобиль #${record.vehicleId}',
        icon: Icons.build,
        color: AppTheme.maintenanceColor,
        date: record.serviceDate,
        timeAgo: _getTimeAgo(record.serviceDate),
      ));
    }
    
    // Добавляем заправки
    for (final record in fuelProvider.fuelRecords.take(3)) {
      final vehicle = vehicleProvider.getVehicleById(record.vehicleId);
      activities.add(ActivityItem(
        title: 'Заправка',
        subtitle: '${vehicle?.shortName ?? 'Автомобиль #${record.vehicleId}'} • ${record.liters.toStringAsFixed(1)} л',
        icon: Icons.local_gas_station,
        color: AppTheme.fuelColor,
        date: record.date,
        timeAgo: _getTimeAgo(record.date),
      ));
    }
    
    // Сортируем по дате (новые сначала)
    activities.sort((a, b) => b.date.compareTo(a.date));
    
    return activities;
  }

  /// Получение времени прошедшего с даты
  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} дн. назад';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ч. назад';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} мин. назад';
    } else {
      return 'Только что';
    }
  }
}

/// Элемент активности
class ActivityItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final DateTime date;
  final String timeAgo;

  const ActivityItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.date,
    required this.timeAgo,
  });
}