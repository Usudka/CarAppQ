import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Сервис для управления локальными уведомлениями
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final Logger _logger = Logger();
  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  bool _isInitialized = false;
  
  NotificationService._internal();
  
  /// Получение единственного экземпляра сервиса
  static NotificationService get instance => _instance;
  
  /// Инициализация сервиса уведомлений
  Future<void> initialize() async {
    if (_isInitialized) {
      _logger.d('Сервис уведомлений уже инициализирован');
      return;
    }

    try {
      _logger.i('Начало инициализации сервиса уведомлений');
      
      // Инициализация временных зон
      tz.initializeTimeZones();
      
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
      
      // Настройки для Android
      const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // Настройки для iOS
      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      
      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      // Инициализация плагина
      final bool? initialized = await _flutterLocalNotificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      
      if (initialized == true) {
        _isInitialized = true;
        _logger.i('Сервис уведомлений успешно инициализирован');
      } else {
        _logger.e('Ошибка инициализации сервиса уведомлений');
      }
    } catch (e) {
      _logger.e('Ошибка при инициализации сервиса уведомлений: $e');
    }
  }
  
  /// Обработчик нажатия на уведомление
  void _onNotificationTapped(NotificationResponse response) {
    _logger.d('Нажатие на уведомление: ${response.payload}');
    // Можно добавить навигацию к соответствующему экрану
  }

  /// Запрос разрешения на отправку уведомлений
  Future<bool> requestPermissions() async {
    if (!_isInitialized) {
      _logger.w('Сервис не инициализирован. Вызов initialize() перед requestPermissions()');
      await initialize();
    }

    try {
      _logger.d('Запрос разрешений на уведомления');
      
      // Запрос разрешений для Android
      final bool? androidPermission = await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      
      // Запрос разрешений для iOS
      final bool? iosPermission = await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      
      final bool hasPermissions = androidPermission ?? iosPermission ?? true;
      
      if (hasPermissions) {
        _logger.i('Разрешения на уведомления получены');
      } else {
        _logger.w('Пользователь отклонил разрешения на уведомления');
      }
      
      return hasPermissions;
    } catch (e) {
      _logger.e('Ошибка при запросе разрешений: $e');
      return false;
    }
  }
  
  /// Отправка напоминания о техническом обслуживании
  Future<void> showMaintenanceReminder({
    required String vehicleName,
    required String serviceType,
    int? daysRemaining,
    int? kmRemaining,
  }) async {
    if (!_isInitialized) {
      _logger.w('Сервис не инициализирован');
      return;
    }

    try {
      _logger.d('Отправка напоминания о техобслуживании: $vehicleName - $serviceType');
      
      String title = 'Напоминание о ТО';
      String body;
      
      if (daysRemaining != null && kmRemaining != null) {
        body = '$vehicleName: $serviceType \nОсталось: $daysRemaining дн. / $kmRemaining км';
      } else if (daysRemaining != null) {
        body = '$vehicleName: $serviceType \nОсталось: $daysRemaining дней';
      } else if (kmRemaining != null) {
        body = '$vehicleName: $serviceType \nОсталось: $kmRemaining км';
      } else {
        body = '$vehicleName: $serviceType \nПора проходить обслуживание';
      }
      
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'maintenance_channel',
        'Напоминания о ТО',
        channelDescription: 'Напоминания о плановом техническом обслуживании',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      );
      
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      await _flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000, // Уникальный ID
        title,
        body,
        details,
        payload: 'maintenance:$vehicleName:$serviceType',
      );
      
      _logger.i('Напоминание о ТО отправлено');
    } catch (e) {
      _logger.e('Ошибка при отправке напоминания о ТО: $e');
    }
  }
  
  /// Отправка критического уведомления
  Future<void> showUrgentMaintenanceAlert({
    required String vehicleName,
    required String serviceType,
    required int overdueDays,
  }) async {
    if (!_isInitialized) {
      _logger.w('Сервис не инициализирован');
      return;
    }

    try {
      _logger.w('Отправка критического уведомления: $vehicleName - $serviceType просрочено на $overdueDays дней');
      
      const String title = 'Критическое уведомление!';
      final String body = '$vehicleName: $serviceType \nПросрочено на $overdueDays дней!\nНеобходимо срочное обслуживание';
      
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'urgent_maintenance_channel',
        'Критические уведомления о ТО',
        channelDescription: 'Критические уведомления о просроченном техобслуживании',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        enableVibration: true,
        playSound: true,
        color: Colors.red,
      );
      
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.critical,
      );
      
      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      await _flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000, // Уникальный ID
        title,
        body,
        details,
        payload: 'urgent_maintenance:$vehicleName:$serviceType:$overdueDays',
      );
      
      _logger.i('Критическое уведомление о ТО отправлено');
    } catch (e) {
      _logger.e('Ошибка при отправке критического уведомления: $e');
    }
  }
  
  /// Планирование периодических напоминаний
  Future<void> scheduleMaintenanceReminder({
    required int vehicleId,
    required String serviceType,
    required DateTime scheduledDate,
  }) async {
    if (!_isInitialized) {
      _logger.w('Сервис не инициализирован');
      return;
    }

    try {
      _logger.d('Планирование напоминания: ID $vehicleId - $serviceType на $scheduledDate');
      
      final int notificationId = vehicleId * 1000 + serviceType.hashCode % 1000;
      final tz.TZDateTime scheduledTZDate = tz.TZDateTime.from(scheduledDate, tz.local);
      
      // Планирование напоминания за 1 неделю
      final tz.TZDateTime weekBeforeDate = scheduledTZDate.subtract(const Duration(days: 7));
      if (weekBeforeDate.isAfter(DateTime.now())) {
        const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
          'scheduled_maintenance_channel',
          'Плановые напоминания о ТО',
          channelDescription: 'Плановые напоминания о техобслуживании',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        );
        
        const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );
        
        const NotificationDetails details = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );
        
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          notificationId,
          'Напоминание о ТО',
          '$serviceType \nОсталась 1 неделя',
          weekBeforeDate,
          details,
          payload: 'scheduled:$vehicleId:$serviceType',
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
        
        _logger.i('Напоминание запланировано на ${weekBeforeDate.toLocal()}');
      }
      
      // Планирование напоминания в день обслуживания
      if (scheduledTZDate.isAfter(DateTime.now())) {
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          notificationId + 1,
          'Время для ТО!',
          '$serviceType \nСегодня плановое обслуживание',
          scheduledTZDate,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'scheduled_maintenance_channel',
              'Плановые напоминания о ТО',
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          payload: 'scheduled_today:$vehicleId:$serviceType',
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    } catch (e) {
      _logger.e('Ошибка при планировании напоминания: $e');
    }
  }
  
  /// Отмена всех уведомлений для автомобиля
  Future<void> cancelVehicleNotifications(int vehicleId) async {
    if (!_isInitialized) {
      _logger.w('Сервис не инициализирован');
      return;
    }

    try {
      _logger.d('Отмена уведомлений для автомобиля ID: $vehicleId');
      
      // Получаем все запланированные уведомления
      final List<PendingNotificationRequest> pendingNotifications = 
          await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
      
      // Отменяем уведомления для конкретного автомобиля
      for (final notification in pendingNotifications) {
        if (notification.payload?.contains('$vehicleId:') == true) {
          await _flutterLocalNotificationsPlugin.cancel(notification.id);
          _logger.d('Отменено уведомление ID: ${notification.id}');
        }
      }
      
      _logger.i('Все уведомления для автомобиля $vehicleId отменены');
    } catch (e) {
      _logger.e('Ошибка при отмене уведомлений для автомобиля: $e');
    }
  }
  
  /// Отмена всех уведомлений
  Future<void> cancelAllNotifications() async {
    if (!_isInitialized) {
      _logger.w('Сервис не инициализирован');
      return;
    }

    try {
      _logger.i('Отмена всех уведомлений');
      
      await _flutterLocalNotificationsPlugin.cancelAll();
      
      _logger.i('Все уведомления отменены');
    } catch (e) {
      _logger.e('Ошибка при отмене всех уведомлений: $e');
    }
  }

  /// Получение списка запланированных уведомлений
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_isInitialized) {
      _logger.w('Сервис не инициализирован');
      return [];
    }

    try {
      final notifications = await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
      _logger.d('Количество запланированных уведомлений: ${notifications.length}');
      return notifications;
    } catch (e) {
      _logger.e('Ошибка при получении списка уведомлений: $e');
      return [];
    }
  }
}