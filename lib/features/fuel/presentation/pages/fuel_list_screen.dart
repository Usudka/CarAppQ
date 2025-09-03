import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/services/export_service.dart';
import '../../../../features/vehicles/presentation/providers/vehicle_provider.dart';
import '../providers/fuel_provider.dart';
import '../widgets/fuel_record_card.dart';
import 'add_edit_fuel_screen.dart';

/// Экран списка записей о заправках
/// 
/// Отображает все записи о заправках с возможностью фильтрации и поиска
class FuelListScreen extends StatefulWidget {
  final int? vehicleId;

  const FuelListScreen({
    super.key,
    this.vehicleId,
  });

  @override
  State<FuelListScreen> createState() => _FuelListScreenState();
}

class _FuelListScreenState extends State<FuelListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchVisible = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFuelRecords();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  /// Обработка изменения поискового запроса
  void _onSearchChanged() {
    final provider = context.read<FuelProvider>();
    provider.setSearchQuery(_searchController.text);
  }

  /// Загрузка записей о заправках
  Future<void> _loadFuelRecords() async {
    final provider = context.read<FuelProvider>();
    await provider.loadFuelRecords(vehicleId: widget.vehicleId);
  }

  /// Переключение видимости поисковой строки
  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        final provider = context.read<FuelProvider>();
        provider.clearSearch();
      }
    });
  }

  /// Обработка действий меню
  void _handleMenuAction(String action) {
    final provider = context.read<FuelProvider>();
    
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
      case 'export':
        _showExportDialog();
        break;
    }
  }

  /// Показать диалог фильтров
  void _showFilterDialog() {
    // TODO: Реализовать диалог фильтрации
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Фильтры будут добавлены в следующих обновлениях'),
      ),
    );
  }

  /// Показать статистику
  void _showStatistics() {
    final provider = context.read<FuelProvider>();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Статистика заправок'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Всего записей: ${provider.recordCount}'),
            const SizedBox(height: 8),
            Text('Общая стоимость: ${provider.totalCost.toStringAsFixed(0)} ₽'),
            const SizedBox(height: 8),
            Text('Общий объем: ${provider.totalLiters.toStringAsFixed(1)} л'),
            const SizedBox(height: 8),
            Text('Средняя цена: ${provider.averagePricePerLiter.toStringAsFixed(2)} ₽/л'),
            if (provider.mostPopularStation != null) ...[
              const SizedBox(height: 8),
              Text('Популярная АЗС: ${provider.mostPopularStation}'),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _isSearchVisible
            ? ''
            : widget.vehicleId != null
                ? 'Заправки автомобиля'
                : 'Все заправки',
        backgroundColor: AppTheme.primaryColor,
        actions: [
          if (_isSearchVisible) ...[
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Поиск заправок...',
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
                Navigator.of(context).pushNamed('/analytics/fuel');
              },
              tooltip: 'Аналитика заправок',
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
                  value: 'export',
                  child: ListTile(
                    leading: Icon(Icons.download),
                    title: Text('Экспорт'),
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
      body: Consumer<FuelProvider>(
        builder: (context, provider, child) {
          // Состояние загрузки
          if (provider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Загрузка заправок...'),
                ],
              ),
            );
          }

          // Состояние ошибки
          if (provider.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Ошибка загрузки',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.errorMessage ?? 'Неизвестная ошибка',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.refresh(),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Пустое состояние
          if (!provider.hasRecords) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.local_gas_station_outlined,
                      size: 100,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Нет записей о заправках',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Добавьте первую заправку\\nдля отслеживания расходов',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => AddEditFuelScreen(
                              vehicleId: widget.vehicleId,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Добавить заправку'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.fuelColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final records = provider.fuelRecords;
          
          return Column(
            children: [
              // Статистика заправок
              if (provider.hasRecords)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.fuelColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.fuelColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Всего: ${provider.recordCount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Объем: ${provider.totalLiters.toStringAsFixed(1)} л',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Стоимость: ${provider.totalCost.toStringAsFixed(0)} ₽',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Средняя цена: ${provider.averagePricePerLiter.toStringAsFixed(2)} ₽/л',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Список заправок
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => provider.refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final record = records[index];
                      return FuelRecordCard(
                        record: record,
                        onTap: () {
                          // TODO: Навигация к деталям заправки
                        },
                        onEdit: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AddEditFuelScreen(
                                vehicleId: widget.vehicleId,
                                recordId: record.id,
                              ),
                            ),
                          );
                        },
                        onDelete: () => _showDeleteDialog(record),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddEditFuelScreen(
                vehicleId: widget.vehicleId,
              ),
            ),
          );
        },
        backgroundColor: AppTheme.fuelColor,
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Показать диалог подтверждения удаления
  void _showDeleteDialog(record) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить запись?'),
        content: Text(
          'Вы уверены, что хотите удалить запись о заправке\\n'
          'от ${record.formattedDate}?\\n\\n'
          'Это действие нельзя будет отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final provider = context.read<FuelProvider>();
              final success = await provider.deleteFuelRecord(record.id!);
              
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Запись удалена'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  /// Показать диалог экспорта
  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Экспорт данных'),
        content: const Text('Выберите формат для экспорта данных о заправках:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performFuelExport('pdf');
            },
            child: const Text('PDF'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performFuelExport('csv');
            },
            child: const Text('CSV'),
          ),
        ],
      ),
    );
  }

  /// Выполнение экспорта заправок
  void _performFuelExport(String format) async {
    try {
      final provider = context.read<FuelProvider>();
      final records = provider.fuelRecords;
      
      if (records.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Нет данных для экспорта'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      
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
              Text('Экспорт данных...'),
            ],
          ),
        ),
      );
      
      // Выполняем экспорт
      String filePath;
      if (format == 'pdf') {
        filePath = await ExportService.instance.exportFuelRecordsToPdf(records);
      } else {
        filePath = await ExportService.instance.exportFuelRecordsToCsv(records);
      }
      
      // Закрываем индикатор прогресса
      Navigator.of(context).pop();
      
      // Показываем результат
      if (mounted) {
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