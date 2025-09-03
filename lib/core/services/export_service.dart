import 'dart:io';
import 'dart:convert';
import 'dart:math' as math;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:csv/csv.dart';
import 'package:logger/logger.dart';
import 'package:intl/intl.dart';

import '../../features/vehicles/data/models/vehicle.dart';
import '../../features/fuel/data/models/fuel_record.dart';
import '../../features/maintenance/data/models/maintenance_record.dart';
import '../../features/analytics/data/models/analytics_data.dart';
import '../../features/vehicles/data/repositories/vehicle_repository.dart';
import '../../features/fuel/data/repositories/fuel_repository.dart';
import '../../features/maintenance/data/repositories/maintenance_repository.dart';

/// Сервис для экспорта данных в различные форматы
class ExportService {
  static final ExportService _instance = ExportService._internal();
  final Logger _logger = Logger();
  final NumberFormat _numberFormat = NumberFormat('#,###.##', 'ru');

  ExportService._internal();

  /// Получение единственного экземпляра сервиса
  static ExportService get instance => _instance;

  /// Экспорт данных сравнения автомобилей в CSV
  Future<String> exportVehicleComparisonToCsv({
    required List<Vehicle> vehicles,
    required List<List<FuelRecord>> fuelRecords,
    required List<List<MaintenanceRecord>> maintenanceRecords,
  }) async {
    try {
      _logger.i('Начало экспорта сравнения автомобилей в CSV, количество: ${vehicles.length}');
      
      final csvData = <List<String>>[];
      
      // Заголовок отчета
      csvData.add(['Отчет сравнения автомобилей CarAppQ']);
      csvData.add(['Дата создания: ${DateFormat('dd.MM.yyyy HH:mm', 'ru').format(DateTime.now())}']);
      csvData.add(['']);
      
      // Заголовки таблицы
      final headers = ['Параметр', ...vehicles.map((v) => v.fullName).toList()];
      csvData.add(headers);
      
      // Основные характеристики
      csvData.add(['Марка и модель', ...vehicles.map((v) => v.fullName).toList()]);
      csvData.add(['Год выпуска', ...vehicles.map((v) => v.year.toString()).toList()]);
      csvData.add(['Пробег', ...vehicles.map((v) => '${_numberFormat.format(v.currentMileage)} км').toList()]);
      csvData.add(['Возраст', ...vehicles.map((v) => '${DateTime.now().year - v.year} лет').toList()]);
      csvData.add(['Тип топлива', ...vehicles.map((v) => v.fuelType ?? 'Не указан').toList()]);
      csvData.add(['Тип двигателя', ...vehicles.map((v) => v.engineType ?? 'Не указан').toList()]);
      csvData.add(['Цвет', ...vehicles.map((v) => v.color ?? 'Не указан').toList()]);
      csvData.add(['Дата покупки', ...vehicles.map((v) => v.purchaseDate != null 
          ? DateFormat('dd.MM.yyyy', 'ru').format(v.purchaseDate!) 
          : 'Не указана').toList()]);
      csvData.add(['Цена покупки', ...vehicles.map((v) => v.purchasePrice != null 
          ? '${_numberFormat.format(v.purchasePrice)} ₽' 
          : 'Не указана').toList()]);
      
      csvData.add(['']);
      
      // Расходы на топливо
      csvData.add(['РАСХОДЫ НА ТОПЛИВО', '', '', '', '']);
      csvData.add(['Общая стоимость', ...fuelRecords.map((records) {
        final totalCost = records.fold<double>(0, (sum, record) => sum + record.totalCost);
        return '${_numberFormat.format(totalCost)} ₽';
      }).toList()]);
      csvData.add(['Объем топлива', ...fuelRecords.map((records) {
        final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
        return '${_numberFormat.format(totalLiters)} л';
      }).toList()]);
      csvData.add(['Средний расход', ...List.generate(vehicles.length, (index) {
        final vehicle = vehicles[index];
        final records = fuelRecords[index];
        
        if (records.isEmpty || vehicle.currentMileage == 0) {
          return 'Н/Д';
        }
        
        final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
        final consumption = (totalLiters / vehicle.currentMileage) * 100;
        return '${_numberFormat.format(consumption)} л/100км';
      })]);
      
      csvData.add(['']);
      
      // Расходы на техобслуживание
      csvData.add(['РАСХОДЫ НА ТЕХОБСЛУЖИВАНИЕ', '', '', '', '']);
      csvData.add(['Общая стоимость', ...maintenanceRecords.map((records) {
        final totalCost = records.fold<double>(0, (sum, record) => sum + record.cost);
        return '${_numberFormat.format(totalCost)} ₽';
      }).toList()]);
      csvData.add(['Количество записей', ...maintenanceRecords.map((records) => records.length.toString()).toList()]);
      csvData.add(['Средняя стоимость', ...maintenanceRecords.map((records) {
        if (records.isEmpty) return 'Н/Д';
        final totalCost = records.fold<double>(0, (sum, record) => sum + record.cost);
        final averageCost = totalCost / records.length;
        return '${_numberFormat.format(averageCost)} ₽';
      }).toList()]);
      
      csvData.add(['']);
      
      // Общая стоимость владения
      csvData.add(['ОБЩАЯ СТОИМОСТЬ ВЛАДЕНИЯ', '', '', '', '']);
      csvData.add(['Общая стоимость', ...List.generate(vehicles.length, (index) {
        final vehicle = vehicles[index];
        final fuelCost = fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
        final maintenanceCost = maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
        final purchaseCost = vehicle.purchasePrice ?? 0;
        final totalCost = purchaseCost + fuelCost + maintenanceCost;
        
        return '${_numberFormat.format(totalCost)} ₽';
      })]);
      csvData.add(['Стоимость за км', ...List.generate(vehicles.length, (index) {
        final vehicle = vehicles[index];
        final fuelCost = fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
        final maintenanceCost = maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
        final purchaseCost = vehicle.purchasePrice ?? 0;
        final totalCost = purchaseCost + fuelCost + maintenanceCost;
        
        if (vehicle.currentMileage == 0) return 'Н/Д';
        
        final costPerKm = totalCost / vehicle.currentMileage;
        return '${_numberFormat.format(costPerKm)} ₽/км';
      })]);
      
      final csv = const ListToCsvConverter().convert(csvData);
      final filePath = await _saveToFile(csv, 'vehicle_comparison', 'csv');
      
      _logger.i('Экспорт сравнения автомобилей в CSV завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта сравнения автомобилей в CSV: $e');
      rethrow;
    }
  }

