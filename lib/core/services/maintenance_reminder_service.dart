import 'package:logger/logger.dart';

import '../../features/maintenance/data/models/maintenance_record.dart';
import '../../features/maintenance/data/repositories/maintenance_repository.dart';
import '../../features/vehicles/data/models/vehicle.dart';
import '../../features/vehicles/data/repositories/vehicle_repository.dart';
import '../../features/settings/data/services/settings_service.dart';
import 'database_service.dart';
import 'notification_service.dart';

/// Модель напоминания о техобслуживании
class MaintenanceReminder {
  final int vehicleId;
  final String vehicleName;
  final String serviceType;
  final DateTime lastServiceDate;
  final int intervalDays;
  final int? intervalKm;
  final int currentKm;
  final bool isOverdue;
  final int daysUntilDue;
  final int? kmUntilDue;

  const MaintenanceReminder({
    required this.vehicleId,
    required this.vehicleName,
    required this.serviceType,
    required this.lastServiceDate,
    required this.intervalDays,
    this.intervalKm,
    required this.currentKm,
    required this.isOverdue,
    required this.daysUntilDue,
    this.kmUntilDue,
  });
}

/// Сервис для управления напоминаниями о техобслуживании
/// 
/// Проверяет сроки техобслуживания и отправляет уведомления
class MaintenanceReminderService {
  static final MaintenanceReminderService _instance = MaintenanceReminderService._internal();
  final Logger _logger = Logger();
  
  late final MaintenanceRepository _maintenanceRepository;
  late final VehicleRepository _vehicleRepository;
  
  MaintenanceReminderService._internal() {
    _maintenanceRepository = MaintenanceRepository(DatabaseService.instance);
    _vehicleRepository = VehicleRepository(databaseService: DatabaseService.instance);
  }
  
  /// Получение единственного экземпляра сервиса
  static MaintenanceReminderService get instance => _instance;
  
  /// Проверка всех автомобилей на необходимость техобслуживания
  Future<List<MaintenanceReminder>> checkAllMaintenanceReminders() async {
    try {
      _logger.i('Проверка напоминаний о техобслуживании для всех автомобилей');
      
      // Получаем настройки
      final settings = await SettingsService.instance.loadSettings();
      if (!settings.maintenanceReminders) {
        _logger.d('Напоминания о техобслуживании отключены в настройках');
        return [];
      }
      
      // Получаем все автомобили
      final vehicles = await _vehicleRepository.getAllVehicles();
      final List<MaintenanceReminder> reminders = [];
      
      for (final vehicle in vehicles) {
        final vehicleReminders = await _checkVehicleMaintenanceReminders(vehicle, settings.reminderDaysBefore);
        reminders.addAll(vehicleReminders);
      }
      
      _logger.i('Найдено ${reminders.length} напоминаний о техобслуживании');
      return reminders;
    } catch (e) {
      _logger.e('Ошибка при проверке напоминаний о техобслуживании: $e');
      return [];
    }
  }
  
