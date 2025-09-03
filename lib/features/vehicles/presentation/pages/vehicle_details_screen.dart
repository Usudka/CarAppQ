import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/routes/app_routes.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../data/models/vehicle.dart';
import '../providers/vehicle_provider.dart';
import '../../../maintenance/presentation/pages/maintenance_list_screen.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart';
import '../../../fuel/presentation/pages/fuel_list_screen.dart';
import '../../../fuel/presentation/providers/fuel_provider.dart';
import '../../../../core/utils/vin_validator.dart';

/// Экран детального просмотра автомобиля
/// 
/// Отображает подробную информацию об автомобиле,
/// статистику обслуживания и быстрые действия
class VehicleDetailsScreen extends StatefulWidget {
  final int vehicleId;

  const VehicleDetailsScreen({
    super.key,
    required this.vehicleId,
  });

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  Vehicle? _vehicle;
  bool _isLoading = true;
  int _maintenanceCount = 0;
  int _fuelCount = 0;
  double _totalSpending = 0.0;

  @override
  void initState() {
    super.initState();
    _loadVehicleData();
  }

  /// Загрузка данных автомобиля
  Future<void> _loadVehicleData() async {
    final vehicleProvider = context.read<VehicleProvider>();
    
    setState(() {
      _isLoading = true;
    });

    try {
      // Загружаем данные автомобиля
      await vehicleProvider.loadVehicles();
      final vehicle = vehicleProvider.getVehicleById(widget.vehicleId);
      
      if (vehicle != null) {
        // Загружаем статистику по обслуживанию и заправкам
        await _loadVehicleStatistics(vehicle.id!);
      }
      
      setState(() {
        _vehicle = vehicle;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки данных: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Загрузка статистики автомобиля
  Future<void> _loadVehicleStatistics(int vehicleId) async {
    try {
      // Загружаем данные по техобслуживанию
      final maintenanceProvider = context.read<MaintenanceProvider>();
      await maintenanceProvider.loadMaintenanceRecords(vehicleId);
      final maintenanceCount = maintenanceProvider.recordCount;
      final maintenanceCost = maintenanceProvider.totalCost;
      
      // Загружаем данные по заправкам
      final fuelProvider = context.read<FuelProvider>();
      await fuelProvider.loadFuelRecords(vehicleId: vehicleId);
      final fuelCount = fuelProvider.recordCount;
      final fuelCost = fuelProvider.totalCost;
      
      setState(() {
        _maintenanceCount = maintenanceCount;
        _fuelCount = fuelCount;
        _totalSpending = maintenanceCost + fuelCost;
      });
    } catch (e) {
      // В случае ошибки статистика останется нулевой
      debugPrint('Ошибка загрузки статистики: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: CustomAppBar(
          title: 'Загрузка...',
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_vehicle == null) {
      return Scaffold(
        appBar: CustomAppBar(
          title: 'Автомобиль не найден',
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              const Text(
                'Автомобиль не найден',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Назад'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: _vehicle!.shortName,
        backgroundColor: AppTheme.vehiclesColor,
        actions: [
          IconButton(
            onPressed: () => _editVehicle(),
            icon: const Icon(Icons.edit),
            tooltip: 'Редактировать',
          ),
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
                  title: Text('Техобслуживание'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'fuel',
                child: ListTile(
                  leading: Icon(Icons.local_gas_station),
                  title: Text('Заправки'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete),
                  title: Text('Удалить'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Основная информация
            _buildMainInfo(context),
            const SizedBox(height: 24),
            
            // Быстрые действия
            _buildQuickActions(context),
            const SizedBox(height: 24),
            
            // Статистика
            _buildStatistics(context),
            const SizedBox(height: 24),
            
            // Дополнительная информация
            _buildAdditionalInfo(context),
          ],
        ),
      ),
    );
  }

  /// Построение основной информации об автомобиле
  Widget _buildMainInfo(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Иконка автомобиля
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.directions_car,
                size: 40,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            
            // Название автомобиля
            Text(
              _vehicle!.fullName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            if (_vehicle!.licensePlate != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Text(
                  _vehicle!.licensePlate!,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // Основные характеристики
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Пробег',
                    '${NumberFormat('#,###', 'ru').format(_vehicle!.currentMileage)} км',
                    Icons.speed,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Возраст',
                    '${_vehicle!.age} ${_getYearWord(_vehicle!.age)}',
                    Icons.calendar_today,
                    Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Построение быстрых действий
  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Быстрые действия',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                'Добавить\nтехобслуживание',
                Icons.build,
                Colors.orange,
                () => _navigateToMaintenance(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                'Добавить\nзаправку',
                Icons.local_gas_station,
                Colors.purple,
                () => _navigateToFuel(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                'Посмотреть\nисторию',
                Icons.history,
                Colors.teal,
                () => _viewHistory(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Построение статистики
  Widget _buildStatistics(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Статистика',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildStatRow(
                  context,
                  'Записей техобслуживания',
                  '$_maintenanceCount',
                  Icons.build,
                  Colors.orange,
                ),
                const Divider(),
                _buildStatRow(
                  context,
                  'Записей заправок',
                  '$_fuelCount',
                  Icons.local_gas_station,
                  Colors.purple,
                ),
                const Divider(),
                _buildStatRow(
                  context,
                  'Общие расходы',
                  '${NumberFormat('#,###.##', 'ru').format(_totalSpending)} ₽',
                  Icons.attach_money,
                  Colors.green,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Построение дополнительной информации
  Widget _buildAdditionalInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Дополнительная информация',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (_vehicle!.vin != null && _vehicle!.vin!.isNotEmpty) ...[
                  _buildInfoRow(
                    context,
                    'VIN номер',
                    _vehicle!.vin!,
                    Icons.vpn_key,
                  ),
                  const Divider(),
                  _buildVinInfoRow(context),
                  const Divider(),
                ],
                
                if (_vehicle!.color != null)
                  _buildInfoRow(
                    context,
                    'Цвет',
                    _vehicle!.color!,
                    Icons.palette,
                  ),
                
                if (_vehicle!.engineType != null) ...[
                  if (_vehicle!.color != null || _vehicle!.vin != null && _vehicle!.vin!.isNotEmpty) 
                    const Divider(),
                  _buildInfoRow(
                    context,
                    'Тип двигателя',
                    _vehicle!.engineType!,
                    Icons.settings,
                  ),
                ],
                
                if (_vehicle!.fuelType != null) ...[
                  if (_vehicle!.color != null || _vehicle!.engineType != null || _vehicle!.vin != null && _vehicle!.vin!.isNotEmpty)
                    const Divider(),
                  _buildInfoRow(
                    context,
                    'Тип топлива',
                    _vehicle!.fuelType!,
                    Icons.local_gas_station,
                  ),
                ],
                
                if (_vehicle!.purchaseDate != null) ...[
                  if (_vehicle!.color != null || _vehicle!.engineType != null || _vehicle!.fuelType != null || _vehicle!.vin != null && _vehicle!.vin!.isNotEmpty)
                    const Divider(),
                  _buildInfoRow(
                    context,
                    'Дата покупки',
                    DateFormat('dd.MM.yyyy').format(_vehicle!.purchaseDate!),
                    Icons.shopping_cart,
                  ),
                ],
                
                const Divider(),
                _buildInfoRow(
                  context,
                  'Дата добавления',
                  DateFormat('dd.MM.yyyy HH:mm').format(_vehicle!.createdAt),
                  Icons.add_circle,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Построение информации о VIN номере
  Widget _buildVinInfoRow(BuildContext context) {
    bool isValid = VinValidator.isValid(_vehicle!.vin!);
    
    return Row(
      children: [
        Icon(
          isValid ? Icons.check_circle : Icons.error,
          color: isValid ? Colors.green : Colors.red,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Статус VIN',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              Text(
                isValid ? 'Валидный' : 'Невалидный',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isValid ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ),
        if (isValid) ...[
          TextButton(
            onPressed: () => _showVinDetails(context),
            child: const Text('Детали'),
          ),
        ],
      ],
    );
  }

  /// Показ деталей VIN номера
  void _showVinDetails(BuildContext context) {
    final vinInfo = VinValidator.decode(_vehicle!.vin!);
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.vpn_key, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Информация о VIN',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (vinInfo.containsKey('manufacturer'))
              _buildVinDetailRow(context, 'Производитель', vinInfo['manufacturer'].toString()),
            
            if (vinInfo.containsKey('modelYear'))
              _buildVinDetailRow(context, 'Год модели', vinInfo['modelYear'].toString()),
            
            if (vinInfo.containsKey('vehicleAttributes'))
              _buildVinDetailRow(context, 'Атрибуты', vinInfo['vehicleAttributes'].toString()),
            
            if (vinInfo.containsKey('plantCode'))
              _buildVinDetailRow(context, 'Код завода', vinInfo['plantCode'].toString()),
            
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Закрыть'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Построение строки деталей VIN
  Widget _buildVinDetailRow(BuildContext context, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Построение карточки статистики
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Построение карточки действия
  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Построение строки статистики
  Widget _buildStatRow(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Построение строки информации
  Widget _buildInfoRow(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.grey[600],
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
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

  /// Редактирование автомобиля
  void _editVehicle() {
    AppRoutes.navigateToEditVehicle(context, widget.vehicleId);
  }

  /// Навигация к техобслуживанию
  void _navigateToMaintenance() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MaintenanceListScreen(vehicleId: widget.vehicleId),
      ),
    );
  }

  /// Навигация к заправкам
  void _navigateToFuel() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FuelListScreen(vehicleId: widget.vehicleId),
      ),
    );
  }

  /// Просмотр истории
  void _viewHistory() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'История автомобиля',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.build),
              title: const Text('Техобслуживание'),
              onTap: () {
                Navigator.pop(context);
                _navigateToMaintenance();
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_gas_station),
              title: const Text('Заправки'),
              onTap: () {
                Navigator.pop(context);
                _navigateToFuel();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Обработка действий меню
  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        _editVehicle();
        break;
      case 'maintenance':
        _navigateToMaintenance();
        break;
      case 'fuel':
        _navigateToFuel();
        break;
      case 'delete':
        _confirmDelete();
        break;
    }
  }

  /// Подтверждение удаления автомобиля
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить автомобиль?'),
        content: Text(
          'Вы уверены, что хотите удалить автомобиль "${_vehicle!.fullName}"?\n\n'
          'Это действие также удалит все связанные записи о техобслуживании и заправках.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteVehicle();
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

  /// Удаление автомобиля
  Future<void> _deleteVehicle() async {
    final vehicleProvider = context.read<VehicleProvider>();
    
    try {
      final success = await vehicleProvider.deleteVehicle(widget.vehicleId);
      
      if (!mounted) return;
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Автомобиль удален'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(); // Возвращаемся к списку
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(vehicleProvider.errorMessage ?? 'Ошибка удаления'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка удаления: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}