  /// Экспорт данных сравнения автомобилей в PDF
  Future<String> exportVehicleComparisonToPdf({
    required List<Vehicle> vehicles,
    required List<List<FuelRecord>> fuelRecords,
    required List<List<MaintenanceRecord>> maintenanceRecords,
  }) async {
    try {
      _logger.i('Начало экспорта сравнения автомобилей в PDF, количество: ${vehicles.length}');
      
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Заголовок отчета
                pw.Text(
                  'Отчет сравнения автомобилей',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Дата создания: ${DateFormat('dd.MM.yyyy HH:mm', 'ru').format(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
                ),
                pw.SizedBox(height: 20),
                
                // Таблица сравнения
                pw.Text(
                  'Сравнительная таблица',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Параметр', ...vehicles.map((v) => v.shortName).toList()],
                  data: [
                    ['Марка и модель', ...vehicles.map((v) => v.fullName).toList()],
                    ['Год выпуска', ...vehicles.map((v) => v.year.toString()).toList()],
                    ['Пробег', ...vehicles.map((v) => '${_numberFormat.format(v.currentMileage)} км').toList()],
                    ['Возраст', ...vehicles.map((v) => '${DateTime.now().year - v.year} лет').toList()],
                    ['Тип топлива', ...vehicles.map((v) => v.fuelType ?? 'Не указан').toList()],
                    ['Тип двигателя', ...vehicles.map((v) => v.engineType ?? 'Не указан').toList()],
                    ['Цвет', ...vehicles.map((v) => v.color ?? 'Не указан').toList()],
                    ['Дата покупки', ...vehicles.map((v) => v.purchaseDate != null 
                        ? DateFormat('dd.MM.yyyy', 'ru').format(v.purchaseDate!) 
                        : 'Не указана').toList()],
                    ['Цена покупки', ...vehicles.map((v) => v.purchasePrice != null 
                        ? '${_numberFormat.format(v.purchasePrice)} ₽' 
                        : 'Не указана').toList()],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
                pw.SizedBox(height: 20),
                
                // Расходы на топливо
                pw.Text(
                  'Расходы на топливо',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Параметр', ...vehicles.map((v) => v.shortName).toList()],
                  data: [
                    ['Общая стоимость', ...fuelRecords.map((records) {
                      final totalCost = records.fold<double>(0, (sum, record) => sum + record.totalCost);
                      return '${_numberFormat.format(totalCost)} ₽';
                    }).toList()],
                    ['Объем топлива', ...fuelRecords.map((records) {
                      final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
                      return '${_numberFormat.format(totalLiters)} л';
                    }).toList()],
                    ['Средний расход', ...List.generate(vehicles.length, (index) {
                      final vehicle = vehicles[index];
                      final records = fuelRecords[index];
                      
                      if (records.isEmpty || vehicle.currentMileage == 0) {
                        return 'Н/Д';
                      }
                      
                      final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
                      final consumption = (totalLiters / vehicle.currentMileage) * 100;
                      return '${_numberFormat.format(consumption)} л/100км';
                    })],
                    ['Мин. цена за литр', ...List.generate(vehicles.length, (index) {
                      final records = fuelRecords[index];
                      
                      if (records.isEmpty) {
                        return 'Н/Д';
                      }
                      
                      final minPrice = records.map((r) => r.pricePerLiter).reduce(math.min);
                      return '${_numberFormat.format(minPrice)} ₽';
                    })],
                    ['Макс. цена за литр', ...List.generate(vehicles.length, (index) {
                      final records = fuelRecords[index];
                      
                      if (records.isEmpty) {
                        return 'Н/Д';
                      }
                      
                      final maxPrice = records.map((r) => r.pricePerLiter).reduce(math.max);
                      return '${_numberFormat.format(maxPrice)} ₽';
                    })],
                    ['Средняя цена за литр', ...List.generate(vehicles.length, (index) {
                      final records = fuelRecords[index];
                      
                      if (records.isEmpty) {
                        return 'Н/Д';
                      }
                      
                      final totalCost = records.fold<double>(0, (sum, record) => sum + record.totalCost);
                      final totalLiters = records.fold<double>(0, (sum, record) => sum + record.liters);
                      final averagePrice = totalLiters > 0 ? totalCost / totalLiters : 0;
                      return '${_numberFormat.format(averagePrice)} ₽';
                    })],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
                pw.SizedBox(height: 20),
                
                // Расходы на техобслуживание
                pw.Text(
                  'Расходы на техобслуживание',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Параметр', ...vehicles.map((v) => v.shortName).toList()],
                  data: [
                    ['Общая стоимость', ...maintenanceRecords.map((records) {
                      final totalCost = records.fold<double>(0, (sum, record) => sum + record.cost);
                      return '${_numberFormat.format(totalCost)} ₽';
                    }).toList()],
                    ['Количество записей', ...maintenanceRecords.map((records) => records.length.toString()).toList()],
                    ['Средняя стоимость', ...maintenanceRecords.map((records) {
                      if (records.isEmpty) return 'Н/Д';
                      final totalCost = records.fold<double>(0, (sum, record) => sum + record.cost);
                      final averageCost = totalCost / records.length;
                      return '${_numberFormat.format(averageCost)} ₽';
                    }).toList()],
                    ['Самое дорогое ТО', ...List.generate(vehicles.length, (index) {
                      final records = maintenanceRecords[index];
                      
                      if (records.isEmpty) {
                        return 'Н/Д';
                      }
                      
                      final maxCost = records.map((r) => r.cost).reduce(math.max);
                      return '${_numberFormat.format(maxCost)} ₽';
                    })],
                    ['Самое дешевое ТО', ...List.generate(vehicles.length, (index) {
                      final records = maintenanceRecords[index];
                      
                      if (records.isEmpty) {
                        return 'Н/Д';
                      }
                      
                      final minCost = records.map((r) => r.cost).reduce(math.min);
                      return '${_numberFormat.format(minCost)} ₽';
                    })],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
                pw.SizedBox(height: 20),
                
                // Общая стоимость владения
                pw.Text(
                  'Общая стоимость владения',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Параметр', ...vehicles.map((v) => v.shortName).toList()],
                  data: [
                    ['Общая стоимость', ...List.generate(vehicles.length, (index) {
                      final vehicle = vehicles[index];
                      final fuelCost = fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
                      final maintenanceCost = maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
                      final purchaseCost = vehicle.purchasePrice ?? 0;
                      final totalCost = purchaseCost + fuelCost + maintenanceCost;
                      
                      return '${_numberFormat.format(totalCost)} ₽';
                    })],
                    ['Стоимость за км', ...List.generate(vehicles.length, (index) {
                      final vehicle = vehicles[index];
                      final fuelCost = fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
                      final maintenanceCost = maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
                      final purchaseCost = vehicle.purchasePrice ?? 0;
                      final totalCost = purchaseCost + fuelCost + maintenanceCost;
                      
                      if (vehicle.currentMileage == 0) return 'Н/Д';
                      
                      final costPerKm = totalCost / vehicle.currentMileage;
                      return '${_numberFormat.format(costPerKm)} ₽/км';
                    })],
                    ['Стоимость в месяц', ...List.generate(vehicles.length, (index) {
                      final vehicle = vehicles[index];
                      final fuelCost = fuelRecords[index].fold<double>(0, (sum, record) => sum + record.totalCost);
                      final maintenanceCost = maintenanceRecords[index].fold<double>(0, (sum, record) => sum + record.cost);
                      final purchaseCost = vehicle.purchasePrice ?? 0;
                      final totalCost = purchaseCost + fuelCost + maintenanceCost;
                      
                      if (vehicle.purchaseDate == null) return 'Н/Д';
                      
                      final monthsOwned = DateTime.now().difference(vehicle.purchaseDate!).inDays / 30;
                      if (monthsOwned <= 0) return 'Н/Д';
                      
                      final costPerMonth = totalCost / monthsOwned;
                      return '${_numberFormat.format(costPerMonth)} ₽/мес';
                    })],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();
      final filePath = await _saveToFile(bytes, 'vehicle_comparison', 'pdf');
      
      _logger.i('Экспорт сравнения автомобилей в PDF завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта сравнения автомобилей в PDF: $e');
      rethrow;
    }
  }
  
  /// Экспорт данных сравнения автомобилей в JSON
  Future<String> exportVehicleComparisonToJson({
    required List<Vehicle> vehicles,
    required List<List<FuelRecord>> fuelRecords,
    required List<List<MaintenanceRecord>> maintenanceRecords,
  }) async {
    try {
      _logger.i('Начало экспорта сравнения автомобилей в JSON, количество: ${vehicles.length}');
      
      final comparisonData = {
        'report_info': {
          'title': 'Отчет сравнения автомобилей CarAppQ',
          'created_at': DateTime.now().toIso8601String(),
          'vehicle_count': vehicles.length,
        },
        'vehicles': List.generate(vehicles.length, (index) {
          final vehicle = vehicles[index];
          final fuelRecs = fuelRecords[index];
          final maintenanceRecs = maintenanceRecords[index];
          
          // Расчеты по топливу
          final totalFuelCost = fuelRecs.fold<double>(0, (sum, record) => sum + record.totalCost);
          final totalFuelLiters = fuelRecs.fold<double>(0, (sum, record) => sum + record.liters);
          final fuelConsumption = (fuelRecs.isNotEmpty && vehicle.currentMileage > 0) 
              ? (totalFuelLiters / vehicle.currentMileage) * 100 
              : 0;
          
          // Расчеты по техобслуживанию
          final totalMaintenanceCost = maintenanceRecs.fold<double>(0, (sum, record) => sum + record.cost);
          
          // Расчеты по стоимости владения
          final purchaseCost = vehicle.purchasePrice ?? 0;
          final totalOwnershipCost = purchaseCost + totalFuelCost + totalMaintenanceCost;
          final costPerKm = (vehicle.currentMileage > 0) ? totalOwnershipCost / vehicle.currentMileage : 0;
          
          return {
            'vehicle_info': {
              'id': vehicle.id,
              'make': vehicle.make,
              'model': vehicle.model,
              'year': vehicle.year,
              'license_plate': vehicle.licensePlate,
              'current_mileage': vehicle.currentMileage,
              'color': vehicle.color,
              'engine_type': vehicle.engineType,
              'fuel_type': vehicle.fuelType,
              'purchase_date': vehicle.purchaseDate?.toIso8601String(),
              'purchase_price': vehicle.purchasePrice,
            },
            'fuel_statistics': {
              'total_cost': totalFuelCost,
              'total_liters': totalFuelLiters,
              'average_consumption': fuelConsumption,
              'min_price_per_liter': fuelRecs.isNotEmpty ? fuelRecs.map((r) => r.pricePerLiter).reduce(math.min) : 0,
              'max_price_per_liter': fuelRecs.isNotEmpty ? fuelRecs.map((r) => r.pricePerLiter).reduce(math.max) : 0,
              'average_price_per_liter': fuelRecs.isNotEmpty 
                  ? totalFuelCost / totalFuelLiters 
                  : 0,
              'record_count': fuelRecs.length,
            },
            'maintenance_statistics': {
              'total_cost': totalMaintenanceCost,
              'record_count': maintenanceRecs.length,
              'average_cost': maintenanceRecs.isNotEmpty ? totalMaintenanceCost / maintenanceRecs.length : 0,
              'max_cost': maintenanceRecs.isNotEmpty ? maintenanceRecs.map((r) => r.cost).reduce(math.max) : 0,
              'min_cost': maintenanceRecs.isNotEmpty ? maintenanceRecs.map((r) => r.cost).reduce(math.min) : 0,
            },
            'ownership_cost': {
              'total_cost': totalOwnershipCost,
              'cost_per_km': costPerKm,
              'purchase_cost': purchaseCost,
            }
          };
        }),
      };
      
      final jsonString = JsonEncoder.withIndent('  ').convert(comparisonData);
      final filePath = await _saveToFile(jsonString, 'vehicle_comparison', 'json');
      
      _logger.i('Экспорт сравнения автомобилей в JSON завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта сравнения автомобилей в JSON: $e');
      rethrow;
    }
  }

  /// Экспорт данных об автомобилях в CSV
  Future<String> exportVehiclesToCsv(List<Vehicle> vehicles) async {
    try {
      _logger.i('Начало экспорта автомобилей в CSV, количество: ${vehicles.length}');
      
      final csvData = <List<String>>[
        ['ID', 'Марка', 'Модель', 'Год', 'Гос. номер', 'Пробег', 'Дата покупки', 'Цвет', 'Тип двигателя', 'Тип топлива'],
        ...vehicles.map((vehicle) => [
          vehicle.id?.toString() ?? '',
          vehicle.make,
          vehicle.model,
          vehicle.year.toString(),
          vehicle.licensePlate ?? '',
          vehicle.currentMileage.toString(),
          vehicle.purchaseDate?.toIso8601String() ?? '',
          vehicle.color ?? '',
          vehicle.engineType ?? '',
          vehicle.fuelType ?? '',
        ]).toList(),
      ];

      final csv = const ListToCsvConverter().convert(csvData);
      final filePath = await _saveToFile(csv, 'vehicles', 'csv');
      
      _logger.i('Экспорт автомобилей в CSV завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта автомобилей в CSV: $e');
      rethrow;
    }
  }

  /// Экспорт данных о заправках в CSV
  Future<String> exportFuelRecordsToCsv(List<FuelRecord> records) async {
    try {
      _logger.i('Начало экспорта заправок в CSV, количество: ${records.length}');
      
      final csvData = <List<String>>[
        ['ID', 'ID автомобиля', 'Дата', 'Пробег', 'Литры', 'Цена за литр', 'Общая стоимость', 'Тип топлива', 'АЗС', 'Местоположение', 'Полный бак', 'Заметки'],
        ...records.map((record) => [
          record.id?.toString() ?? '',
          record.vehicleId.toString(),
          record.date.toIso8601String(),
          record.odometer.toString(),
          record.liters.toString(),
          record.pricePerLiter.toString(),
          record.totalCost.toString(),
          record.fuelType ?? '',
          record.station ?? '',
          record.location ?? '',
          record.fullTank ? 'Да' : 'Нет',
          record.notes ?? '',
        ]).toList(),
      ];

      final csv = const ListToCsvConverter().convert(csvData);
      final filePath = await _saveToFile(csv, 'fuel_records', 'csv');
      
      _logger.i('Экспорт заправок в CSV завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта заправок в CSV: $e');
      rethrow;
    }
  }

  /// Экспорт данных о техобслуживании в CSV
  Future<String> exportMaintenanceRecordsToCsv(List<MaintenanceRecord> records) async {
    try {
      _logger.i('Начало экспорта техобслуживания в CSV, количество: ${records.length}');
      
      final csvData = <List<String>>[
        ['ID', 'ID автомобиля', 'Тип обслуживания', 'Дата', 'Пробег', 'Стоимость', 'Описание', 'Поставщик услуг'],
        ...records.map((record) => [
          record.id?.toString() ?? '',
          record.vehicleId.toString(),
          record.serviceType,
          record.serviceDate.toIso8601String(),
          record.mileageAtService.toString(),
          record.cost.toString(),
          record.description ?? '',
          record.serviceProvider ?? '',
        ]).toList(),
      ];

      final csv = const ListToCsvConverter().convert(csvData);
      final filePath = await _saveToFile(csv, 'maintenance_records', 'csv');
      
      _logger.i('Экспорт техобслуживания в CSV завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта техобслуживания в CSV: $e');
      rethrow;
    }
  }

  /// Экспорт аналитических данных в CSV
  Future<String> exportAnalyticsToCsv(AnalyticsData data) async {
    try {
      _logger.i('Начало экспорта аналитики в CSV');
      
      final csvData = <List<String>>[];
      
      // Заголовок отчета
      csvData.add(['Аналитический отчет CarAppQ']);
      csvData.add(['Дата создания: ${DateFormat('dd.MM.yyyy HH:mm', 'ru').format(data.lastUpdated)}']);
      csvData.add(['']);
      
      // Статистика по автомобилям
      csvData.add(['Статистика по автомобилям']);
      csvData.add(['Всего автомобилей', data.vehicleStatistics.totalVehicles.toString()]);
      csvData.add(['Средний возраст', '${data.vehicleStatistics.averageAge.toStringAsFixed(1)} лет']);
      csvData.add(['Общий пробег', '${_numberFormat.format(data.vehicleStatistics.totalMileage)} км']);
      csvData.add(['Средний пробег', '${_numberFormat.format(data.vehicleStatistics.averageMileage)} км']);
      if (data.vehicleStatistics.mostPopularMake != null) {
        csvData.add(['Самая популярная марка', data.vehicleStatistics.mostPopularMake!]);
      }
      csvData.add(['']);
      
      // Статистика по топливу
      csvData.add(['Статистика по топливу']);
      csvData.add(['Всего записей', data.fuelStatistics.totalRecords.toString()]);
      csvData.add(['Общий объем', '${data.fuelStatistics.totalLiters.toStringAsFixed(1)} л']);
      csvData.add(['Общая стоимость', '${_numberFormat.format(data.fuelStatistics.totalCost)} ₽']);
      csvData.add(['Средняя цена за литр', '${data.fuelStatistics.averageCostPerLiter.toStringAsFixed(2)} ₽']);
      csvData.add(['Средний расход', '${data.fuelStatistics.averageConsumption.toStringAsFixed(2)} л/100км']);
      csvData.add(['']);
      
      // Статистика по техобслуживанию
      csvData.add(['Статистика по техобслуживанию']);
      csvData.add(['Всего записей', data.maintenanceStatistics.totalRecords.toString()]);
      csvData.add(['Общая стоимость', '${_numberFormat.format(data.maintenanceStatistics.totalCost)} ₽']);
      csvData.add(['Средняя стоимость услуги', '${data.maintenanceStatistics.averageCostPerService.toStringAsFixed(0)} ₽']);
      if (data.maintenanceStatistics.mostCommonService != null) {
        csvData.add(['Самая частая услуга', data.maintenanceStatistics.mostCommonService!]);
      }
      csvData.add(['']);
      
      // Финансовая статистика
      csvData.add(['Финансовая статистика']);
      csvData.add(['Общие расходы', '${_numberFormat.format(data.financialStatistics.totalSpending)} ₽']);
      csvData.add(['Среднемесячные расходы', '${_numberFormat.format(data.financialStatistics.monthlyAverageSpending)} ₽']);
      csvData.add(['Расходы на топливо', '${data.financialStatistics.fuelCostPercentage.toStringAsFixed(1)}%']);
      csvData.add(['Расходы на ТО', '${data.financialStatistics.maintenanceCostPercentage.toStringAsFixed(1)}%']);
      
      final csv = const ListToCsvConverter().convert(csvData);
      final filePath = await _saveToFile(csv, 'analytics_report', 'csv');
      
      _logger.i('Экспорт аналитики в CSV завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта аналитики в CSV: $e');
      rethrow;
    }
  }

  /// Экспорт данных об автомобилях в PDF
  Future<String> exportVehiclesToPdf(List<Vehicle> vehicles) async {
    try {
      _logger.i('Начало экспорта автомобилей в PDF, количество: ${vehicles.length}');
      
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              children: [
                pw.Text(
                  'Список автомобилей',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headers: ['Марка', 'Модель', 'Год', 'Гос. номер', 'Пробег'],
                  data: vehicles.map((vehicle) => [
                    vehicle.make,
                    vehicle.model,
                    vehicle.year.toString(),
                    vehicle.licensePlate ?? '',
                    '${vehicle.currentMileage} км',
                  ]).toList(),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();
      final filePath = await _saveToFile(bytes, 'vehicles', 'pdf');
      
      _logger.i('Экспорт автомобилей в PDF завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта автомобилей в PDF: $e');
      rethrow;
    }
  }

  /// Экспорт данных о заправках в PDF
  Future<String> exportFuelRecordsToPdf(List<FuelRecord> records) async {
    try {
      _logger.i('Начало экспорта заправок в PDF, количество: ${records.length}');
      
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              children: [
                pw.Text(
                  'Список заправок',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headers: ['Дата', 'Автомобиль', 'Литры', 'Стоимость', 'АЗС'],
                  data: records.map((record) => [
                    '${record.date.day}.${record.date.month}.${record.date.year}',
                    'ID: ${record.vehicleId}',
                    '${record.liters} л',
                    '${record.totalCost} ₽',
                    record.station ?? '',
                  ]).toList(),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();
      final filePath = await _saveToFile(bytes, 'fuel_records', 'pdf');
      
      _logger.i('Экспорт заправок в PDF завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта заправок в PDF: $e');
      rethrow;
    }
  }

  /// Экспорт данных о техобслуживании в PDF
  Future<String> exportMaintenanceRecordsToPdf(List<MaintenanceRecord> records) async {
    try {
      _logger.i('Начало экспорта техобслуживания в PDF, количество: ${records.length}');
      
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              children: [
                pw.Text(
                  'Список техобслуживания',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headers: ['Дата', 'Тип', 'Автомобиль', 'Стоимость'],
                  data: records.map((record) => [
                    '${record.serviceDate.day}.${record.serviceDate.month}.${record.serviceDate.year}',
                    record.serviceType,
                    'ID: ${record.vehicleId}',
                    '${record.cost} ₽',
                  ]).toList(),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();
      final filePath = await _saveToFile(bytes, 'maintenance_records', 'pdf');
      
      _logger.i('Экспорт техобслуживания в PDF завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта техобслуживания в PDF: $e');
      rethrow;
    }
  }

  /// Экспорт аналитических данных в PDF
  Future<String> exportAnalyticsToPdf(AnalyticsData data) async {
    try {
      _logger.i('Начало экспорта аналитики в PDF');
      
      final pdf = pw.Document();
      
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Заголовок отчета
                pw.Text(
                  'Аналитический отчет CarAppQ',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Дата создания: ${DateFormat('dd.MM.yyyy HH:mm', 'ru').format(data.lastUpdated)}',
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
                ),
                pw.SizedBox(height: 20),
                
                // Статистика по автомобилям
                pw.Text(
                  'Статистика по автомобилям',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Показатель', 'Значение'],
                  data: [
                    ['Всего автомобилей', data.vehicleStatistics.totalVehicles.toString()],
                    ['Средний возраст', '${data.vehicleStatistics.averageAge.toStringAsFixed(1)} лет'],
                    ['Общий пробег', '${_numberFormat.format(data.vehicleStatistics.totalMileage)} км'],
                    ['Средний пробег', '${_numberFormat.format(data.vehicleStatistics.averageMileage)} км'],
                    if (data.vehicleStatistics.mostPopularMake != null)
                      ['Самая популярная марка', data.vehicleStatistics.mostPopularMake!],
                  ].where((row) => row != null).toList(),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
                pw.SizedBox(height: 20),
                
                // Статистика по топливу
                pw.Text(
                  'Статистика по топливу',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Показатель', 'Значение'],
                  data: [
                    ['Всего записей', data.fuelStatistics.totalRecords.toString()],
                    ['Общий объем', '${data.fuelStatistics.totalLiters.toStringAsFixed(1)} л'],
                    ['Общая стоимость', '${_numberFormat.format(data.fuelStatistics.totalCost)} ₽'],
                    ['Средняя цена за литр', '${data.fuelStatistics.averageCostPerLiter.toStringAsFixed(2)} ₽'],
                    ['Средний расход', '${data.fuelStatistics.averageConsumption.toStringAsFixed(2)} л/100км'],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
                pw.SizedBox(height: 20),
                
                // Статистика по техобслуживанию
                pw.Text(
                  'Статистика по техобслуживанию',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Показатель', 'Значение'],
                  data: [
                    ['Всего записей', data.maintenanceStatistics.totalRecords.toString()],
                    ['Общая стоимость', '${_numberFormat.format(data.maintenanceStatistics.totalCost)} ₽'],
                    ['Средняя стоимость услуги', '${data.maintenanceStatistics.averageCostPerService.toStringAsFixed(0)} ₽'],
                    if (data.maintenanceStatistics.mostCommonService != null)
                      ['Самая частая услуга', data.maintenanceStatistics.mostCommonService!],
                  ].where((row) => row != null).toList(),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
                pw.SizedBox(height: 20),
                
                // Финансовая статистика
                pw.Text(
                  'Финансовая статистика',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Показатель', 'Значение'],
                  data: [
                    ['Общие расходы', '${_numberFormat.format(data.financialStatistics.totalSpending)} ₽'],
                    ['Среднемесячные расходы', '${_numberFormat.format(data.financialStatistics.monthlyAverageSpending)} ₽'],
                    ['Расходы на топливо', '${data.financialStatistics.fuelCostPercentage.toStringAsFixed(1)}%'],
                    ['Расходы на ТО', '${data.financialStatistics.maintenanceCostPercentage.toStringAsFixed(1)}%'],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();
      final filePath = await _saveToFile(bytes, 'analytics_report', 'pdf');
      
      _logger.i('Экспорт аналитики в PDF завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта аналитики в PDF: $e');
      rethrow;
    }
  }

  /// Экспорт отчета по периоду в CSV
  Future<String> exportPeriodReportToCsv({
    required List<Vehicle> vehicles,
    required List<FuelRecord> fuelRecords,
    required List<MaintenanceRecord> maintenanceRecords,
    required AnalyticsPeriod period,
  }) async {
    try {
      _logger.i('Начало экспорта отчета по периоду в CSV');
      
      final csvData = <List<String>>[];
      
      // Заголовок отчета
      csvData.add(['Отчет по периоду: ${_getPeriodDisplayName(period)}']);
      csvData.add(['Дата создания: ${DateFormat('dd.MM.yyyy HH:mm', 'ru').format(DateTime.now())}']);
      csvData.add(['']);
      
      // Сводка по периоду
      final periodStart = _getPeriodStart(period);
      final filteredFuelRecords = fuelRecords.where((record) => record.date.isAfter(periodStart)).toList();
      final filteredMaintenanceRecords = maintenanceRecords.where((record) => record.serviceDate.isAfter(periodStart)).toList();
      
      final fuelCost = filteredFuelRecords.fold<double>(0, (sum, record) => sum + record.totalCost);
      final maintenanceCost = filteredMaintenanceRecords.fold<double>(0, (sum, record) => sum + record.cost);
      final totalCost = fuelCost + maintenanceCost;
      
      csvData.add(['Сводка по периоду']);
      csvData.add(['Заправки', '${filteredFuelRecords.length}', '${fuelCost.toStringAsFixed(2)} ₽']);
      csvData.add(['Техобслуживание', '${filteredMaintenanceRecords.length}', '${maintenanceCost.toStringAsFixed(2)} ₽']);
      csvData.add(['Общие расходы', '', '${totalCost.toStringAsFixed(2)} ₽']);
      csvData.add(['']);
      
      // Детализация по автомобилям
      csvData.add(['Детализация по автомобилям']);
      csvData.add(['Автомобиль', 'Заправки', 'Стоимость заправок', 'Техобслуживание', 'Стоимость ТО', 'Общие расходы']);
      
      for (final vehicle in vehicles) {
        final vehicleFuelRecords = filteredFuelRecords
            .where((record) => record.vehicleId == vehicle.id)
            .toList();
        
        final vehicleMaintenanceRecords = filteredMaintenanceRecords
            .where((record) => record.vehicleId == vehicle.id)
            .toList();
        
        final vehicleFuelCost = vehicleFuelRecords.fold<double>(0, (sum, record) => sum + record.totalCost);
        final vehicleMaintenanceCost = vehicleMaintenanceRecords.fold<double>(0, (sum, record) => sum + record.cost);
        final vehicleTotalCost = vehicleFuelCost + vehicleMaintenanceCost;
        
        csvData.add([
          vehicle.fullName,
          '${vehicleFuelRecords.length}',
          '${vehicleFuelCost.toStringAsFixed(2)} ₽',
          '${vehicleMaintenanceRecords.length}',
          '${vehicleMaintenanceCost.toStringAsFixed(2)} ₽',
          '${vehicleTotalCost.toStringAsFixed(2)} ₽',
        ]);
      }
      
      csvData.add(['']);
      
      // Подробные данные по заправкам
      if (filteredFuelRecords.isNotEmpty) {
        csvData.add(['Подробные данные по заправкам']);
        csvData.add(['Дата', 'Автомобиль', 'Литры', 'Цена за литр', 'Стоимость', 'АЗС']);
        
        for (final record in filteredFuelRecords) {
          final vehicle = vehicles.firstWhere(
            (v) => v.id == record.vehicleId,
            orElse: () => Vehicle(
              id: record.vehicleId,
              make: 'Неизвестный',
              model: 'автомобиль',
              year: 0,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
          
          csvData.add([
            '${record.date.day}.${record.date.month}.${record.date.year}',
            vehicle.fullName,
            '${record.liters}',
            '${record.pricePerLiter.toStringAsFixed(2)} ₽',
            '${record.totalCost.toStringAsFixed(2)} ₽',
            record.station ?? '',
          ]);
        }
        csvData.add(['']);
      }
      
      // Подробные данные по техобслуживанию
      if (filteredMaintenanceRecords.isNotEmpty) {
        csvData.add(['Подробные данные по техобслуживанию']);
        csvData.add(['Дата', 'Автомобиль', 'Тип обслуживания', 'Стоимость', 'Поставщик услуг']);
        
        for (final record in filteredMaintenanceRecords) {
          final vehicle = vehicles.firstWhere(
            (v) => v.id == record.vehicleId,
            orElse: () => Vehicle(
              id: record.vehicleId,
              make: 'Неизвестный',
              model: 'автомобиль',
              year: 0,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
          
          csvData.add([
            '${record.serviceDate.day}.${record.serviceDate.month}.${record.serviceDate.year}',
            vehicle.fullName,
            record.serviceType,
            '${record.cost.toStringAsFixed(2)} ₽',
            record.serviceProvider ?? '',
          ]);
        }
      }
      
      final csv = const ListToCsvConverter().convert(csvData);
      final filePath = await _saveToFile(csv, 'period_report_${_getPeriodFileName(period)}', 'csv');
      
      _logger.i('Экспорт отчета по периоду в CSV завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта отчета по периоду в CSV: $e');
      rethrow;
    }
  }

  /// Экспорт отчета по периоду в PDF
  Future<String> exportPeriodReportToPdf({
    required List<Vehicle> vehicles,
    required List<FuelRecord> fuelRecords,
    required List<MaintenanceRecord> maintenanceRecords,
    required AnalyticsPeriod period,
  }) async {
    try {
      _logger.i('Начало экспорта отчета по периоду в PDF');
      
      final pdf = pw.Document();
      
      // Вычисление данных
      final periodStart = _getPeriodStart(period);
      final filteredFuelRecords = fuelRecords.where((record) => record.date.isAfter(periodStart)).toList();
      final filteredMaintenanceRecords = maintenanceRecords.where((record) => record.serviceDate.isAfter(periodStart)).toList();
      
      final fuelCost = filteredFuelRecords.fold<double>(0, (sum, record) => sum + record.totalCost);
      final maintenanceCost = filteredMaintenanceRecords.fold<double>(0, (sum, record) => sum + record.cost);
      final totalCost = fuelCost + maintenanceCost;
      
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Заголовок отчета
                pw.Text(
                  'Отчет по периоду: ${_getPeriodDisplayName(period)}',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Дата создания: ${DateFormat('dd.MM.yyyy HH:mm', 'ru').format(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 12, color: PdfColors.grey),
                ),
                pw.SizedBox(height: 20),
                
                // Сводка по периоду
                pw.Text(
                  'Сводка по периоду',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Table.fromTextArray(
                  headers: ['Категория', 'Количество', 'Стоимость'],
                  data: [
                    ['Заправки', '${filteredFuelRecords.length}', '${fuelCost.toStringAsFixed(2)} ₽'],
                    ['Техобслуживание', '${filteredMaintenanceRecords.length}', '${maintenanceCost.toStringAsFixed(2)} ₽'],
                    ['Общие расходы', '', '${totalCost.toStringAsFixed(2)} ₽'],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerLeft,
                  border: pw.TableBorder.all(),
                ),
                pw.SizedBox(height: 20),
                
                // Детализация по автомобилям
                if (vehicles.isNotEmpty) ...[
                  pw.Text(
                    'Детализация по автомобилям',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Table.fromTextArray(
                    headers: ['Автомобиль', 'Заправки', 'Стоимость', 'ТО', 'Стоимость', 'Всего'],
                    data: [
                      for (final vehicle in vehicles)
                        _buildVehicleReportRow(
                          vehicle,
                          filteredFuelRecords,
                          filteredMaintenanceRecords,
                        ),
                    ],
                    headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    cellAlignment: pw.Alignment.centerLeft,
                    border: pw.TableBorder.all(),
                  ),
                  pw.SizedBox(height: 20),
                ],
                
                // Подробные данные по заправкам
                if (filteredFuelRecords.isNotEmpty) ...[
                  pw.Text(
                    'Подробные данные по заправкам',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Table.fromTextArray(
                    headers: ['Дата', 'Автомобиль', 'Литры', 'Цена/л', 'Стоимость', 'АЗС'],
                    data: [
                      for (final record in filteredFuelRecords)
                        _buildFuelRecordRow(record, vehicles),
                    ],
                    headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    cellAlignment: pw.Alignment.centerLeft,
                    border: pw.TableBorder.all(),
                  ),
                  pw.SizedBox(height: 20),
                ],
                
                // Подробные данные по техобслуживанию
                if (filteredMaintenanceRecords.isNotEmpty) ...[
                  pw.Text(
                    'Подробные данные по техобслуживанию',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Table.fromTextArray(
                    headers: ['Дата', 'Автомобиль', 'Тип', 'Стоимость', 'Поставщик'],
                    data: [
                      for (final record in filteredMaintenanceRecords)
                        _buildMaintenanceRecordRow(record, vehicles),
                    ],
                    headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    cellAlignment: pw.Alignment.centerLeft,
                    border: pw.TableBorder.all(),
                  ),
                ],
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();
      final filePath = await _saveToFile(bytes, 'period_report_${_getPeriodFileName(period)}', 'pdf');
      
      _logger.i('Экспорт отчета по периоду в PDF завершен: $filePath');
      return filePath;
    } catch (e) {
      _logger.e('Ошибка экспорта отчета по периоду в PDF: $e');
      rethrow;
    }
  }

  /// Вспомогательный метод для создания строки отчета по автомобилю
  List<String> _buildVehicleReportRow(
    Vehicle vehicle,
    List<FuelRecord> fuelRecords,
    List<MaintenanceRecord> maintenanceRecords,
  ) {
    final vehicleFuelRecords = fuelRecords
        .where((record) => record.vehicleId == vehicle.id)
        .toList();
    
    final vehicleMaintenanceRecords = maintenanceRecords
        .where((record) => record.vehicleId == vehicle.id)
        .toList();
    
    final vehicleFuelCost = vehicleFuelRecords.fold<double>(0, (sum, record) => sum + record.totalCost);
    final vehicleMaintenanceCost = vehicleMaintenanceRecords.fold<double>(0, (sum, record) => sum + record.cost);
    final vehicleTotalCost = vehicleFuelCost + vehicleMaintenanceCost;
    
    return [
      vehicle.fullName,
      '${vehicleFuelRecords.length}',
      '${vehicleFuelCost.toStringAsFixed(2)} ₽',
      '${vehicleMaintenanceRecords.length}',
      '${vehicleMaintenanceCost.toStringAsFixed(2)} ₽',
      '${vehicleTotalCost.toStringAsFixed(2)} ₽',
    ];
  }

  /// Вспомогательный метод для создания строки отчета по заправке
  List<String> _buildFuelRecordRow(FuelRecord record, List<Vehicle> vehicles) {
    final vehicle = vehicles.firstWhere(
      (v) => v.id == record.vehicleId,
      orElse: () => Vehicle(
        id: record.vehicleId,
        make: 'Неизвестный',
        model: 'автомобиль',
        year: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    
    return [
      '${record.date.day}.${record.date.month}.${record.date.year}',
      vehicle.fullName,
      '${record.liters}',
      '${record.pricePerLiter.toStringAsFixed(2)} ₽',
      '${record.totalCost.toStringAsFixed(2)} ₽',
      record.station ?? '',
    ];
  }

  /// Вспомогательный метод для создания строки отчета по техобслуживанию
  List<String> _buildMaintenanceRecordRow(MaintenanceRecord record, List<Vehicle> vehicles) {
    final vehicle = vehicles.firstWhere(
      (v) => v.id == record.vehicleId,
      orElse: () => Vehicle(
        id: record.vehicleId,
        make: 'Неизвестный',
        model: 'автомобиль',
        year: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    
    return [
      '${record.serviceDate.day}.${record.serviceDate.month}.${record.serviceDate.year}',
      vehicle.fullName,
      record.serviceType,
      '${record.cost.toStringAsFixed(2)} ₽',
      record.serviceProvider ?? '',
    ];
  }

  /// Получение отображаемого имени периода
  String _getPeriodDisplayName(AnalyticsPeriod period) {
    switch (period) {
      case AnalyticsPeriod.week:
        return 'Неделя';
      case AnalyticsPeriod.month:
        return 'Месяц';
      case AnalyticsPeriod.quarter:
        return 'Квартал';
      case AnalyticsPeriod.year:
        return 'Год';
      case AnalyticsPeriod.all:
        return 'Всё время';
    }
  }

  /// Получение имени файла для периода
  String _getPeriodFileName(AnalyticsPeriod period) {
    switch (period) {
      case AnalyticsPeriod.week:
        return 'week';
      case AnalyticsPeriod.month:
        return 'month';
      case AnalyticsPeriod.quarter:
        return 'quarter';
      case AnalyticsPeriod.year:
        return 'year';
      case AnalyticsPeriod.all:
        return 'all';
    }
  }

  /// Получение начала периода
  DateTime _getPeriodStart(AnalyticsPeriod period) {
    final now = DateTime.now();
    switch (period) {
      case AnalyticsPeriod.week:
        return now.subtract(const Duration(days: 7));
      case AnalyticsPeriod.month:
        return DateTime(now.year, now.month - 1, now.day);
      case AnalyticsPeriod.quarter:
        return DateTime(now.year, now.month - 3, now.day);
      case AnalyticsPeriod.year:
        return DateTime(now.year - 1, now.month, now.day);
      case AnalyticsPeriod.all:
        return DateTime(2000); // Достаточно давно
    }
  }

  /// Сохранение данных в файл
  Future<String> _saveToFile(dynamic data, String fileName, String extension) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/${fileName}_$timestamp.$extension';
      
      final file = File(filePath);
      
      if (data is String) {
        await file.writeAsString(data);
      } else if (data is List<int>) {
        await file.writeAsBytes(data);
      }
      
      return filePath;
    } catch (e) {
      _logger.e('Ошибка сохранения файла: $e');
      rethrow;
    }
  }

  // === МЕТОДЫ ИМПОРТА ===

  /// Импорт автомобилей из CSV
  Future<List<Vehicle>> importVehiclesFromCsv(String filePath) async {
    try {
      _logger.i('Начало импорта автомобилей из CSV: $filePath');
      
      final file = File(filePath);
      final csvString = await file.readAsString();
      
      final csvData = const CsvToListConverter().convert(csvString);
      
      // Пропускаем заголовок
      final vehicles = <Vehicle>[];
      final now = DateTime.now();
      
      for (var i = 1; i < csvData.length; i++) {
        final row = csvData[i];
        if (row.length < 10) continue;
        
        final vehicle = Vehicle(
          make: row[1] as String,
          model: row[2] as String,
          year: int.parse(row[3] as String),
          licensePlate: (row[4] as String?) != null && (row[4] as String?)!.isNotEmpty ? row[4] as String : null,
          currentMileage: int.parse(row[5] as String),
          purchaseDate: (row[6] as String?) != null && (row[6] as String?)!.isNotEmpty ? DateTime.parse(row[6] as String) : null,
          color: (row[7] as String?) != null && (row[7] as String?)!.isNotEmpty ? row[7] as String : null,
          engineType: (row[8] as String?) != null && (row[8] as String?)!.isNotEmpty ? row[8] as String : null,
          fuelType: (row[9] as String?) != null && (row[9] as String?)!.isNotEmpty ? row[9] as String : null,
          createdAt: now,
          updatedAt: now,
        );
        
        vehicles.add(vehicle);
      }
      
      _logger.i('Импортировано ${vehicles.length} автомобилей из CSV');
      return vehicles;
    } catch (e) {
      _logger.e('Ошибка импорта автомобилей из CSV: $e');
      rethrow;
    }
  }

  /// Импорт записей о заправках из CSV
  Future<List<FuelRecord>> importFuelRecordsFromCsv(String filePath) async {
    try {
      _logger.i('Начало импорта заправок из CSV: $filePath');
      
      final file = File(filePath);
      final csvString = await file.readAsString();
      
      final csvData = const CsvToListConverter().convert(csvString);
      
      // Пропускаем заголовок
      final records = <FuelRecord>[];
      final now = DateTime.now();
      
      for (var i = 1; i < csvData.length; i++) {
        final row = csvData[i];
        if (row.length < 12) continue;
        
        final record = FuelRecord(
          vehicleId: int.parse(row[1] as String),
          date: DateTime.parse(row[2] as String),
          odometer: int.parse(row[3] as String),
          liters: double.parse(row[4] as String),
          pricePerLiter: double.parse(row[5] as String),
          totalCost: double.parse(row[6] as String),
          fuelType: (row[7] as String?) != null && (row[7] as String?)!.isNotEmpty ? row[7] as String : null,
          station: (row[8] as String?) != null && (row[8] as String?)!.isNotEmpty ? row[8] as String : null,
          location: (row[9] as String?) != null && (row[9] as String?)!.isNotEmpty ? row[9] as String : null,
          fullTank: row[10] as String == 'Да',
          notes: (row[11] as String?) != null && (row[11] as String?)!.isNotEmpty ? row[11] as String : null,
          createdAt: now,
          updatedAt: now,
        );
        
        records.add(record);
      }
      
      _logger.i('Импортировано ${records.length} записей о заправках из CSV');
      return records;
    } catch (e) {
      _logger.e('Ошибка импорта заправок из CSV: $e');
      rethrow;
    }
  }

  /// Импорт записей о техобслуживании из CSV
  Future<List<MaintenanceRecord>> importMaintenanceRecordsFromCsv(String filePath) async {
    try {
      _logger.i('Начало импорта техобслуживания из CSV: $filePath');
      
      final file = File(filePath);
      final csvString = await file.readAsString();
      
      final csvData = const CsvToListConverter().convert(csvString);
      
      // Пропускаем заголовок
      final records = <MaintenanceRecord>[];
      final now = DateTime.now();
      
      for (var i = 1; i < csvData.length; i++) {
        final row = csvData[i];
        if (row.length < 8) continue;
        
        final record = MaintenanceRecord(
          vehicleId: int.parse(row[1] as String),
          serviceType: row[2] as String,
          serviceDate: DateTime.parse(row[3] as String),
          mileageAtService: int.parse(row[4] as String),
          cost: double.parse(row[5] as String),
          description: (row[6] as String?) != null && (row[6] as String?)!.isNotEmpty ? row[6] as String : null,
          serviceProvider: (row[7] as String?) != null && (row[7] as String?)!.isNotEmpty ? row[7] as String : null,
          createdAt: now,
          updatedAt: now,
        );
        
        records.add(record);
      }
      
      _logger.i('Импортировано ${records.length} записей о техобслуживании из CSV');
      return records;
    } catch (e) {
      _logger.e('Ошибка импорта техобслуживания из CSV: $e');
      rethrow;
    }
  }
}