import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../data/models/maintenance_record.dart';

/// Экран детального просмотра записи техобслуживания
/// 
/// Отображает подробную информацию о записи техобслуживания
/// с возможностью редактирования и удаления
class MaintenanceDetailScreen extends StatelessWidget {
  final MaintenanceRecord record;

  const MaintenanceDetailScreen({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Детали обслуживания',
        backgroundColor: AppTheme.maintenanceColor,
        actions: [
          IconButton(
            onPressed: () => _editRecord(context),
            icon: const Icon(Icons.edit),
            tooltip: 'Редактировать',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _deleteRecord(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete),
                  title: Text('Удалить запись'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),

        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Заголовок с иконкой
          _buildHeader(context),
          const SizedBox(height: 24),
          
          // Основная информация
          _buildInfoSection(context),
          const SizedBox(height: 24),
          
          // Детали обслуживания
          if (record.description != null && record.description!.isNotEmpty)
            _buildDescriptionSection(context),
        ],
      ),
    );
  }

  /// Построение заголовка с иконкой
  Widget _buildHeader(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Иконка типа обслуживания
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  record.serviceIcon,
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Название типа обслуживания
            Text(
              record.serviceType,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            
            // Дата обслуживания
            Text(
              DateFormat('dd MMMM yyyy', 'ru').format(record.serviceDate),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Построение секции с основной информацией
  Widget _buildInfoSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Основная информация',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Стоимость
            _buildInfoRow(
              context,
              'Стоимость',
              record.formattedCost,
              Icons.attach_money,
              Colors.green,
            ),
            
            // Пробег
            _buildInfoRow(
              context,
              'Пробег при обслуживании',
              '${NumberFormat('#,###', 'ru').format(record.mileageAtService)} км',
              Icons.speed,
              Colors.blue,
            ),
            
            // Дата создания
            _buildInfoRow(
              context,
              'Дата записи',
              DateFormat('dd.MM.yyyy HH:mm', 'ru').format(record.createdAt),
              Icons.schedule,
              Colors.grey,
            ),
            
            // Поставщик услуг (если указан)
            if (record.serviceProvider != null && record.serviceProvider!.isNotEmpty)
              _buildInfoRow(
                context,
                'Поставщик услуг',
                record.serviceProvider!,
                Icons.business,
                Colors.orange,
              ),
          ],
        ),
      ),
    );
  }

  /// Построение секции с описанием
  Widget _buildDescriptionSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Описание работ',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                record.description!,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Построение строки информации
  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Редактирование записи
  void _editRecord(BuildContext context) {
    // TODO: Навигация к экрану редактирования
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Функция редактирования будет добавлена позже'),
      ),
    );
  }

  /// Удаление записи
  void _deleteRecord(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить запись?'),
        content: Text(
          'Вы уверены, что хотите удалить запись о техобслуживании "${record.serviceType}"?\n\nЭто действие нельзя будет отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(true); // Возвращаемся с результатом удаления
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Запись удалена'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }
}