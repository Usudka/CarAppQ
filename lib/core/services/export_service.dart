import 'dart:io';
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

/// Сервис для экспорта данных в различные форматы
class ExportService {
  static final ExportService _instance = ExportService._internal();
  final Logger _logger = Logger();
  final NumberFormat _numberFormat = NumberFormat('#,###.##', 'ru');

  ExportService._internal();

  /// Получение единственного экземпляра сервиса
  static ExportService get instance => _instance;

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
}