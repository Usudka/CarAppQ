import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../data/models/fuel_record.dart';
import '../providers/fuel_provider.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';

/// Экран добавления/редактирования записи о заправке
/// 
/// Позволяет создать новую запись или отредактировать существующую
class AddEditFuelScreen extends StatefulWidget {
  final int? vehicleId;
  final int? recordId;

  const AddEditFuelScreen({
    super.key,
    this.vehicleId,
    this.recordId,
  });

  @override
  State<AddEditFuelScreen> createState() => _AddEditFuelScreenState();
}

class _AddEditFuelScreenState extends State<AddEditFuelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _odometerController = TextEditingController();
  final _litersController = TextEditingController();
  final _pricePerLiterController = TextEditingController();
  final _totalCostController = TextEditingController();
  final _stationController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String? _selectedFuelType;
  bool _fullTank = true;
  int? _selectedVehicleId;
  bool _isEditing = false;
  FuelRecord? _editingRecord;

  // Предустановленные типы топлива
  final List<String> _fuelTypes = [
    'АИ-92',
    'АИ-95',
    'АИ-98',
    'АИ-100',
    'ДТ (дизель)',
    'Газ',
  ];

  @override
  void initState() {
    super.initState();
    _selectedVehicleId = widget.vehicleId;
    _isEditing = widget.recordId != null;
    
    _dateController.text = DateFormat('dd.MM.yyyy').format(_selectedDate);
    
    // Добавляем слушатели для автоматического расчета
    _litersController.addListener(_calculateTotalCost);
    _pricePerLiterController.addListener(_calculateTotalCost);
    _totalCostController.addListener(_calculatePricePerLiter);
    
    if (_isEditing) {
      _loadRecord();
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _odometerController.dispose();
    _litersController.dispose();
    _pricePerLiterController.dispose();
    _totalCostController.dispose();
    _stationController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Загрузка записи для редактирования
  Future<void> _loadRecord() async {
    final fuelProvider = context.read<FuelProvider>();
    _editingRecord = fuelProvider.getRecordById(widget.recordId!);
    
    if (_editingRecord != null) {
      setState(() {
        _selectedDate = _editingRecord!.date;
        _dateController.text = DateFormat('dd.MM.yyyy').format(_selectedDate);
        _odometerController.text = _editingRecord!.odometer.toString();
        _litersController.text = _editingRecord!.liters.toString();
        _pricePerLiterController.text = _editingRecord!.pricePerLiter.toString();
        _totalCostController.text = _editingRecord!.totalCost.toString();
        _selectedFuelType = _editingRecord!.fuelType;
        _stationController.text = _editingRecord!.station ?? '';
        _locationController.text = _editingRecord!.location ?? '';
        _fullTank = _editingRecord!.fullTank;
        _notesController.text = _editingRecord!.notes ?? '';
        _selectedVehicleId = _editingRecord!.vehicleId;
      });
    }
  }

  /// Автоматический расчет общей стоимости
  void _calculateTotalCost() {
    final liters = double.tryParse(_litersController.text);
    final pricePerLiter = double.tryParse(_pricePerLiterController.text);
    
    if (liters != null && pricePerLiter != null) {
      final totalCost = liters * pricePerLiter;
      _totalCostController.text = totalCost.toStringAsFixed(2);
    }
  }

  /// Автоматический расчет цены за литр
  void _calculatePricePerLiter() {
    final liters = double.tryParse(_litersController.text);
    final totalCost = double.tryParse(_totalCostController.text);
    
    if (liters != null && liters > 0 && totalCost != null) {
      final pricePerLiter = totalCost / liters;
      _pricePerLiterController.text = pricePerLiter.toStringAsFixed(2);
    }
  }

  /// Выбор даты
  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _dateController.text = DateFormat('dd.MM.yyyy').format(date);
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
        const SnackBar(
          content: Text('Выберите автомобиль'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final fuelProvider = context.read<FuelProvider>();
    
    final record = FuelRecord(
      id: _isEditing ? _editingRecord!.id : null,
      vehicleId: _selectedVehicleId!,
      date: _selectedDate,
      odometer: int.parse(_odometerController.text),
      liters: double.parse(_litersController.text),
      pricePerLiter: double.parse(_pricePerLiterController.text),
      totalCost: double.parse(_totalCostController.text),
      fuelType: _selectedFuelType,
      station: _stationController.text.isNotEmpty ? _stationController.text : null,
      location: _locationController.text.isNotEmpty ? _locationController.text : null,
      fullTank: _fullTank,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      createdAt: _isEditing ? _editingRecord!.createdAt : DateTime.now(),
      updatedAt: DateTime.now(),
    );

    bool success;
    if (_isEditing) {
      success = await fuelProvider.updateFuelRecord(record);
    } else {
      success = await fuelProvider.addFuelRecord(record);
    }

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Запись обновлена' : 'Запись добавлена'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _isEditing ? 'Редактировать заправку' : 'Добавить заправку',
        backgroundColor: AppTheme.fuelColor,
        actions: [
          TextButton(
            onPressed: _saveRecord,
            child: const Text(
              'Сохранить',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Выбор автомобиля (если не указан)
              if (widget.vehicleId == null)
                Consumer<VehicleProvider>(
                  builder: (context, vehicleProvider, child) {
                    if (!vehicleProvider.hasVehicles) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Сначала добавьте автомобиль'),
                        ),
                      );
                    }

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Автомобиль',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<int>(
                              value: _selectedVehicleId,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                hintText: 'Выберите автомобиль',
                              ),
                              items: vehicleProvider.vehicles.map((vehicle) {
                                return DropdownMenuItem(
                                  value: vehicle.id,
                                  child: Text(vehicle.fullName),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedVehicleId = value;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Выберите автомобиль';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 16),

              // Основная информация
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Основная информация',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Дата заправки
                      TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(
                          labelText: 'Дата заправки',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: _selectDate,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Выберите дату';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Показания одометра
                      TextFormField(
                        controller: _odometerController,
                        decoration: const InputDecoration(
                          labelText: 'Показания одометра (км)',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.speed),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Введите показания одометра';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Введите корректное число';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Количество литров и цены
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _litersController,
                              decoration: const InputDecoration(
                                labelText: 'Литры',
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.opacity),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Введите объем';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Введите число';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _pricePerLiterController,
                              decoration: const InputDecoration(
                                labelText: 'Цена/л (₽)',
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.attach_money),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Введите цену';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Введите число';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Общая стоимость
                      TextFormField(
                        controller: _totalCostController,
                        decoration: const InputDecoration(
                          labelText: 'Общая стоимость (₽)',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.receipt),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Введите стоимость';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Введите число';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Полный бак
                      SwitchListTile(
                        title: const Text('Полный бак'),
                        subtitle: const Text('Бак заправлен полностью'),
                        value: _fullTank,
                        onChanged: (value) {
                          setState(() {
                            _fullTank = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Дополнительная информация
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Дополнительная информация',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Тип топлива
                      DropdownButtonFormField<String>(
                        value: _selectedFuelType,
                        decoration: const InputDecoration(
                          labelText: 'Тип топлива',
                          border: OutlineInputBorder(),
                        ),
                        items: _fuelTypes.map((fuelType) {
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

                      const SizedBox(height: 16),

                      // АЗС
                      TextFormField(
                        controller: _stationController,
                        decoration: const InputDecoration(
                          labelText: 'АЗС',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.local_gas_station),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Местоположение
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Местоположение',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.location_on),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Заметки
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Заметки',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.note_add),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}