import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/maintenance_record.dart';
import '../providers/maintenance_provider.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../../../vehicles/data/models/vehicle.dart';

/// Экран добавления/редактирования записи техобслуживания
/// 
/// Предоставляет форму для ввода данных техобслуживания
/// с валидацией и сохранением в базу данных
class AddEditMaintenanceScreen extends StatefulWidget {
  final int? recordId; // null для добавления, не null для редактирования
  final int? vehicleId; // ID автомобиля (обязательно для новых записей)

  const AddEditMaintenanceScreen({
    super.key,
    this.recordId,
    this.vehicleId,
  });

  @override
  State<AddEditMaintenanceScreen> createState() => _AddEditMaintenanceScreenState();
}

class _AddEditMaintenanceScreenState extends State<AddEditMaintenanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _serviceTypeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _costController = TextEditingController();
  final _mileageController = TextEditingController();
  
  DateTime _serviceDate = DateTime.now();
  int? _selectedVehicleId;
  MaintenanceRecord? _originalRecord;
  bool _isLoading = true;
  bool _isSaving = false;

  // Предопределенные типы обслуживания
  final List<String> _serviceTypes = [
    'Замена масла',
    'Замена фильтров',
    'Замена тормозных колодок',
    'Замена шин',
    'Диагностика',
    'Техосмотр',
    'Ремонт двигателя',
    'Ремонт тормозной системы',
    'Ремонт подвески',
    'Ремонт электрики',
    'Мойка',
    'Другое',
  ];

  @override
  void initState() {
    super.initState();
    _selectedVehicleId = widget.vehicleId;
    _initializeForm();
  }

  @override
  void dispose() {
    _serviceTypeController.dispose();
    _descriptionController.dispose();
    _costController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  /// Инициализация формы
  Future<void> _initializeForm() async {
    if (widget.recordId != null) {
      // Режим редактирования - загружаем данные записи
      await _loadRecord();
    } else {
      // Режим добавления - загружаем данные автомобиля для получения пробега
      await _loadVehicleData();
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  /// Загрузка записи для редактирования
  Future<void> _loadRecord() async {
    try {
      final maintenanceProvider = context.read<MaintenanceProvider>();
      _originalRecord = await maintenanceProvider.getMaintenanceRecord(widget.recordId!);
      
      if (_originalRecord != null) {
        _fillFormWithRecordData(_originalRecord!);
      } else {
        _showErrorAndClose('Запись не найдена');
      }
    } catch (e) {
      _showErrorAndClose('Ошибка загрузки записи: $e');
    }
  }

  /// Загрузка данных автомобиля
  Future<void> _loadVehicleData() async {
    if (_selectedVehicleId != null) {
      try {
        final vehicleProvider = context.read<VehicleProvider>();
        final vehicle = vehicleProvider.getVehicleById(_selectedVehicleId!);
        
        if (vehicle != null) {
          _mileageController.text = vehicle.currentMileage.toString();
        }
      } catch (e) {
        // Игнорируем ошибки загрузки автомобиля
      }
    }
  }

  /// Заполнение формы данными записи
  void _fillFormWithRecordData(MaintenanceRecord record) {
    _serviceTypeController.text = record.serviceType;
    _descriptionController.text = record.description ?? '';
    _costController.text = record.cost.toString();
    _mileageController.text = record.mileageAtService.toString();
    _serviceDate = record.serviceDate;
    _selectedVehicleId = record.vehicleId;
  }

  /// Показать ошибку и закрыть экран
  void _showErrorAndClose(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.recordId == null ? 'Добавить запись' : 'Редактировать запись',
        backgroundColor: AppTheme.maintenanceColor,
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _isSaving ? null : _saveRecord,
              child: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Сохранить'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildForm(),
    );
  }

  /// Построение формы
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Выбор автомобиля (только для новых записей)
          if (widget.recordId == null) _buildVehicleSelector(),
          
          // Тип обслуживания
          _buildServiceTypeField(),
          const SizedBox(height: 16),
          
          // Описание
          _buildDescriptionField(),
          const SizedBox(height: 16),
          
          // Стоимость
          _buildCostField(),
          const SizedBox(height: 16),
          
          // Пробег
          _buildMileageField(),
          const SizedBox(height: 16),
          
          // Дата обслуживания
          _buildDateField(),
          const SizedBox(height: 24),
          
          // Информационное сообщение
          _buildInfoMessage(),
        ],
      ),
    );
  }

  /// Построение селектора автомобиля
  Widget _buildVehicleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Автомобиль'),
        const SizedBox(height: 8),
        Consumer<VehicleProvider>(
          builder: (context, vehicleProvider, child) {
            final vehicles = vehicleProvider.vehicles;
            
            if (vehicles.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange),
                      const SizedBox(width: 8),
                      const Text('Сначала добавьте автомобиль'),
                    ],
                  ),
                ),
              );
            }
            
            return DropdownButtonFormField<int>(
              value: _selectedVehicleId,
              decoration: InputDecoration(
                labelText: 'Выберите автомобиль',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.directions_car),
              ),
              items: vehicles.map((vehicle) {
                return DropdownMenuItem<int>(
                  value: vehicle.id,
                  child: Text(vehicle.fullName),
                );
              }).toList(),
              onChanged: (vehicleId) {
                setState(() {
                  _selectedVehicleId = vehicleId;
                });
                _loadVehicleData();
              },
              validator: (value) {
                if (value == null) {
                  return 'Выберите автомобиль';
                }
                return null;
              },
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  /// Построение поля типа обслуживания
  Widget _buildServiceTypeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Тип обслуживания'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _serviceTypes.contains(_serviceTypeController.text) 
              ? _serviceTypeController.text 
              : null,
          decoration: InputDecoration(
            labelText: 'Выберите тип обслуживания',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.build),
          ),
          items: _serviceTypes.map((type) {
            return DropdownMenuItem<String>(
              value: type,
              child: Text(type),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              _serviceTypeController.text = value;
            }
          },
          validator: (value) {
            if (_serviceTypeController.text.trim().isEmpty) {
              return 'Выберите или введите тип обслуживания';
            }
            return null;
          },
        ),
        const SizedBox(height: 8),
        // Поле для ввода собственного типа
        TextFormField(
          controller: _serviceTypeController,
          decoration: InputDecoration(
            labelText: 'Или введите свой тип',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.edit),
            helperText: 'Вы можете ввести собственный тип обслуживания',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Введите тип обслуживания';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Построение поля описания
  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Описание'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Подробности обслуживания',
            hintText: 'Опишите выполненные работы...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 3,
          maxLength: 500,
        ),
      ],
    );
  }

  /// Построение поля стоимости
  Widget _buildCostField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Стоимость'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _costController,
          decoration: InputDecoration(
            labelText: 'Стоимость обслуживания',
            suffixText: 'руб.',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.attach_money),
          ),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
          ],
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Введите стоимость';
            }
            final cost = double.tryParse(value);
            if (cost == null || cost < 0) {
              return 'Введите корректную стоимость';
            }
            if (cost > AppConstants.maxMaintenanceCost) {
              return 'Стоимость не может превышать ${AppConstants.maxMaintenanceCost} руб.';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Построение поля пробега
  Widget _buildMileageField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Пробег'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _mileageController,
          decoration: InputDecoration(
            labelText: 'Пробег на момент обслуживания',
            suffixText: 'км',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.speed),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Введите пробег';
            }
            final mileage = int.tryParse(value);
            if (mileage == null || mileage < 0) {
              return 'Введите корректный пробег';
            }
            if (mileage > AppConstants.maxMileage) {
              return 'Пробег не может превышать ${AppConstants.maxMileage} км';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Построение поля даты
  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Дата обслуживания'),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectDate,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Дата обслуживания',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(
              DateFormat('dd.MM.yyyy').format(_serviceDate),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ],
    );
  }

  /// Построение информационного сообщения
  Widget _buildInfoMessage() {
    return Card(
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Все поля, кроме описания, обязательны для заполнения',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Построение заголовка секции
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
      ),
    );
  }

  /// Выбор даты обслуживания
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _serviceDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'Выберите дату обслуживания',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
    );
    
    if (picked != null && picked != _serviceDate) {
      setState(() {
        _serviceDate = picked;
      });
    }
  }

  /// Сохранение записи
  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedVehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Выберите автомобиль'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final maintenanceProvider = context.read<MaintenanceProvider>();
      
      // Создание записи
      final record = MaintenanceRecord(
        id: widget.recordId,
        vehicleId: _selectedVehicleId!,
        serviceType: _serviceTypeController.text.trim(),
        description: _descriptionController.text.trim().isNotEmpty 
            ? _descriptionController.text.trim() 
            : null,
        cost: double.parse(_costController.text),
        mileageAtService: int.parse(_mileageController.text),
        serviceDate: _serviceDate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      bool success;
      if (widget.recordId == null) {
        // Добавление новой записи
        success = await maintenanceProvider.addMaintenanceRecord(record);
      } else {
        // Обновление существующей записи
        success = await maintenanceProvider.updateMaintenanceRecord(record);
      }

      if (success) {
        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.recordId == null 
                ? 'Запись добавлена' 
                : 'Запись обновлена'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.of(context).pop(true); // Возвращаем true для обновления списка
      } else {
        if (!mounted) return;
        
        final errorMessage = maintenanceProvider.errorMessage ?? 'Неизвестная ошибка';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $errorMessage'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка сохранения: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}