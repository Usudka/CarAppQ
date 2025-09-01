import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/routes/app_routes.dart';
import '../providers/vehicle_provider.dart';
import '../../data/models/vehicle.dart';
import '../widgets/searchable_dropdown.dart';

/// Экран добавления/редактирования автомобиля
/// 
/// Предоставляет форму для ввода данных автомобиля
/// с валидацией и сохранением в базу данных
class AddVehicleScreen extends StatefulWidget {
  final int? vehicleId; // null для добавления, не null для редактирования

  const AddVehicleScreen({super.key, this.vehicleId});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _licensePlateController = TextEditingController();
  final _vinController = TextEditingController(); // Добавлен контроллер для VIN
  final _mileageController = TextEditingController();
  
  String? _selectedFuelType;
  String? _selectedMake;
  String? _selectedModel;
  DateTime? _purchaseDate;
  Vehicle? _originalVehicle;
  bool _isLoading = true;
  List<String> _modelsForSelectedMake = [];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  /// Инициализация формы
  /// 
  /// Загружает данные автомобиля для редактирования или создает пустую форму
  Future<void> _initializeForm() async {
    if (widget.vehicleId != null) {
      // Режим редактирования - загружаем данные автомобиля
      final vehicleProvider = context.read<VehicleProvider>();
      _originalVehicle = vehicleProvider.getVehicleById(widget.vehicleId!);
      
      if (_originalVehicle != null) {
        _fillFormWithVehicleData(_originalVehicle!);
      }
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  /// Заполнение формы данными автомобиля
  void _fillFormWithVehicleData(Vehicle vehicle) {
    // Проверяем, есть ли марка в списке популярных
    if (AppConstants.popularCarMakes.contains(vehicle.make)) {
      _selectedMake = vehicle.make;
    }
    
    // Обновляем список моделей для выбранной марки
    if (_selectedMake != null && AppConstants.popularCarModels.containsKey(_selectedMake)) {
      _modelsForSelectedMake = AppConstants.popularCarModels[_selectedMake]!;
      
      // Проверяем, есть ли модель в списке моделей для выбранной марки
      if (_modelsForSelectedMake.contains(vehicle.model)) {
        _selectedModel = vehicle.model;
      }
    }
    
    _yearController.text = vehicle.year.toString();
    _licensePlateController.text = vehicle.licensePlate ?? '';
    _vinController.text = vehicle.vin ?? ''; // Заполняем VIN поле
    _mileageController.text = vehicle.currentMileage.toString();
    _selectedFuelType = vehicle.fuelType;
    _purchaseDate = vehicle.purchaseDate;
  }

  @override
  void dispose() {
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _licensePlateController.dispose();
    _vinController.dispose(); // Освобождаем контроллер VIN
    _mileageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.vehicleId != null;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.vehiclesColor,
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'Редактировать автомобиль' : 'Добавить автомобиль'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _showDeleteConfirmation,
              tooltip: 'Удалить автомобиль',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Заголовок раздела "Основная информация"
            _buildSectionHeader('Основная информация'),
            const SizedBox(height: 16),

            // Марка автомобиля
            SearchableDropdown<String>(
              value: _selectedMake,
              label: 'Марка *',
              hint: 'Выберите марку автомобиля',
              prefixIcon: const Icon(Icons.directions_car),
              items: AppConstants.popularCarMakes,
              itemToString: (item) => item,
              onChanged: (value) {
                setState(() {
                  _selectedMake = value;
                  _selectedModel = null;
                  _modelsForSelectedMake = value != null && AppConstants.popularCarModels.containsKey(value)
                      ? AppConstants.popularCarModels[value]!
                      : [];
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Марка автомобиля обязательна';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Модель автомобиля
            SearchableDropdown<String>(
              value: _selectedModel,
              label: 'Модель *',
              hint: _selectedMake == null 
                  ? 'Сначала выберите марку' 
                  : 'Выберите модель автомобиля',
              prefixIcon: const Icon(Icons.label),
              items: _modelsForSelectedMake,
              itemToString: (item) => item,
              onChanged: (value) {
                setState(() {
                  _selectedModel = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Модель автомобиля обязательна';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Год выпуска
            TextFormField(
              controller: _yearController,
              decoration: const InputDecoration(
                labelText: 'Год выпуска *',
                hintText: 'Например: 2020',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Год выпуска обязателен';
                }
                final year = int.tryParse(value);
                if (year == null) {
                  return 'Введите корректный год';
                }
                if (year < AppConstants.minVehicleYear || 
                    year > AppConstants.maxVehicleYear) {
                  return 'Год должен быть от ${AppConstants.minVehicleYear} до ${AppConstants.maxVehicleYear}';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Заголовок раздела "Дополнительная информация"
            _buildSectionHeader('Дополнительная информация'),
            const SizedBox(height: 16),

            // VIN номер
            TextFormField(
              controller: _vinController,
              decoration: const InputDecoration(
                labelText: 'VIN номер',
                hintText: '17-символьный VIN номер',
                prefixIcon: Icon(Icons.vpn_key),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                LengthLimitingTextInputFormatter(17),
              ],
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (value.length != 17) {
                    return 'VIN номер должен содержать 17 символов';
                  }
                  // Проверка на допустимые символы (латинские буквы и цифры)
                  if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(value)) {
                    return 'VIN номер содержит недопустимые символы (допустимы латинские буквы и цифры, кроме I, O, Q)';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Государственный номер
            TextFormField(
              controller: _licensePlateController,
              decoration: const InputDecoration(
                labelText: 'Государственный номер',
                hintText: 'Например: А123БВ777',
                prefixIcon: Icon(Icons.confirmation_number),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (value.length < 5 || value.length > 15) {
                    return 'Номер должен содержать от 5 до 15 символов';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Текущий пробег
            TextFormField(
              controller: _mileageController,
              decoration: const InputDecoration(
                labelText: 'Текущий пробег (км)',
                hintText: 'Например: 50000',
                prefixIcon: Icon(Icons.speed),
                suffixText: 'км',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final mileage = int.tryParse(value);
                  if (mileage == null) {
                    return 'Введите корректный пробег';
                  }
                  if (mileage < 0) {
                    return 'Пробег не может быть отрицательным';
                  }
                  if (mileage > AppConstants.maxMileage) {
                    return 'Пробег не может превышать ${AppConstants.maxMileage} км';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Тип топлива
            DropdownButtonFormField<String>(
              value: _selectedFuelType,
              decoration: const InputDecoration(
                labelText: 'Тип топлива',
                prefixIcon: Icon(Icons.local_gas_station),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              isExpanded: true,
              items: AppConstants.fuelTypes.map((fuelType) {
                return DropdownMenuItem(
                  value: fuelType,
                  child: Text(fuelType),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFuelType = value;
                });
              },
            ),
            const SizedBox(height: 32),

            // Кнопки действий
            Consumer<VehicleProvider>(
              builder: (context, vehicleProvider, child) {
                return Column(
                  children: [
                    // Кнопка сохранения
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: vehicleProvider.isAdding || vehicleProvider.isUpdating
                            ? null
                            : _saveVehicle,
                        child: vehicleProvider.isAdding || vehicleProvider.isUpdating
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Сохранение...'),
                                ],
                              )
                            : Text(widget.vehicleId != null ? 'Сохранить изменения' : 'Добавить автомобиль'),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Кнопка отмены
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => AppRoutes.navigateBack(context),
                        child: const Text('Отмена'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
      ),
    );
  }

  /// Сохранение автомобиля
  Future<void> _saveVehicle() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final vehicleProvider = context.read<VehicleProvider>();
    final now = DateTime.now();

    // Создание объекта автомобиля
    final vehicle = Vehicle(
      id: widget.vehicleId,
      make: _selectedMake!,
      model: _selectedModel!,
      year: int.parse(_yearController.text),
      licensePlate: _licensePlateController.text.trim().isNotEmpty
          ? _licensePlateController.text.trim()
          : null,
      vin: _vinController.text.trim().isNotEmpty // Добавлено VIN поле
          ? _vinController.text.trim().toUpperCase()
          : null,
      currentMileage: _mileageController.text.isNotEmpty
          ? int.parse(_mileageController.text)
          : 0,
      purchaseDate: _purchaseDate,
      color: null,
      engineType: null,
      fuelType: _selectedFuelType,
      createdAt: _originalVehicle?.createdAt ?? now,
      updatedAt: now,
    );

    bool success;
    if (widget.vehicleId != null) {
      // Обновление существующего автомобиля
      success = await vehicleProvider.updateVehicle(vehicle);
    } else {
      // Добавление нового автомобиля
      success = await vehicleProvider.addVehicle(vehicle);
    }

    if (!mounted) return;

    if (success) {
      // Успешное сохранение
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.vehicleId != null
                ? 'Автомобиль обновлен'
                : 'Автомобиль добавлен',
          ),
          backgroundColor: Colors.blue,
        ),
      );
      AppRoutes.navigateBack(context);
    } else {
      // Ошибка сохранения
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            vehicleProvider.errorMessage ?? 'Ошибка сохранения автомобиля',
          ),
          backgroundColor: Colors.blue,
        ),
      );
    }
  }

  /// Показ подтверждения удаления
  void _showDeleteConfirmation() {
    if (_originalVehicle == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить автомобиль?'),
        content: Text(
          'Вы уверены, что хотите удалить "${_originalVehicle!.fullName}"?\n\n'
          'Это действие также удалит всю связанную информацию и не может быть отменено.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              final vehicleProvider = context.read<VehicleProvider>();
              final success = await vehicleProvider.deleteVehicle(widget.vehicleId!);
              
              if (!mounted) return;
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Автомобиль удален'),
                    backgroundColor: Colors.blue,
                  ),
                );
                AppRoutes.navigateBack(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      vehicleProvider.errorMessage ?? 'Ошибка удаления автомобиля',
                    ),
                    backgroundColor: Colors.blue,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }
}