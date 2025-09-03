import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/services/export_service.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart';
import '../../../fuel/presentation/providers/fuel_provider.dart';
import '../../../vehicles/data/models/vehicle.dart';
import '../../../fuel/data/models/fuel_record.dart';
import '../../../maintenance/data/models/maintenance_record.dart';
import '../providers/analytics_provider.dart';
import '../widgets/stats_overview_widget.dart';
import '../widgets/financial_overview_widget.dart';
import '../widgets/charts_section_widget.dart';
import '../widgets/period_selector_widget.dart';
import '../widgets/fuel_analytics_widget.dart';
import '../widgets/maintenance_analytics_widget.dart';
import '../widgets/trends_charts_widget.dart';
import '../widgets/vehicle_efficiency_widget.dart';
import '../widgets/period_reports_widget.dart';
import '../widgets/forecast_widget.dart';
import '../../data/models/analytics_data.dart';

/// Экран аналитики и статистики
/// 
/// Отображает комплексную аналитику по всем аспектам управления автомобилями
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> 
    with TickerProviderStateMixin {
  late TabController _tabController;
  AnalyticsPeriod _selectedPeriod = AnalyticsPeriod.month;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this); // Изменено с 4 на 5
    
    // Инициализируем провайдер аналитики
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAnalytics();
    });
  }
  
  /// Инициализация провайдера аналитики
  void _initializeAnalytics() {
    final analyticsProvider = context.read<AnalyticsProvider>();
    final vehicleProvider = context.read<VehicleProvider>();
    final maintenanceProvider = context.read<MaintenanceProvider>();
    final fuelProvider = context.read<FuelProvider>();
    
    analyticsProvider.initialize(
      vehicleProvider: vehicleProvider,
      maintenanceProvider: maintenanceProvider,
      fuelProvider: fuelProvider,
    );
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return Scaffold(
          appBar: CustomAppBar(
            title: 'Аналитика',
            backgroundColor: AppTheme.infoColor,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  context.read<AnalyticsProvider>().refresh();
                },
                tooltip: 'Обновить данные',
              ),
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () {
                  // TODO: Реализовать функцию обмена аналитикой
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Функция обмена будет добавлена в следующих версиях'),
                    ),
                  );
                },
                tooltip: 'Поделиться',
              ),
              PopupMenuButton<String>(
                onSelected: _handleMenuAction,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'export',
                    child: ListTile(
                      leading: Icon(Icons.download),
                      title: Text('Экспорт данных'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'settings',
                    child: ListTile(
                      leading: Icon(Icons.settings),
                      title: Text('Настройки'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Consumer<AnalyticsProvider>(
            builder: (context, analyticsProvider, child) {
              if (analyticsProvider.isLoading) {
                return _buildLoadingState();
              }
              
              if (analyticsProvider.hasError) {
                return _buildErrorState(analyticsProvider.errorMessage!);
              }
              
              if (analyticsProvider.analyticsData == null) {
                return _buildEmptyState();
              }
              
              return _buildAnalyticsContent(
                context, 
                constraints, 
                analyticsProvider.analyticsData!,
                context.read<VehicleProvider>().vehicles,
                context.read<FuelProvider>().fuelRecords,
                context.read<MaintenanceProvider>().records,
              );
            },
          ),
        );
      },
    );
  }
  
  /// Состояние загрузки
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Загрузка аналитических данных...'),
        ],
      ),
    );
  }
  
  /// Состояние ошибки
  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Ошибка загрузки аналитики',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.read<AnalyticsProvider>().refresh();
            },
            child: const Text('Повторить'),
          ),
        ],
      ),
    );
  }
  
  /// Пустое состояние
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Недостаточно данных',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Добавьте автомобили и записи для просмотра аналитики',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
  
  /// Содержимое аналитики
  Widget _buildAnalyticsContent(
    BuildContext context,
    ResponsiveConstraints constraints,
    AnalyticsData data,
    List<Vehicle> vehicles,
    List<FuelRecord> fuelRecords,
    List<MaintenanceRecord> maintenanceRecords,
  ) {
    return Column(
      children: [
        // Селектор периода
        PeriodSelectorWidget(
          selectedPeriod: _selectedPeriod,
          onPeriodChanged: (period) {
            setState(() {
              _selectedPeriod = period;
            });
          },
        ),
        
        // Вкладки аналитики
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Вкладка обзора
              _buildOverviewTab(context, constraints, data),
              
              // Вкладка трендов
              _buildTrendsTab(context, constraints, data),
              
              // Вкладка деталей
              _buildDetailsTab(context, constraints, data, vehicles),
              
              // Вкладка отчетов по периодам (новая)
              _buildReportsTab(context, constraints, vehicles, fuelRecords, maintenanceRecords),
              
              // Вкладка прогнозирования (новая)
              _buildForecastTab(context, constraints, data),
            ],
          ),
        ),
      ],
    );
  }
  
  /// Вкладка обзора
  Widget _buildOverviewTab(
    BuildContext context,
    ResponsiveConstraints constraints,
    AnalyticsData data,
  ) {
    return RefreshIndicator(
      onRefresh: () => context.read<AnalyticsProvider>().refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ResponsiveUtils.getAdaptivePadding(context),
        child: Column(
          children: [
            // Общая статистика
            StatsOverviewWidget(data: data),
            
            const SizedBox(height: 16),
            
            // Финансовый обзор
            FinancialOverviewWidget(data: data),
            
            const SizedBox(height: 16),
            
            // Основные графики
            ChartsSectionWidget(
              data: data,
              period: _selectedPeriod,
              showDetailed: false,
            ),
          ],
        ),
      ),
    );
  }
  
  /// Вкладка трендов
  Widget _buildTrendsTab(
    BuildContext context,
    ResponsiveConstraints constraints,
    AnalyticsData data,
  ) {
    return RefreshIndicator(
      onRefresh: () => context.read<AnalyticsProvider>().refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ResponsiveUtils.getAdaptivePadding(context),
        child: Column(
          children: [
            // Детальная аналитика по топливу
            FuelAnalyticsWidget(
              data: data,
              period: _selectedPeriod,
            ),
            
            const SizedBox(height: 24),
            
            // Детальная аналитика по техобслуживанию
            MaintenanceAnalyticsWidget(
              data: data,
              period: _selectedPeriod,
            ),
          ],
        ),
      ),
    );
  }
  
  /// Вкладка деталей
  Widget _buildDetailsTab(
    BuildContext context,
    ResponsiveConstraints constraints,
    AnalyticsData data,
    List<Vehicle> vehicles,
  ) {
    return RefreshIndicator(
      onRefresh: () => context.read<AnalyticsProvider>().refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ResponsiveUtils.getAdaptivePadding(context),
        child: Column(
          children: [
            // Графики трендов и прогнозы
            TrendsChartsWidget(
              data: data,
              period: _selectedPeriod,
            ),
            
            const SizedBox(height: 24),
            
            // Эффективность автомобилей
            VehicleEfficiencyWidget(
              data: data,
              vehicles: vehicles,
              fuelRecords: [],
              maintenanceRecords: [],
            ),
            
            const SizedBox(height: 24),
            
            // Детальная статистика
            _buildDetailedStats(context, data),
          ],
        ),
      ),
    );
  }
  
  /// Детальная статистика
  Widget _buildDetailedStats(BuildContext context, AnalyticsData data) {
    return Column(
      children: [
        // Детальная статистика по автомобилям
        _buildDetailCard(
          'Статистика автомобилей',
          Icons.directions_car,
          AppTheme.vehiclesColor,
          [
            _buildDetailRow('Всего автомобилей', '${data.vehicleStatistics.totalVehicles}'),
            _buildDetailRow('Средний возраст', '${data.vehicleStatistics.averageAge.toStringAsFixed(1)} лет'),
            _buildDetailRow('Общий пробег', '${NumberFormat('#,###', 'ru').format(data.vehicleStatistics.totalMileage)} км'),
            _buildDetailRow('Средний пробег', '${NumberFormat('#,###', 'ru').format(data.vehicleStatistics.averageMileage)} км'),
            if (data.vehicleStatistics.mostPopularMake != null)
              _buildDetailRow('Популярная марка', data.vehicleStatistics.mostPopularMake!),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Детальная статистика по топливу
        _buildDetailCard(
          'Статистика топлива',
          Icons.local_gas_station,
          AppTheme.fuelColor,
          [
            _buildDetailRow('Всего заправок', '${data.fuelStatistics.totalRecords}'),
            _buildDetailRow('Общий объём', '${data.fuelStatistics.totalLiters.toStringAsFixed(1)} л'),
            _buildDetailRow('Общая стоимость', '${NumberFormat('#,###.##', 'ru').format(data.fuelStatistics.totalCost)} ₽'),
            _buildDetailRow('Средняя цена за литр', '${data.fuelStatistics.averageCostPerLiter.toStringAsFixed(2)} ₽/л'),
            _buildDetailRow('Средний расход', '${data.fuelStatistics.averageConsumption.toStringAsFixed(1)} л/100км'),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Детальная статистика по обслуживанию
        _buildDetailCard(
          'Статистика обслуживания',
          Icons.build,
          AppTheme.maintenanceColor,
          [
            _buildDetailRow('Всего записей', '${data.maintenanceStatistics.totalRecords}'),
            _buildDetailRow('Общая стоимость', '${NumberFormat('#,###.##', 'ru').format(data.maintenanceStatistics.totalCost)} ₽'),
            _buildDetailRow('Средняя стоимость', '${data.maintenanceStatistics.averageCostPerService.toStringAsFixed(0)} ₽'),
            if (data.maintenanceStatistics.mostCommonService != null)
              _buildDetailRow('Частый сервис', data.maintenanceStatistics.mostCommonService!),
          ],
        ),
      ],
    );
  }
  
  /// Карточка детальной информации
  Widget _buildDetailCard(
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
  
  /// Строка детальной информации
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
  
  /// Вкладка отчетов по периодам (новая)
  Widget _buildReportsTab(
    BuildContext context,
    ResponsiveConstraints constraints,
    List<Vehicle> vehicles,
    List<FuelRecord> fuelRecords,
    List<MaintenanceRecord> maintenanceRecords,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: PeriodReportsWidget(
        vehicles: vehicles,
        fuelRecords: fuelRecords,
        maintenanceRecords: maintenanceRecords,
        period: _selectedPeriod,
      ),
    );
  }
  
  /// Вкладка прогнозирования (новая)
  Widget _buildForecastTab(
    BuildContext context,
    ResponsiveConstraints constraints,
    AnalyticsData data,
  ) {
    return RefreshIndicator(
      onRefresh: () => context.read<AnalyticsProvider>().refresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: ResponsiveUtils.getAdaptivePadding(context),
        child: Column(
          children: [
            ForecastWidget(data: data),
          ],
        ),
      ),
    );
  }
  
  /// Обработка действий меню
  void _handleMenuAction(String action) {
    switch (action) {
      case 'export':
        _showExportDialog();
        break;
      case 'settings':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Настройки аналитики будут добавлены'),
          ),
        );
        break;
    }
  }
  
  /// Показать диалог экспорта
  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Экспорт аналитики'),
        content: const Text('Выберите формат для экспорта аналитических данных'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performAnalyticsExport('pdf');
            },
            child: const Text('PDF'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performAnalyticsExport('csv');
            },
            child: const Text('CSV'),
          ),
        ],
      ),
    );
  }

  /// Выполнение экспорта аналитики
  void _performAnalyticsExport(String format) async {
    try {
      final provider = context.read<AnalyticsProvider>();
      final data = provider.analyticsData;
      
      if (data == null) {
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
              Text('Экспорт данных аналитики...'),
            ],
          ),
        ),
      );
      
      // Выполняем экспорт
      String filePath;
      if (format == 'pdf') {
        filePath = await ExportService.instance.exportAnalyticsToPdf(data);
      } else {
        filePath = await ExportService.instance.exportAnalyticsToCsv(data);
      }
      
      // Закрываем индикатор прогресса
      Navigator.of(context).pop();
      
      // Показываем результат
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Данные аналитики экспортированы в: $filePath'),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: 'OK',
            onPressed: () {},
          ),
        ),
      );
    } catch (e) {
      // Закрываем индикатор прогресса
      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка экспорта аналитики: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}