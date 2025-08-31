import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

import '../../../../core/services/maintenance_reminder_service.dart';
import '../../../../features/vehicles/presentation/providers/vehicle_provider.dart';
import '../../../../shared/constants/app_theme.dart';

/// Виджет для отображения напоминаний о техобслуживании на главном экране
class MaintenanceRemindersWidget extends StatefulWidget {
  const MaintenanceRemindersWidget({super.key});

  @override
  State<MaintenanceRemindersWidget> createState() => _MaintenanceRemindersWidgetState();
}

class _MaintenanceRemindersWidgetState extends State<MaintenanceRemindersWidget> {
  List<MaintenanceReminder> _reminders = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  /// Загрузка списка напоминаний
  Future<void> _loadReminders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final reminders = await MaintenanceReminderService.instance.checkAllMaintenanceReminders();
      // Сортируем по срочности (просроченные первыми)
      reminders.sort((a, b) {
        if (a.isOverdue && !b.isOverdue) return -1;
        if (!a.isOverdue && b.isOverdue) return 1;
        return a.daysUntilDue.compareTo(b.daysUntilDue);
      });
      
      // Ограничиваем до 5 самых срочных
      final limitedReminders = reminders.length > 5 ? reminders.sublist(0, 5) : reminders;
      
      if (mounted) {
        setState(() {
          _reminders = limitedReminders;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Ошибка загрузки напоминаний: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  /// Обновление списка напоминаний
  Future<void> _refreshReminders() async {
    await _loadReminders();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок виджета
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Напоминания о ТО',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: _refreshReminders,
                  tooltip: 'Обновить',
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Содержимое виджета
            _buildContent(),
          ],
        ),
      ),
    );
  }

  /// Построение содержимого виджета
  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          children: [
            Text(
              _errorMessage,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loadReminders,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_reminders.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(
              MdiIcons.checkCircleOutline,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            const Text(
              'Нет активных напоминаний',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Список напоминаний
        for (final reminder in _reminders)
          _buildReminderItem(reminder),
        
        // Кнопка "Показать все"
        if (_reminders.length >= 5)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextButton(
              onPressed: () {
                // TODO: Переход к экрану всех напоминаний
              },
              child: const Text('Показать все напоминания'),
            ),
          ),
      ],
    );
  }

  /// Построение элемента списка напоминаний
  Widget _buildReminderItem(MaintenanceReminder reminder) {
    final isOverdue = reminder.isOverdue;
    final daysUntilDue = reminder.daysUntilDue;
    final kmUntilDue = reminder.kmUntilDue;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isOverdue 
            ? AppTheme.errorColor.withOpacity(0.1)
            : Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isOverdue 
              ? AppTheme.errorColor
              : Theme.of(context).colorScheme.primary,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок напоминания
          Row(
            children: [
              Icon(
                isOverdue ? MdiIcons.alertCircle : MdiIcons.calendarClock,
                size: 20,
                color: isOverdue ? AppTheme.errorColor : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${reminder.vehicleName} - ${reminder.serviceType}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Информация о сроках
          if (isOverdue)
            Text(
              'Просрочено на ${-daysUntilDue} дней',
              style: TextStyle(
                color: AppTheme.errorColor,
                fontWeight: FontWeight.w500,
              ),
            )
          else if (daysUntilDue == 0)
            const Text(
              'Сегодня день ТО!',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.w500,
              ),
            )
          else
            Text(
              'Осталось $daysUntilDue дней',
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.w500,
              ),
            ),
          
          // Информация о пробеге (если доступна)
          if (kmUntilDue != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                kmUntilDue > 0 
                    ? 'Осталось $kmUntilDue км' 
                    : 'Пробег превышен на ${-kmUntilDue} км',
                style: TextStyle(
                  color: kmUntilDue > 0 ? Colors.green : AppTheme.errorColor,
                  fontSize: 12,
                ),
              ),
            ),
          
          // Последнее обслуживание
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Последнее: ${_formatDate(reminder.lastServiceDate)}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Форматирование даты для отображения
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}