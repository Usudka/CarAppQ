import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/routes/app_routes.dart';
import '../providers/vehicle_provider.dart';
import '../../data/models/vehicle.dart';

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
  final _mileageController = TextEditingController();
  final _colorController = TextEditingController();
  final _engineTypeController = TextEditingController();

  String? _selectedFuelType;
  DateTime? _purchaseDate;
  Vehicle? _originalVehicle;
  bool _isLoading = true;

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
    _makeController.text = vehicle.make;
    _modelController.text = vehicle.model;
    _yearController.text = vehicle.year.toString();
    _licensePlateController.text = vehicle.licensePlate ?? '';
    _mileageController.text = vehicle.currentMileage.toString();
    _colorController.text = vehicle.color ?? '';
    _engineTypeController.text = vehicle.engineType ?? '';
    _selectedFuelType = vehicle.fuelType;
    _purchaseDate = vehicle.purchaseDate;
  }

  @override
  void dispose() {
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _licensePlateController.dispose();
    _mileageController.dispose();
    _colorController.dispose();
    _engineTypeController.dispose();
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
            TextFormField(
              controller: _makeController,
              decoration: const InputDecoration(
                labelText: 'Марка *',
                hintText: 'Например: Toyota, BMW, Lada',
                prefixIcon: Icon(Icons.directions_car),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Марка автомобиля обязательна';
                }
                if (value.trim().length < 2) {
                  return 'Марка должна содержать минимум 2 символа';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Модель автомобиля
            TextFormField(
              controller: _modelController,
              decoration: const InputDecoration(
                labelText: 'Модель *',
                hintText: 'Например: Camry, X5, Granta',
                prefixIcon: Icon(Icons.label),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Модель автомобиля обязательна';
                }
                if (value.trim().length < 1) {
                  return 'Модель должна содержать минимум 1 символ';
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

            // Государственный номер
            TextFormField(
              controller: _licensePlateController,
              decoration: const InputDecoration(
                labelText: 'Государственный номер',
                hintText: 'Например: А123БВ777',
                prefixIcon: Icon(Icons.confirmation_number),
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

            // Дата покупки
            InkWell(
              onTap: _selectPurchaseDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Дата покупки',
                  prefixIcon: Icon(Icons.event),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _purchaseDate != null
                      ? '${_purchaseDate!.day.toString().padLeft(2, '0')}.${_purchaseDate!.month.toString().padLeft(2, '0')}.${_purchaseDate!.year}'
                      : 'Выберите дату',
                  style: TextStyle(
                    color: _purchaseDate != null 
                        ? Theme.of(context).textTheme.bodyLarge?.color
                        : Theme.of(context).hintColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Цвет автомобиля
            DropdownButtonFormField<String>(
              value: _colorController.text.isEmpty ? null : _colorController.text,
              decoration: const InputDecoration(
                labelText: 'Цвет',
                prefixIcon: Icon(Icons.palette),
              ),
              items: AppConstants.vehicleColors.map((color) {
                return DropdownMenuItem(
                  value: color,
                  child: Text(color),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _colorController.text = value;
                  });
                }
              },
              hint: const Text('Выберите цвет'),
            ),
            const SizedBox(height: 16),

            // Тип двигателя
            TextFormField(
              controller: _engineTypeController,
              decoration: const InputDecoration(
                labelText: 'Тип двигателя',
                hintText: 'Например: 2.0L, 1.6L Turbo',
                prefixIcon: Icon(Icons.engineering),
              ),
            ),
            const SizedBox(height: 16),

            // Тип топлива
            DropdownButtonFormField<String>(
              value: _selectedFuelType,
              decoration: const InputDecoration(
                labelText: 'Тип топлива',
                prefixIcon: Icon(Icons.local_gas_station),
              ),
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

  /// Выбор даты покупки
  Future<void> _selectPurchaseDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Выберите дату покупки',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
    );
    
    if (picked != null && picked != _purchaseDate) {
      setState(() {
        _purchaseDate = picked;
      });
    }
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
      make: _makeController.text.trim(),
      model: _modelController.text.trim(),
      year: int.parse(_yearController.text),
      licensePlate: _licensePlateController.text.trim().isNotEmpty
          ? _licensePlateController.text.trim()
          : null,
      currentMileage: _mileageController.text.isNotEmpty
          ? int.parse(_mileageController.text)
          : 0,
      purchaseDate: _purchaseDate,
      color: _colorController.text.trim().isNotEmpty
          ? _colorController.text.trim()
          : null,
      engineType: _engineTypeController.text.trim().isNotEmpty
          ? _engineTypeController.text.trim()
          : null,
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