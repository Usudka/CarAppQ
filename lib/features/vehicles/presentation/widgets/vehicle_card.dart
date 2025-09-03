import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/vehicle.dart';
import '../../../../shared/constants/app_theme.dart';

/// Виджет карточки автомобиля
/// 
/// Отображает основную информацию об автомобиле
/// с возможностью взаимодействия и быстрых действий
class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onAddMaintenance;
  final VoidCallback? onAddFuel;
  final bool showActions;
  final int? maintenanceCount; // Added maintenance count
  final int? fuelCount; // Added fuel count
  final double? totalSpending; // Added total spending

  const VehicleCard({
    super.key,
    required this.vehicle,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onAddMaintenance,
    this.onAddFuel,
    this.showActions = true,
    this.maintenanceCount,
    this.fuelCount,
    this.totalSpending,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок с иконкой и названием
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).primaryColor.withOpacity(0.2),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.directions_car,
                      color: Theme.of(context).primaryColor,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vehicle.fullName,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (vehicle.licensePlate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.vehiclesColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.vehiclesColor.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              vehicle.licensePlate!,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.vehiclesColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (showActions)
                    PopupMenuButton<String>(
                      onSelected: _handleMenuAction,
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: ListTile(
                            leading: Icon(Icons.edit),
                            title: Text('Редактировать'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'maintenance',
                          child: ListTile(
                            leading: Icon(Icons.build),
                            title: Text('Добавить обслуживание'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'fuel',
                          child: ListTile(
                            leading: Icon(Icons.local_gas_station),
                            title: Text('Добавить заправку'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const PopupMenuDivider(),
                        const PopupMenuItem(
                          value: 'delete',
                          child: ListTile(
                            leading: Icon(Icons.delete),
                            title: Text('Удалить'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                      icon: const Icon(Icons.more_vert),
                      tooltip: 'Действия',
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // Информация об автомобиле
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      context,
                      'Пробег',
                      '${_formatMileage(vehicle.currentMileage)} км',
                      Icons.speed,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInfoItem(
                      context,
                      'Возраст',
                      '${vehicle.age} ${_getYearWord(vehicle.age)}',
                      Icons.calendar_today,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Дополнительная информация
              if (vehicle.color != null || vehicle.fuelType != null)
                Row(
                  children: [
                    if (vehicle.color != null)
                      Expanded(
                        child: _buildInfoItem(
                          context,
                          'Цвет',
                          vehicle.color!,
                          Icons.palette,
                        ),
                      ),
                    if (vehicle.color != null && vehicle.fuelType != null)
                      const SizedBox(width: 16),
                    if (vehicle.fuelType != null)
                      Expanded(
                        child: _buildInfoItem(
                          context,
                          'Топливо',
                          vehicle.fuelType!,
                          Icons.local_gas_station,
                        ),
                      ),
                  ],
                ),

              // Статистика (если доступна)
              if (showActions && (maintenanceCount != null || fuelCount != null || totalSpending != null)) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      if (maintenanceCount != null)
                        _buildStatItem(
                          context,
                          'ТО',
                          maintenanceCount.toString(),
                          Icons.build,
                          Colors.orange,
                        ),
                      if (maintenanceCount != null && fuelCount != null)
                        const SizedBox(width: 16),
                      if (fuelCount != null)
                        _buildStatItem(
                          context,
                          'Заправки',
                          fuelCount.toString(),
                          Icons.local_gas_station,
                          Colors.purple,
                        ),
                      if ((maintenanceCount != null || fuelCount != null) && totalSpending != null)
                        const SizedBox(width: 16),
                      if (totalSpending != null)
                        _buildStatItem(
                          context,
                          'Расходы',
                          '${NumberFormat('#,###.##', 'ru').format(totalSpending)} ₽',
                          Icons.account_balance_wallet,
                          Colors.green,
                        ),
                    ],
                  ),
                ),
              ],

              // Индикаторы статуса (заглушка для будущей функциональности)
              if (showActions && maintenanceCount == null && fuelCount == null && totalSpending == null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildStatusChip(
                      context,
                      'Техобслуживание',
                      'Все в порядке',
                      Colors.green,
                    ),
                    const SizedBox(width: 8),
                    _buildStatusChip(
                      context,
                      'Заправки',
                      '2 дня назад',
                      Colors.blue,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Элемент информации с иконкой
  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Элемент статистики с иконкой
  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Чип статуса
  Widget _buildStatusChip(
    BuildContext context,
    String label,
    String status,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Форматирование пробега
  String _formatMileage(int mileage) {
    if (mileage >= 1000000) {
      return '${(mileage / 1000000).toStringAsFixed(1)}М';
    } else if (mileage >= 1000) {
      return '${(mileage / 1000).toStringAsFixed(0)}К';
    } else {
      return mileage.toString();
    }
  }

  /// Получение правильной формы слова "год"
  String _getYearWord(int years) {
    if (years % 10 == 1 && years % 100 != 11) {
      return 'год';
    } else if ([2, 3, 4].contains(years % 10) && ![12, 13, 14].contains(years % 100)) {
      return 'года';
    } else {
      return 'лет';
    }
  }

  /// Обработка действий меню
  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        onEdit?.call();
        break;
      case 'maintenance':
        onAddMaintenance?.call();
        break;
      case 'fuel':
        onAddFuel?.call();
        break;
      case 'delete':
        onDelete?.call();
        break;
    }
  }
}

/// Компактная версия карточки автомобиля
/// 
/// Для использования в списках или небольших пространствах
class CompactVehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback? onTap;
  final bool isSelected;

  const CompactVehicleCard({
    super.key,
    required this.vehicle,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: isSelected 
          ? Theme.of(context).primaryColor.withOpacity(0.1)
          : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).primaryColor.withOpacity(0.3),
                    width: isSelected ? 0 : 1,
                  ),
                ),
                child: Icon(
                  Icons.directions_car,
                  color: isSelected 
                      ? Colors.white
                      : Theme.of(context).primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.shortName,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isSelected 
                            ? Theme.of(context).primaryColor
                            : null,
                      ),
                    ),
                    if (vehicle.licensePlate != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.vehiclesColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.vehiclesColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          vehicle.licensePlate!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.vehiclesColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}