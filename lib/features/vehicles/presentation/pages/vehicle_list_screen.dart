import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/routes/app_routes.dart';
import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/services/export_service.dart';
import '../../data/models/vehicle.dart';
import '../providers/vehicle_provider.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart'; // Added import
import '../../../fuel/presentation/providers/fuel_provider.dart'; // Added import
import '../widgets/vehicle_card.dart';
import 'vehicle_statistics_screen.dart';
import 'vehicle_comparison_screen.dart';
import '../../../fuel/presentation/pages/fuel_list_screen.dart'; // Added import

/// Экран списка автомобилей
/// 
/// Отображает все автомобили пользователя с возможностью поиска,
/// сортировки и быстрого доступа к основным функциям
class VehicleListScreen extends StatefulWidget {
  const VehicleListScreen({super.key});

  @override
  State<VehicleListScreen> createState() => _VehicleListScreenState();
}

class _VehicleListScreenState extends State<VehicleListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchVisible = false;
  bool _isSelectionMode = false;
  final Set<int> _selectedVehicleIds = {};
  String _currentFilter = 'all'; // all, recent, old, highMileage
  final TextEditingController _minYearController = TextEditingController();
  final TextEditingController _maxYearController = TextEditingController();
  final TextEditingController _maxMileageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _minYearController.dispose();
    _maxYearController.dispose();
    _maxMileageController.dispose();
    super.dispose();
  }

  /// Обработка изменения поискового запроса
  void _onSearchChanged() {
    final provider = context.read<VehicleProvider>();
    provider.setSearchQuery(_searchController.text);
  }

  /// Переключение видимости поисковой строки
  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        final provider = context.read<VehicleProvider>();
        provider.clearSearch();
      }
    });
  }

  /// Переключение режима выделения
  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedVehicleIds.clear();
      }
    });
  }

  /// Переключение выделения автомобиля
  void _toggleVehicleSelection(int vehicleId) {
    setState(() {
      if (_selectedVehicleIds.contains(vehicleId)) {
        _selectedVehicleIds.remove(vehicleId);
      } else {
        _selectedVehicleIds.add(vehicleId);
      }
    });
  }

  /// Выделить все автомобили
  void _selectAllVehicles() {
    final provider = context.read<VehicleProvider>();
    setState(() {
      _selectedVehicleIds.clear();
      _selectedVehicleIds.addAll(provider.vehicles.map((v) => v.id!));
    });
  }

  /// Снять все выделения
  void _clearAllSelections() {
    setState(() {
      _selectedVehicleIds.clear();
    });
  }

  /// Обработка действий меню
  void _handleMenuAction(String action) {
    final provider = context.read<VehicleProvider>();
    
    switch (action) {
      case 'refresh':
        provider.refresh();
        break;
      case 'sort':
        _showSortDialog();
        break;
      case 'filter':
        _showFilterDialog();
        break;
      case 'select':
        _toggleSelectionMode();
        break;
      case 'statistics':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const VehicleStatisticsScreen(),
          ),
        );
        break;
      case 'compare':
        _showComparisonDialog();
        break;
      case 'export':
        _exportVehicleData();
        break;
      case 'bulk_maintenance':
        _showBulkMaintenanceDialog();
        break;
    }
  }

  /// Показать диалог фильтрации
  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Фильтрация автомобилей'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('По возрасту:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _currentFilter,
                decoration: const InputDecoration(
                  labelText: 'Фильтр по возрасту',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text('Все'),
                  ),
                  DropdownMenuItem(
                    value: 'recent',
                    child: Text('Новые (менее 5 лет)'),
                  ),
                  DropdownMenuItem(
                    value: 'old',
                    child: Text('Старые (более 10 лет)'),
                  ),
                  DropdownMenuItem(
                    value: 'highMileage',
                    child: Text('Большой пробег (>100,000 км)'),
                  ),
                ],
                onChanged: (value) => _applyFilter(value!),
              ),
              const SizedBox(height: 16),
              const Text('Пользовательские фильтры:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _minYearController,
                decoration: const InputDecoration(
                  labelText: 'Минимальный год',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _maxYearController,
                decoration: const InputDecoration(
                  labelText: 'Максимальный год',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _maxMileageController,
                decoration: const InputDecoration(
                  labelText: 'Максимальный пробег',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _currentFilter = 'all';
              _minYearController.clear();
              _maxYearController.clear();
              _maxMileageController.clear();
              _applyFilter('all');
              Navigator.of(context).pop();
            },
            child: const Text('Очистить'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              _applyCustomFilter();
              Navigator.of(context).pop();
            },
            child: const Text('Применить'),
          ),
        ],
      ),
    );
  }

  /// Применить фильтр
  void _applyFilter(String filter) {
    final provider = context.read<VehicleProvider>();
    
    // Применяем пользовательские фильтры
    int? minYear = _minYearController.text.isNotEmpty ? int.tryParse(_minYearController.text) : null;
    int? maxYear = _maxYearController.text.isNotEmpty ? int.tryParse(_maxYearController.text) : null;
    int? maxMileage = _maxMileageController.text.isNotEmpty ? int.tryParse(_maxMileageController.text) : null;
    
    provider.setFilter(
      filter,
      minYear: minYear,
      maxYear: maxYear,
      maxMileage: maxMileage,
    );
    
    setState(() {
      _currentFilter = filter;
    });
  }

  /// Применить пользовательские фильтры
  void _applyCustomFilter() {
    final provider = context.read<VehicleProvider>();
    
    int? minYear = _minYearController.text.isNotEmpty ? int.tryParse(_minYearController.text) : null;
    int? maxYear = _maxYearController.text.isNotEmpty ? int.tryParse(_maxYearController.text) : null;
    int? maxMileage = _maxMileageController.text.isNotEmpty ? int.tryParse(_maxMileageController.text) : null;
    
    provider.setFilter(
      'custom',
      minYear: minYear,
      maxYear: maxYear,
      maxMileage: maxMileage,
    );
    
    setState(() {
      _currentFilter = 'custom';
    });
  }

  /// Показать диалог сравнения
  void _showComparisonDialog() {
    final provider = context.read<VehicleProvider>();
    if (provider.vehicleCount < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Нужно минимум 2 автомобиля для сравнения'),
        ),
      );
      return;
    }

    final vehicles = provider.vehicles;
    final selectedVehicles = <int>{};

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Сравнение автомобилей'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Выберите автомобили для сравнения (2-4):'),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      itemCount: vehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = vehicles[index];
                        final isSelected = selectedVehicles.contains(vehicle.id);
                        
                        return Card(
                          elevation: isSelected ? 6 : 2,
                          shadowColor: isSelected ? AppTheme.vehiclesColor.withValues(alpha: 0.4) : Colors.grey.withValues(alpha: 0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected 
                                  ? AppTheme.vehiclesColor 
                                  : Colors.transparent,
                              width: isSelected ? 2 : 0,
                            ),
                          ),
                          child: CheckboxListTile(
                            title: Text('${vehicle.make} ${vehicle.model}'),
                            subtitle: Text('${vehicle.year}, ${vehicle.fuelType}'),
                            value: isSelected,
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  if (selectedVehicles.length < 4) {
                                    selectedVehicles.add(vehicle.id!);
                                  }
                                } else {
                                  selectedVehicles.remove(vehicle.id);
                                }
                              });
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                            secondary: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? AppTheme.vehiclesColor.withValues(alpha: 0.2) 
                                    : Colors.grey.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected 
                                      ? AppTheme.vehiclesColor 
                                      : Colors.grey.withValues(alpha: 0.3),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Icon(
                                Icons.directions_car,
                                color: isSelected 
                                    ? AppTheme.vehiclesColor 
                                    : Colors.grey,
                                size: 24,
                              ),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (selectedVehicles.length > 4)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Максимум можно выбрать 4 автомобиля',
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  if (selectedVehicles.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.infoColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.infoColor.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info,
                            color: AppTheme.infoColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Выбрано: ${selectedVehicles.length} из 4 возможных',
                            style: TextStyle(
                              color: AppTheme.infoColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Отмена'),
              ),
              ElevatedButton(
                onPressed: selectedVehicles.length >= 2 && selectedVehicles.length <= 4
                    ? () {
                        Navigator.of(context).pop();
                        _navigateToComparisonScreen(selectedVehicles.toList());
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.vehiclesColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Сравнить'),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Переход к экрану сравнения
  void _navigateToComparisonScreen(List<int> vehicleIds) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VehicleComparisonScreen(vehicleIds: vehicleIds),
      ),
    );
  }

  /// Экспорт данных о автомобилях
  void _exportVehicleData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Экспорт данных'),
        content: const Text('Выберите формат для экспорта данных об автомобилях:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performExport('pdf');
            },
            child: const Text('PDF'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performExport('csv');
            },
            child: const Text('CSV'),
          ),
        ],
      ),
    );
  }

  /// Выполнение экспорта
  void _performExport(String format) async {
    try {
      final provider = context.read<VehicleProvider>();
      final vehicles = provider.vehicles;
      
      if (vehicles.isEmpty) {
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
        filePath = await ExportService.instance.exportVehiclesToPdf(vehicles);
      } else {
        filePath = await ExportService.instance.exportVehiclesToCsv(vehicles);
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

  /// Показать диалог массового добавления техобслуживания
  void _showBulkMaintenanceDialog() {
    if (_selectedVehicleIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите автомобили для массовых операций'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Массовые операции (${_selectedVehicleIds.length} авто)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.build),
              title: const Text('Добавить техобслуживание'),
              onTap: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Массовое добавление техобслуживания будет добавлено'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Настроить напоминания'),
              onTap: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Настройка напоминаний будет добавлена'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Удалить все', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.of(context).pop();
                _showBulkDeleteConfirmation();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
        ],
      ),
    );
  }

  /// Показать подтверждение массового удаления
  void _showBulkDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение удаления'),
        content: Text('Удалить ${_selectedVehicleIds.length} автомобилей? Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performBulkDelete();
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

  /// Выполнить массовое удаление
  Future<void> _performBulkDelete() async {
    final provider = context.read<VehicleProvider>();
    int successCount = 0;
    
    for (final vehicleId in _selectedVehicleIds) {
      final success = await provider.deleteVehicle(vehicleId);
      if (success) successCount++;
    }
    
    _selectedVehicleIds.clear();
    _isSelectionMode = false;
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Удалено $successCount автомобилей'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
  void _showSortDialog() {
    final provider = context.read<VehicleProvider>();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сортировка'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('По названию'),
              value: 'name',
              groupValue: provider.sortBy,
              onChanged: (value) {
                if (value != null) {
                  provider.setSortBy(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('По году'),
              value: 'year',
              groupValue: provider.sortBy,
              onChanged: (value) {
                if (value != null) {
                  provider.setSortBy(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('По пробегу'),
              value: 'mileage',
              groupValue: provider.sortBy,
              onChanged: (value) {
                if (value != null) {
                  provider.setSortBy(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('По дате добавления'),
              value: 'date',
              groupValue: provider.sortBy,
              onChanged: (value) {
                if (value != null) {
                  provider.setSortBy(value);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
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
            : _isSelectionMode
                ? 'Выбрано: ${_selectedVehicleIds.length}'
                : 'Автомобили',
        backgroundColor: _isSelectionMode ? AppTheme.warningColor : AppTheme.vehiclesColor,
        actions: [
          if (_isSearchVisible) ...[
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Поиск автомобилей...',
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
            ),
          ] else if (_isSelectionMode) ...[
            IconButton(
              icon: const Icon(Icons.compare),
              onPressed: _showComparisonDialog,
              tooltip: 'Сравнить выбранные',
            ),
            IconButton(
              icon: const Icon(Icons.select_all),
              onPressed: _selectAllVehicles,
              tooltip: 'Выбрать все',
            ),
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: _clearAllSelections,
              tooltip: 'Очистить выбор',
            ),
            IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () => _handleMenuAction('bulk_maintenance'),
              tooltip: 'Массовые операции',
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _toggleSelectionMode,
              tooltip: 'Выйти из режима выбора',
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.compare),
              onPressed: _showComparisonDialog,
              tooltip: 'Сравнить автомобили',
            ),
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: _toggleSearch,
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
                  value: 'sort',
                  child: ListTile(
                    leading: Icon(Icons.sort),
                    title: Text('Сортировка'),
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
                const PopupMenuItem(
                  value: 'import',
                  child: ListTile(
                    leading: Icon(Icons.upload),
                    title: Text('Импорт'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      body: Consumer<VehicleProvider>(
        builder: (context, vehicleProvider, child) {
          if (vehicleProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (vehicleProvider.hasError) {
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
                      vehicleProvider.errorMessage ?? 'Неизвестная ошибка',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => vehicleProvider.refresh(),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!vehicleProvider.hasVehicles) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.directions_car_outlined,
                      size: 100,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Нет автомобилей',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Добавьте свой первый автомобиль\nдля начала использования приложения',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.addVehicle);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Добавить автомобиль'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.vehiclesColor,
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

          final vehicles = _getFilteredVehicles(vehicleProvider.vehicles);
          
          return Column(
            children: [
              // Индикатор активных фильтров
              if (_currentFilter != 'all')
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.filter_list, color: Colors.orange.shade800, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Активен фильтр: ${_getFilterDisplayName()}',
                          style: TextStyle(
                            color: Colors.orange.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _currentFilter = 'all';
                            _minYearController.clear();
                            _maxYearController.clear();
                            _maxMileageController.clear();
                          });
                        },
                        child: Icon(Icons.close, color: Colors.orange.shade800, size: 20),
                      ),
                    ],
                  ),
                ),
              // Статистика автомобилей
              if (vehicleProvider.hasVehicles) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Всего: ${vehicleProvider.vehicleCount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Средний возраст: ${vehicleProvider.averageAge.toStringAsFixed(1)} лет',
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
                              'Общий пробег: ${vehicleProvider.totalMileage.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ' ')} км',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (vehicleProvider.mostPopularMake != null)
                              Text(
                                'Популярная марка: ${vehicleProvider.mostPopularMake}',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => _handleMenuAction('statistics'),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.analytics,
                            color: Colors.blue,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Панель быстрых действий
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionCard(
                          context,
                          'Новые',
                          '< 5 лет',
                          vehicles.where((v) => v.age < 5).length.toString(),
                          Icons.new_releases,
                          Colors.green,
                          () => _applyFilter('recent'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickActionCard(
                          context,
                          'Старые',
                          '> 10 лет',
                          vehicles.where((v) => v.age > 10).length.toString(),
                          Icons.history,
                          Colors.orange,
                          () => _applyFilter('old'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildQuickActionCard(
                          context,
                          'Большой пробег',
                          '>100k км',
                          vehicles.where((v) => v.currentMileage > 100000).length.toString(),
                          Icons.speed,
                          Colors.red,
                          () => _applyFilter('highMileage'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              // Список автомобилей
              Expanded(
                child: ResponsiveBuilder(
                  builder: (context, constraints) {
                    return RefreshIndicator(
                      onRefresh: () => vehicleProvider.refresh(),
                      child: _buildVehiclesList(context, constraints, vehicles),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: () => AppRoutes.navigateToAddVehicle(context),
              backgroundColor: AppTheme.vehiclesColor,
              child: const Icon(Icons.add),
            ),
    );
  }

  /// Построение адаптивного списка/сетки автомобилей
  Widget _buildVehiclesList(BuildContext context, ResponsiveConstraints constraints, List<Vehicle> vehicles) {
    final padding = ResponsiveUtils.getAdaptivePadding(context);
    
    // На больших экранах используем сетку
    if (constraints.isDesktop || (constraints.isTablet && constraints.isLandscape)) {
      final crossAxisCount = constraints.isDesktop ? 3 : 2;
      
      return GridView.builder(
        padding: padding,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: constraints.isDesktop ? 1.3 : 1.2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
        ),
        itemCount: vehicles.length,
        itemBuilder: (context, index) => _buildVehicleItem(vehicles[index]),
      );
    }
    
    // На маленьких экранах используем список
    return ListView.builder(
      padding: padding,
      itemCount: vehicles.length,
      itemBuilder: (context, index) => _buildVehicleItem(vehicles[index]),
    );
  }
  
  /// Построение элемента автомобиля
  Widget _buildVehicleItem(Vehicle vehicle) {
    final isSelected = _selectedVehicleIds.contains(vehicle.id);
    
    return Container(
      decoration: _isSelectionMode && isSelected
          ? BoxDecoration(
              border: Border.all(color: Colors.orange, width: 2),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: FutureBuilder<Map<String, dynamic>>(
        future: _getVehicleStatistics(vehicle.id!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Показываем карточку без статистики во время загрузки
            return VehicleCard(
              vehicle: vehicle,
              showActions: !_isSelectionMode,
              onTap: _isSelectionMode
                  ? () => _toggleVehicleSelection(vehicle.id!)
                  : () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.vehicleDetails,
                        arguments: vehicle.id,
                      );
                    },
              onEdit: _isSelectionMode
                  ? null
                  : () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.editVehicle,
                        arguments: vehicle.id,
                      );
                    },
              onDelete: _isSelectionMode ? null : () => _showDeleteDialog(vehicle),
              onAddMaintenance: _isSelectionMode ? null : () {
                // Navigate to add maintenance
                Navigator.of(context).pushNamed(
                  '/maintenance/add',
                  arguments: vehicle.id,
                );
              },
              onAddFuel: _isSelectionMode ? null : () {
                // Navigate to add fuel
                Navigator.of(context).pushNamed(
                  '/fuel/add',
                  arguments: vehicle.id,
                );
              },
            );
          } else if (snapshot.hasData) {
            // Показываем карточку со статистикой
            final stats = snapshot.data!;
            return VehicleCard(
              vehicle: vehicle,
              showActions: !_isSelectionMode,
              maintenanceCount: stats['maintenanceCount'] as int?,
              fuelCount: stats['fuelCount'] as int?,
              totalSpending: stats['totalSpending'] as double?,
              onTap: _isSelectionMode
                  ? () => _toggleVehicleSelection(vehicle.id!)
                  : () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.vehicleDetails,
                        arguments: vehicle.id,
                      );
                    },
              onEdit: _isSelectionMode
                  ? null
                  : () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.editVehicle,
                        arguments: vehicle.id,
                      );
                    },
              onDelete: _isSelectionMode ? null : () => _showDeleteDialog(vehicle),
              onAddMaintenance: _isSelectionMode ? null : () {
                // Navigate to add maintenance
                Navigator.of(context).pushNamed(
                  '/maintenance/add',
                  arguments: vehicle.id,
                );
              },
              onAddFuel: _isSelectionMode ? null : () {
                // Navigate to add fuel
                Navigator.of(context).pushNamed(
                  '/fuel/add',
                  arguments: vehicle.id,
                );
              },
            );
          } else {
            // Показываем карточку без статистики в случае ошибки
            return VehicleCard(
              vehicle: vehicle,
              showActions: !_isSelectionMode,
              onTap: _isSelectionMode
                  ? () => _toggleVehicleSelection(vehicle.id!)
                  : () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.vehicleDetails,
                        arguments: vehicle.id,
                      );
                    },
              onEdit: _isSelectionMode
                  ? null
                  : () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.editVehicle,
                        arguments: vehicle.id,
                      );
                    },
              onDelete: _isSelectionMode ? null : () => _showDeleteDialog(vehicle),
              onAddMaintenance: _isSelectionMode ? null : () {
                // Navigate to add maintenance
                Navigator.of(context).pushNamed(
                  '/maintenance/add',
                  arguments: vehicle.id,
                );
              },
              onAddFuel: _isSelectionMode ? null : () {
                // Navigate to add fuel
                Navigator.of(context).pushNamed(
                  '/fuel/add',
                  arguments: vehicle.id,
                );
              },
            );
          }
        },
      ),
    );
  }

  /// Получение статистики автомобиля
  Future<Map<String, dynamic>> _getVehicleStatistics(int vehicleId) async {
    try {
      // Получаем данные по техобслуживанию
      final maintenanceProvider = context.read<MaintenanceProvider>();
      await maintenanceProvider.loadMaintenanceRecords(vehicleId);
      final maintenanceCount = maintenanceProvider.recordCount;
      final maintenanceCost = maintenanceProvider.totalCost;
      
      // Получаем данные по заправкам
      final fuelProvider = context.read<FuelProvider>();
      await fuelProvider.loadFuelRecords(vehicleId: vehicleId);
      final fuelCount = fuelProvider.recordCount;
      final fuelCost = fuelProvider.totalCost;
      
      return {
        'maintenanceCount': maintenanceCount,
        'fuelCount': fuelCount,
        'totalSpending': maintenanceCost + fuelCost,
      };
    } catch (e) {
      // В случае ошибки возвращаем пустые значения
      return {
        'maintenanceCount': null,
        'fuelCount': null,
        'totalSpending': null,
      };
    }
  }

  /// Получить отображаемое название фильтра
  String _getFilterDisplayName() {
    switch (_currentFilter) {
      case 'recent':
        return 'Новые авто (менее 5 лет)';
      case 'old':
        return 'Старые авто (более 10 лет)';
      case 'highMileage':
        return 'Большой пробег (>100,000 км)';
      case 'custom':
        return 'Пользовательские фильтры';
      default:
        return 'Неизвестный фильтр';
    }
  }

  /// Построить карточку быстрого действия
  Widget _buildQuickActionCard(
    BuildContext context,
    String title,
    String subtitle,
    String count,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 20),
                Text(
                  count,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: color.withOpacity(0.7),
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Получить отфильтрованный список автомобилей
  List<Vehicle> _getFilteredVehicles(List<Vehicle> vehicles) {
    switch (_currentFilter) {
      case 'recent':
        return vehicles.where((v) => v.age < 5).toList();
      case 'old':
        return vehicles.where((v) => v.age > 10).toList();
      case 'highMileage':
        return vehicles.where((v) => v.currentMileage > 100000).toList();
      case 'custom':
        return vehicles.where((v) {
          bool matches = true;
          
          // Фильтр по минимальному году
          if (_minYearController.text.isNotEmpty) {
            final minYear = int.tryParse(_minYearController.text);
            if (minYear != null && v.year < minYear) {
              matches = false;
            }
          }
          
          // Фильтр по максимальному году
          if (_maxYearController.text.isNotEmpty) {
            final maxYear = int.tryParse(_maxYearController.text);
            if (maxYear != null && v.year > maxYear) {
              matches = false;
            }
          }
          
          // Фильтр по максимальному пробегу
          if (_maxMileageController.text.isNotEmpty) {
            final maxMileage = int.tryParse(_maxMileageController.text);
            if (maxMileage != null && v.currentMileage > maxMileage) {
              matches = false;
            }
          }
          
          return matches;
        }).toList();
      default:
        return vehicles;
    }
  }
  void _showDeleteDialog(vehicle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить автомобиль?'),
        content: Text(
          'Вы уверены, что хотите удалить ${vehicle.fullName}?\n\n'
          'Это действие нельзя будет отменить. Все связанные данные '
          '(записи о техобслуживании, заправках и т.д.) также будут удалены.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final provider = context.read<VehicleProvider>();
              final success = await provider.deleteVehicle(vehicle.id!);
              
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${vehicle.fullName} удален'),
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
}