  /// Проверка напоминаний для конкретного автомобиля
  Future<List<MaintenanceReminder>> _checkVehicleMaintenanceReminders(Vehicle vehicle, int reminderDaysBefore) async {
    try {
      final records = await _maintenanceRepository.getMaintenanceRecords(vehicle.id!);
      final List<MaintenanceReminder> reminders = [];
      
      // Группируем записи по типу обслуживания
      final Map<String, List<MaintenanceRecord>> recordsByType = {};
      for (final record in records) {
        recordsByType.putIfAbsent(record.serviceType, () => []).add(record);
      }
      
      // Проверяем каждый тип обслуживания
      for (final entry in recordsByType.entries) {
        final serviceType = entry.key;
        final serviceRecords = entry.value;
        
        // Сортируем по дате (последняя запись первая)
        serviceRecords.sort((a, b) => b.serviceDate.compareTo(a.serviceDate));
        final lastRecord = serviceRecords.first;
        
        // Определяем интервалы обслуживания
        final intervals = _getServiceIntervals(serviceType);
        if (intervals.isEmpty) continue;
        
        final intervalDays = intervals['days'] as int;
        final intervalKm = intervals['km'] as int?;
        
        // Вычисляем следующую дату обслуживания
        final nextServiceDate = lastRecord.serviceDate.add(Duration(days: intervalDays));
        final daysUntilDue = nextServiceDate.difference(DateTime.now()).inDays;
        
        // Проверяем по пробегу (если указан)
        int? kmUntilDue;
        if (intervalKm != null) {
          final nextServiceKm = lastRecord.mileageAtService + intervalKm;
          kmUntilDue = nextServiceKm - vehicle.currentMileage;
        }
        
        // Определяем, нужно ли напоминание
        final isOverdue = daysUntilDue < 0;
        final needsReminder = isOverdue || daysUntilDue <= reminderDaysBefore || (kmUntilDue != null && kmUntilDue <= 0);
        
        if (needsReminder) {
          reminders.add(MaintenanceReminder(
            vehicleId: vehicle.id!,
            vehicleName: '${vehicle.make} ${vehicle.model}',
            serviceType: serviceType,
            lastServiceDate: lastRecord.serviceDate,
            intervalDays: intervalDays,
            intervalKm: intervalKm,
            currentKm: vehicle.currentMileage,
            isOverdue: isOverdue,
            daysUntilDue: daysUntilDue,
            kmUntilDue: kmUntilDue,
          ));
        }
      }
      
      return reminders;
    } catch (e) {
      _logger.e('Ошибка при проверке напоминаний для автомобиля ${vehicle.id}: $e');
      return [];
    }
  }
  
  /// Получение интервалов обслуживания для типа сервиса
  Map<String, dynamic> _getServiceIntervals(String serviceType) {
    final Map<String, Map<String, dynamic>> intervals = {
      'Замена масла': {'days': 365, 'km': 10000},
      'Замена фильтров': {'days': 365, 'km': 15000},
      'Диагностика': {'days': 180},
      'Замена тормозных колодок': {'days': 730, 'km': 30000},
      'Замена свечей зажигания': {'days': 730, 'km': 30000},
      'Техосмотр': {'days': 365},
      'Регулировка развал-схождения': {'days': 365, 'km': 20000},
      'Замена ремня ГРМ': {'days': 1460, 'km': 80000}, // 4 года
      'Замена охлаждающей жидкости': {'days': 730, 'km': 40000},
      'Замена тормозной жидкости': {'days': 730},
    };
    
    return intervals[serviceType] ?? {};
  }
  
  /// Отправка уведомлений для списка напоминаний
  Future<void> sendRemindersNotifications(List<MaintenanceReminder> reminders) async {
    try {
      final notificationService = NotificationService.instance;
      
      for (final reminder in reminders) {
        if (reminder.isOverdue) {
          await notificationService.showUrgentMaintenanceAlert(
            vehicleName: reminder.vehicleName,
            serviceType: reminder.serviceType,
            overdueDays: -reminder.daysUntilDue,
          );
        } else {
          await notificationService.showMaintenanceReminder(
            vehicleName: reminder.vehicleName,
            serviceType: reminder.serviceType,
            daysRemaining: reminder.daysUntilDue,
            kmRemaining: reminder.kmUntilDue,
          );
        }
      }
      
      _logger.i('Отправлено ${reminders.length} уведомлений о техобслуживании');
    } catch (e) {
      _logger.e('Ошибка при отправке уведомлений: $e');
    }
  }
  
  /// Получение количества активных напоминаний
  Future<int> getActiveRemindersCount() async {
    final reminders = await checkAllMaintenanceReminders();
    return reminders.length;
  }
  
  /// Получение срочных напоминаний (просроченные)
  Future<List<MaintenanceReminder>> getUrgentReminders() async {
    final allReminders = await checkAllMaintenanceReminders();
    return allReminders.where((reminder) => reminder.isOverdue).toList();
  }
  
  /// Планирование регулярной проверки напоминаний
  Future<void> scheduleRegularCheck() async {
    try {
      _logger.i('Планирование регулярной проверки напоминаний о техобслуживании');
      
      // В будущем здесь можно добавить планировщик задач
      // Пока просто выполняем проверку
      final reminders = await checkAllMaintenanceReminders();
      
      if (reminders.isNotEmpty) {
        await sendRemindersNotifications(reminders);
      }
    } catch (e) {
      _logger.e('Ошибка при планировании проверки напоминаний: $e');
    }
  }
}