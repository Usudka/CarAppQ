import 'package:flutter/material.dart';

import '../../data/models/vehicle.dart';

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

  const VehicleCard({
    super.key,
    required this.vehicle,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onAddMaintenance,
    this.onAddFuel,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок с иконкой и названием
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.directions_car,
                      color: Theme.of(context).primaryColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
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
                          Text(
                            vehicle.licensePlate!,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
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
                            leading: Icon(Icons.delete, color: Colors.red),
                            title: Text('Удалить', style: TextStyle(color: Colors.red)),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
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

              // Индикаторы статуса (заглушка для будущей функциональности)
              if (showActions) ...[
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

  /// Чип статуса
  Widget _buildStatusChip(
    BuildContext context,
    String label,
    String status,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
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
              fontWeight: FontWeight.w500,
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
      color: isSelected 
          ? Theme.of(context).primaryColor.withOpacity(0.1)
          : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.directions_car,
                  color: isSelected 
                      ? Colors.white
                      : Theme.of(context).primaryColor,
                  size: 20,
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
                        fontWeight: FontWeight.w500,
                        color: isSelected 
                            ? Theme.of(context).primaryColor
                            : null,
                      ),
                    ),
                    if (vehicle.licensePlate != null)
                      Text(
                        vehicle.licensePlate!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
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