/// Модель записи о заправке
/// 
/// Содержит всю информацию о заправке автомобиля
class FuelRecord {
  final int? id;
  final int vehicleId;
  final DateTime date;
  final int odometer; // Показания одометра на момент заправки
  final double liters; // Количество литров
  final double pricePerLiter; // Цена за литр
  final double totalCost; // Общая стоимость
  final String? fuelType; // Тип топлива (92, 95, 98, ДТ и т.д.)
  final String? station; // Название АЗС
  final String? location; // Местоположение
  final bool fullTank; // Полный бак или нет
  final String? notes; // Дополнительные заметки
  final DateTime createdAt;
  final DateTime updatedAt;

  const FuelRecord({
    this.id,
    required this.vehicleId,
    required this.date,
    required this.odometer,
    required this.liters,
    required this.pricePerLiter,
    required this.totalCost,
    this.fuelType,
    this.station,
    this.location,
    this.fullTank = true,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Создание копии с измененными полями
  FuelRecord copyWith({
    int? id,
    int? vehicleId,
    DateTime? date,
    int? odometer,
    double? liters,
    double? pricePerLiter,
    double? totalCost,
    String? fuelType,
    String? station,
    String? location,
    bool? fullTank,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FuelRecord(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      odometer: odometer ?? this.odometer,
      liters: liters ?? this.liters,
      pricePerLiter: pricePerLiter ?? this.pricePerLiter,
      totalCost: totalCost ?? this.totalCost,
      fuelType: fuelType ?? this.fuelType,
      station: station ?? this.station,
      location: location ?? this.location,
      fullTank: fullTank ?? this.fullTank,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Преобразование в Map для базы данных
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'date': date.toIso8601String(),
      'odometer': odometer,
      'liters': liters,
      'price_per_liter': pricePerLiter,
      'total_cost': totalCost,
      'fuel_type': fuelType,
      'station': station,
      'location': location,
      'full_tank': fullTank ? 1 : 0,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Создание объекта из Map базы данных
  factory FuelRecord.fromMap(Map<String, dynamic> map) {
    return FuelRecord(
      id: map['id']?.toInt(),
      vehicleId: map['vehicle_id']?.toInt() ?? 0,
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      odometer: map['odometer']?.toInt() ?? 0,
      liters: map['liters']?.toDouble() ?? 0.0,
      pricePerLiter: map['price_per_liter']?.toDouble() ?? 0.0,
      totalCost: map['total_cost']?.toDouble() ?? 0.0,
      fuelType: map['fuel_type'],
      station: map['station'],
      location: map['location'],
      fullTank: (map['full_tank'] ?? 1) == 1,
      notes: map['notes'],
      createdAt: DateTime.parse(
        map['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        map['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  /// Расчет расхода топлива на 100км (если есть предыдущая заправка)
  /// 
  /// [previousRecord] Предыдущая запись о заправке
  /// Возвращает расход в л/100км или null если расчет невозможен
  double? calculateConsumption(FuelRecord? previousRecord) {
    if (previousRecord == null || !previousRecord.fullTank || !fullTank) {
      return null;
    }
    
    final distance = odometer - previousRecord.odometer;
    if (distance <= 0) return null;
    
    return (liters / distance) * 100;
  }

  /// Расчет стоимости километра
  double get costPerKm {
    if (liters == 0) return 0.0;
    // Примерный расчет на основе общей стоимости и литров
    // Более точный расчет возможен с предыдущими записями
    return totalCost / (liters * 10); // Условное значение
  }

  /// Получение отформатированной даты
  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  /// Получение отформатированной стоимости
  String get formattedCost {
    return '${totalCost.toStringAsFixed(2)} ₽';
  }

  /// Получение отформатированного объема
  String get formattedLiters {
    return '${liters.toStringAsFixed(2)} л';
  }

  @override
  String toString() {
    return 'FuelRecord{id: $id, vehicleId: $vehicleId, date: $date, '
           'liters: $liters, totalCost: $totalCost, station: $station}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is FuelRecord &&
      other.id == id &&
      other.vehicleId == vehicleId &&
      other.date == date &&
      other.odometer == odometer &&
      other.liters == liters &&
      other.pricePerLiter == pricePerLiter &&
      other.totalCost == totalCost;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      vehicleId.hashCode ^
      date.hashCode ^
      odometer.hashCode ^
      liters.hashCode ^
      pricePerLiter.hashCode ^
      totalCost.hashCode;
  }

  /// Создание тестовой записи (для разработки)
  factory FuelRecord.test() {
    final now = DateTime.now();
    
    return FuelRecord(
      vehicleId: 1,
      date: now.subtract(const Duration(days: 5)),
      odometer: 50000,
      liters: 40.0,
      pricePerLiter: 50.0,
      totalCost: 2000.0,
      fuelType: 'АИ-95',
      station: 'Лукойл',
      location: 'Москва',
      fullTank: true,
      notes: 'Полный бак',
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Создание пустой записи (для форм)
  factory FuelRecord.empty() {
    final now = DateTime.now();
    
    return FuelRecord(
      vehicleId: 0,
      date: now,
      odometer: 0,
      liters: 0.0,
      pricePerLiter: 0.0,
      totalCost: 0.0,
      fullTank: true,
      createdAt: now,
      updatedAt: now,
    );
  }
}