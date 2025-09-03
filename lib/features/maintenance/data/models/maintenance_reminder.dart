/// Модель напоминания о техническом обслуживании
/// 
/// Содержит информацию о предстоящем или просроченном техобслуживании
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
    required this.intervalKm,
    required this.currentKm,
    required this.isOverdue,
    required this.daysUntilDue,
    required this.kmUntilDue,
  });

  /// Проверка, является ли напоминание срочным (просроченным)
  bool get isUrgent => isOverdue;

  /// Получение текстового описания состояния
  String get statusText {
    if (isOverdue) {
      return 'Просрочено';
    } else if (daysUntilDue <= 7) {
      return 'Срочно';
    } else {
      return 'Плановое';
    }
  }

  /// Получение цвета для отображения статуса
  String get statusColor {
    if (isOverdue) {
      return 'red';
    } else if (daysUntilDue <= 7) {
      return 'orange';
    } else {
      return 'green';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceReminder &&
        other.vehicleId == vehicleId &&
        other.serviceType == serviceType;
  }

  @override
  int get hashCode => Object.hash(vehicleId, serviceType);

  @override
  String toString() {
    return 'MaintenanceReminder(vehicleId: $vehicleId, serviceType: $serviceType, isOverdue: $isOverdue)';
  }
}