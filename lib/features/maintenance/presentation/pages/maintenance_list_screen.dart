import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/routes/app_routes.dart';
import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/services/export_service.dart';
import '../providers/maintenance_provider.dart';
import '../widgets/maintenance_record_card.dart';
import 'add_edit_maintenance_screen.dart';
import 'maintenance_detail_screen.dart';

/// Экран списка записей техобслуживания
/// 
/// Отображает все записи техобслуживания с возможностью фильтрации и поиска
class MaintenanceListScreen extends StatefulWidget {
  final int? vehicleId;

  const MaintenanceListScreen({
    super.key,
    this.vehicleId,
  });

  @override
  State<MaintenanceListScreen> createState() => _MaintenanceListScreenState();
}

class _MaintenanceListScreenState extends State<MaintenanceListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchVisible = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMaintenanceRecords();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  /// Загрузка записей техобслуживания
  void _loadMaintenanceRecords() {
    final provider = context.read<MaintenanceProvider>();
    provider.loadMaintenanceRecords(widget.vehicleId);
  }

  /// Обработка изменения поискового запроса
  void _onSearchChanged() {
    final provider = context.read<MaintenanceProvider>();
    provider.setSearchQuery(_searchController.text);
  }

  /// Переключение видимости поисковой строки
  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        final provider = context.read<MaintenanceProvider>();
        provider.clearSearch();
      }
    });
  }

  /// Обработка действий меню
  void _handleMenuAction(String action) {
    final provider = context.read<MaintenanceProvider>();
    
    switch (action) {
      case 'refresh':
        provider.refresh();
        break;
      case 'filter':
        _showFilterDialog();
        break;
      case 'statistics':
        _showStatistics();
        break;
      case 'export_pdf':
        _exportData('pdf');
        break;
      case 'export_csv':
        _exportData('csv');
        break;
    }
  }

  /// Показать диалог фильтров
  void _showFilterDialog() {
    final provider = context.read<MaintenanceProvider>();
    final serviceTypes = provider.serviceTypes;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Фильтры'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String?>(
              value: provider.selectedServiceType,
              decoration: const InputDecoration(
                labelText: 'Тип обслуживания',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Все типы'),
                ),
                ...serviceTypes.map((type) => DropdownMenuItem<String?>(
                  value: type,
                  child: Text(type),
                )),
              ],
              onChanged: (value) {
                provider.setServiceTypeFilter(value);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              provider.clearFilters();
              Navigator.of(context).pop();
            },
            child: const Text('Очистить'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Применить'),
          ),
        ],
      ),
    );
  }

  /// Показать статистику
  void _showStatistics() {
    final provider = context.read<MaintenanceProvider>();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Статистика техобслуживания'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Всего записей: ${provider.recordCount}'),
            const SizedBox(height: 8),
            Text('Общая стоимость: ${provider.totalCost.toStringAsFixed(0)} ₽'),
            const SizedBox(height: 8),
            Text('Уникальных типов: ${provider.serviceTypes.length}'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  /// Экспорт данных
  Future<void> _exportData(String format) async {
    try {
      final provider = context.read<MaintenanceProvider>();
      final records = provider.getAllRecords();
      
      if (records.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Нет данных для экспорта'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
      
      // Показываем индикатор прогресса
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Экспорт данных...'),
              ],
            ),
          ),
        );
      }
      
      // Выполняем экспорт
      String filePath;
      if (format == 'pdf') {
        filePath = await ExportService.instance.exportMaintenanceRecordsToPdf(records);
      } else {
        filePath = await ExportService.instance.exportMaintenanceRecordsToCsv(records);
      }
      
      // Закрываем индикатор прогресса
      if (mounted) {
        Navigator.of(context).pop();
        
        // Показываем результат
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Данные экспортированы в: $filePath'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      // Закрываем индикатор прогресса
      if (mounted) {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _isSearchVisible
            ? ''
            : widget.vehicleId != null 
                ? 'Техобслуживание' 
                : 'Все записи техобслуживания',
        backgroundColor: AppTheme.primaryColor,
        actions: [
          if (_isSearchVisible) ...[
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Поиск записей...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _toggleSearch,
              tooltip: 'Закрыть поиск',
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: _toggleSearch,
              tooltip: 'Поиск',
            ),
            IconButton(
              icon: const Icon(Icons.analytics),
              onPressed: () {
                Navigator.of(context).pushNamed('/analytics/maintenance');
              },
              tooltip: 'Аналитика ТО',
            ),
            PopupMenuButton<String>(
              onSelected: _handleMenuAction,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'refresh',
                  child: ListTile(
                    leading: Icon(Icons.refresh),
                    title: Text('Обновить'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'filter',
                  child: ListTile(
                    leading: Icon(Icons.filter_list),
                    title: Text('Фильтры'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'statistics',
                  child: ListTile(
                    leading: Icon(Icons.analytics),
                    title: Text('Статистика'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'export_pdf',
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf),
                    title: Text('Экспорт в PDF'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: 'export_csv',
                  child: ListTile(
                    leading: Icon(Icons.table_chart),
                    title: Text('Экспорт в CSV'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
              icon: const Icon(Icons.more_vert),
              tooltip: 'Дополнительные действия',
            ),
          ],
        ],
      ),
      body: Consumer<MaintenanceProvider>(
        builder: (context, provider, child) {
          // Состояние загрузки
          if (provider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Загрузка записей техобслуживания...'),
                ],
              ),
            );
          }

          // Состояние ошибки
          if (provider.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ошибка загрузки',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.errorMessage ?? 'Неизвестная ошибка',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: () => provider.refresh(),
                          child: const Text('Повторить'),
                        ),
                        const SizedBox(width: 12),
                        TextButton(
                          onPressed: () => provider.clearError(),
                          child: const Text('Скрыть'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }

          // Пустое состояние
          if (!provider.hasRecords) {
            return _buildEmptyState(context);
          }

          // Список записей техобслуживания
          return RefreshIndicator(
            onRefresh: () => provider.refresh(),
            child: Column(
              children: [
                // Информация о поиске и фильтрах
                if (provider.searchQuery.isNotEmpty || provider.selectedServiceType != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Text(
                      _buildFilterInfo(provider),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),

                // Список записей
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.records.length,
                    itemBuilder: (context, index) {
                      final record = provider.records[index];
                      return MaintenanceRecordCard(
                        record: record,
                        onTap: () => _navigateToRecordDetails(record),
                        onEdit: () => _navigateToEditRecord(record),
                        onDelete: () => _confirmDeleteRecord(record),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddRecord(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Построить пустое состояние
  Widget _buildEmptyState(BuildContext context) {
    final provider = context.read<MaintenanceProvider>();
    
    if (provider.searchQuery.isNotEmpty || provider.selectedServiceType != null) {
      return _buildEmptySearchState(context);
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.build_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Нет записей техобслуживания',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Добавьте первую запись о техническом\nобслуживании вашего автомобиля',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _navigateToAddRecord(),
              icon: const Icon(Icons.add),
              label: const Text('Добавить запись'),
            ),
          ],
        ),
      ),
    );
  }

  /// Построить состояние пустого поиска
  Widget _buildEmptySearchState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Записи не найдены',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Попробуйте изменить параметры поиска\nили добавить новую запись',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: () {
                    final provider = context.read<MaintenanceProvider>();
                    provider.clearFilters();
                  },
                  child: const Text('Очистить фильтры'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddRecord(),
                  icon: const Icon(Icons.add),
                  label: const Text('Добавить запись'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Построить информацию о фильтрах
  String _buildFilterInfo(MaintenanceProvider provider) {
    final List<String> info = [];
    
    if (provider.searchQuery.isNotEmpty) {
      info.add('Поиск: "${provider.searchQuery}"');
    }
    
    if (provider.selectedServiceType != null) {
      info.add('Тип: ${provider.selectedServiceType}');
    }
    
    info.add('Найдено: ${provider.recordCount}');
    
    return info.join(' • ');
  }

  /// Навигация к деталям записи
  void _navigateToRecordDetails(record) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MaintenanceDetailScreen(record: record),
      ),
    );

    // Если запись была удалена, обновляем список
    if (result == true) {
      _loadMaintenanceRecords();
    }
  }

  /// Навигация к редактированию записи
  void _navigateToEditRecord(record) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditMaintenanceScreen(
          recordId: record.id,
          vehicleId: record.vehicleId,
        ),
      ),
    );

    // Если запись была сохранена, обновляем список
    if (result == true) {
      _loadMaintenanceRecords();
    }
  }

  /// Навигация к добавлению записи
  void _navigateToAddRecord() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditMaintenanceScreen(
          vehicleId: widget.vehicleId,
        ),
      ),
    );

    // Если запись была сохранена, обновляем список
    if (result == true) {
      _loadMaintenanceRecords();
    }
  }

  /// Подтверждение удаления записи
  void _confirmDeleteRecord(record) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить запись?'),
        content: Text('Вы уверены, что хотите удалить запись "${record.serviceType}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              final provider = context.read<MaintenanceProvider>();
              provider.deleteMaintenanceRecord(record.id!);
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