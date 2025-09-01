import '../../../../core/constants/app_constants.dart';

/// Модель данных автомобиля
/// 
/// Представляет информацию об автомобиле пользователя
/// включая базые характеристики и текущее состояние
class Vehicle {
  final int? id;
  final String make;
  final String model;
  final int year;
  final String? licensePlate;
  final String? vin; // Добавлено поле VIN
  final int currentMileage;
  final DateTime? purchaseDate;
  final String? color;
  final String? engineType;
  final String? fuelType;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Vehicle({
    this.id,
    required this.make,
    required this.model,
    required this.year,
    this.licensePlate,
    this.vin, // Добавлено поле VIN
    this.currentMileage = 0,
    this.purchaseDate,
    this.color,
    this.engineType,
    this.fuelType,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Создание экземпляра автомобиля из Map (из базы данных)
  /// 
  /// [map] Map с данными автомобиля из SQLite
  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] as int?,
      make: map['make'] as String,
      model: map['model'] as String,
      year: map['year'] as int,
      licensePlate: map['license_plate'] as String?,
      vin: map['vin'] as String?, // Добавлено поле VIN
      currentMileage: map['current_mileage'] as int? ?? 0,
      purchaseDate: map['purchase_date'] != null 
          ? DateTime.parse(map['purchase_date'] as String)
          : null,
      color: map['color'] as String?,
      engineType: map['engine_type'] as String?,
      fuelType: map['fuel_type'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Преобразование автомобиля в Map для сохранения в базу данных
  /// 
  /// Возвращает Map готовый для вставки в SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'make': make,
      'model': model,
      'year': year,
      'license_plate': licensePlate,
      'vin': vin, // Добавлено поле VIN
      'current_mileage': currentMileage,
      'purchase_date': purchaseDate?.toIso8601String(),
      'color': color,
      'engine_type': engineType,
      'fuel_type': fuelType,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Создание копии автомобиля с изменениями
  /// 
  /// Позволяет обновить отдельные поля, сохранив остальные
  Vehicle copyWith({
    int? id,
    String? make,
    String? model,
    int? year,
    String? licensePlate,
    String? vin, // Добавлено поле VIN
    int? currentMileage,
    DateTime? purchaseDate,
    String? color,
    String? engineType,
    String? fuelType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      licensePlate: licensePlate ?? this.licensePlate,
      vin: vin ?? this.vin, // Добавлено поле VIN
      currentMileage: currentMileage ?? this.currentMileage,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      color: color ?? this.color,
      engineType: engineType ?? this.engineType,
      fuelType: fuelType ?? this.fuelType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Получение полного названия автомобиля
  /// 
  /// Возвращает строку в формате "Марка Модель Год"
  String get fullName => '$make $model ($year)';

  /// Получение краткого названия автомобиля
  /// 
  /// Возвращает строку в формате "Марка Модель"
  String get shortName => '$make $model';

  /// Вычисление возраста автомобиля в годах
  /// 
  /// Возвращает количество лет с момента выпуска
  int get age => DateTime.now().year - year;

  /// Проверка является ли автомобиль новым (меньше 1 года)
  bool get isNew => age < 1;

  /// Проверка является ли автомобиль винтажным (старше 25 лет)
  bool get isVintage => age > 25;

  /// Валидация данных автомобиля
  /// 
  /// Проверяет корректность введенных данных
  /// Возвращает список ошибок или пустой список если все ОК
  List<String> validate() {
    final errors = <String>[];

    // Проверка обязательных полей
    if (make.trim().isEmpty) {
      errors.add('Марка автомобиля обязательна');
    }

    if (model.trim().isEmpty) {
      errors.add('Модель автомобиля обязательна');
    }

    // Проверка года выпуска
    if (year < AppConstants.minVehicleYear || year > AppConstants.maxVehicleYear) {
      errors.add('Год выпуска должен быть от ${AppConstants.minVehicleYear} до ${AppConstants.maxVehicleYear}');
    }

    // Проверка пробега
    if (currentMileage < 0) {
      errors.add('Пробег не может быть отрицательным');
    }

    if (currentMileage > AppConstants.maxMileage) {
      errors.add('Пробег не может превышать ${AppConstants.maxMileage} км');
    }

    // Проверка даты покупки
    if (purchaseDate != null && purchaseDate!.isAfter(DateTime.now())) {
      errors.add('Дата покупки не может быть в будущем');
    }

    // Проверка государственного номера
    if (licensePlate != null && licensePlate!.isNotEmpty) {
      if (licensePlate!.length < 5 || licensePlate!.length > 15) {
        errors.add('Государственный номер должен содержать от 5 до 15 символов');
      }
    }

    // Проверка VIN номера
    if (vin != null && vin!.isNotEmpty) {
      if (vin!.length != 17) {
        errors.add('VIN номер должен содержать 17 символов');
      }
      // Проверка на допустимые символы (латинские буквы и цифры)
      if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(vin!)) {
        errors.add('VIN номер содержит недопустимые символы (допустимы латинские буквы и цифры, кроме I, O, Q)');
      }
    }

    return errors;
  }

  /// Проверка является ли автомобиль валидным
  bool get isValid => validate().isEmpty;

  /// Создание тестового экземпляра автомобиля (для разработки)
  factory Vehicle.test({
    String? make,
    String? model,
    int? year,
    int? mileage,
  }) {
    final now = DateTime.now();
    
    return Vehicle(
      make: make ?? 'Toyota',
      model: model ?? 'Camry',
      year: year ?? 2020,
      currentMileage: mileage ?? 50000,
      licensePlate: 'А123БВ777',
      vin: '1HGBH41JXMN109186', // Добавлено тестовое значение VIN
      color: 'Белый',
      engineType: '2.5L',
      fuelType: 'АИ-95',
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Создание пустого автомобиля для форм
  factory Vehicle.empty() {
    final now = DateTime.now();
    
    return Vehicle(
      make: '',
      model: '',
      year: DateTime.now().year,
      currentMileage: 0,
      vin: '', // Добавлено пустое значение VIN
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Обновление пробега автомобиля
  /// 
  /// [newMileage] Новый пробег
  /// Возвращает обновленный экземпляр автомобиля
  Vehicle updateMileage(int newMileage) {
    if (newMileage < currentMileage) {
      throw ArgumentError('Новый пробег не может быть меньше текущего');
    }
    
    return copyWith(
      currentMileage: newMileage,
      updatedAt: DateTime.now(),
    );
  }

  /// Получение информации о следующем техобслуживании
  /// 
  /// Примерная логика на основе стандартных интервалов
  Map<String, dynamic> getNextMaintenanceInfo() {
    final oilChangeInterval = 10000;
    final kmSinceLastOilChange = currentMileage % oilChangeInterval;
    final kmUntilOilChange = oilChangeInterval - kmSinceLastOilChange;
    
    return {
      'nextServiceType': 'Замена масла',
      'kmRemaining': kmUntilOilChange,
      'isOverdue': kmUntilOilChange <= 0,
    };
  }

  @override
  String toString() {
    return 'Vehicle(id: $id, make: $make, model: $model, year: $year, mileage: $currentMileage)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Vehicle &&
        other.id == id &&
        other.make == make &&
        other.model == model &&
        other.year == year &&
        other.licensePlate == licensePlate &&
        other.vin == vin && // Добавлено поле VIN
        other.currentMileage == currentMileage;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      make,
      model,
      year,
      licensePlate,
      vin, // Добавлено поле VIN
      currentMileage,
    );
  }
}