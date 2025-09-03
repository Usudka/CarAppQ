import 'package:intl/intl.dart';

/// Модель записи о техническом обслуживании
/// 
/// Содержит информацию о проведенном или запланированном техобслуживании
class MaintenanceRecord {
  final int? id;
  final int vehicleId;
  final String serviceType;
  final String? description;
  final double cost;
  final int mileageAtService;
  final DateTime serviceDate;
  final String? serviceProvider;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MaintenanceRecord({
    this.id,
    required this.vehicleId,
    required this.serviceType,
    this.description,
    required this.cost,
    required this.mileageAtService,
    required this.serviceDate,
    this.serviceProvider,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Создание записи из Map (из базы данных)
  factory MaintenanceRecord.fromMap(Map<String, dynamic> map) {
    return MaintenanceRecord(
      id: map['id'] as int?,
      vehicleId: map['vehicle_id'] as int,
      serviceType: map['service_type'] as String,
      description: map['description'] as String?,
      cost: (map['cost'] as num?)?.toDouble() ?? 0.0,
      mileageAtService: map['mileage_at_service'] as int,
      serviceDate: DateTime.parse(map['service_date'] as String),
      serviceProvider: map['service_provider'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Преобразование в Map для сохранения в базу данных
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'vehicle_id': vehicleId,
      'service_type': serviceType,
      'description': description,
      'cost': cost,
      'mileage_at_service': mileageAtService,
      'service_date': serviceDate.toIso8601String(),
      'service_provider': serviceProvider,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Создание копии с измененными полями
  MaintenanceRecord copyWith({
    int? id,
    int? vehicleId,
    String? serviceType,
    String? description,
    double? cost,
    int? mileageAtService,
    DateTime? serviceDate,
    String? serviceProvider,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MaintenanceRecord(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      serviceType: serviceType ?? this.serviceType,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      mileageAtService: mileageAtService ?? this.mileageAtService,
      serviceDate: serviceDate ?? this.serviceDate,
      serviceProvider: serviceProvider ?? this.serviceProvider,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Форматированная дата обслуживания
  String get formattedServiceDate {
    return DateFormat('dd.MM.yyyy').format(serviceDate);
  }

  /// Форматированная стоимость
  String get formattedCost {
    return '${cost.toStringAsFixed(0)} ₽';
  }

  /// Проверка валидности записи
  bool get isValid {
    return serviceType.isNotEmpty && 
           cost >= 0 && 
           mileageAtService >= 0;
  }

  /// Получение иконки для типа обслуживания
  String get serviceIcon {
    switch (serviceType.toLowerCase()) {
      case 'замена масла':
      case 'oil change':
        return '🛢️';
      case 'замена тормозных колодок':
      case 'brake pads':
        return '🛑';
      case 'замена шин':
      case 'tire replacement':
        return '🛞';
      case 'диагностика':
      case 'diagnostics':
        return '🔧';
      case 'замена фильтров':
      case 'filter replacement':
        return '🏭';
      default:
        return '🔧';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceRecord && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MaintenanceRecord(id: $id, serviceType: $serviceType, cost: $cost, date: $formattedServiceDate)';
  }

  /// Создание тестовой записи (для разработки)
  factory MaintenanceRecord.test() {
    final now = DateTime.now();
    
    return MaintenanceRecord(
      vehicleId: 1,
      serviceType: 'Замена масла',
      serviceDate: now.subtract(const Duration(days: 30)),
      mileageAtService: 50000,
      cost: 2000.0,
      description: 'Замена синтетического масла',
      serviceProvider: 'Автосервис у дома',
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Создание пустой записи (для форм)
  factory MaintenanceRecord.empty() {
    final now = DateTime.now();
    
    return MaintenanceRecord(
      vehicleId: 0,
      serviceType: '',
      serviceDate: now,
      mileageAtService: 0,
      cost: 0.0,
      createdAt: now,
      updatedAt: now,
    );
  }
}