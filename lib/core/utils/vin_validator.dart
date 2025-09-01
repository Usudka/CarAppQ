/// Утилита для валидации VIN номеров
/// 
/// Предоставляет методы для проверки корректности VIN номеров
/// согласно стандартам ISO 3779 и ISO 4030
class VinValidator {
  /// Проверка валидности VIN номера
  /// 
  /// [vin] - VIN номер для проверки
  /// Возвращает true если VIN валиден, false в противном случае
  static bool isValid(String vin) {
    // Проверка длины
    if (vin.length != 17) {
      return false;
    }

    // Проверка на допустимые символы
    // VIN может содержать только латинские буквы и цифры, кроме I, O, Q
    if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(vin)) {
      return false;
    }

    // Проверка контрольной суммы (9-й символ)
    return _validateChecksum(vin);
  }

  /// Проверка контрольной суммы VIN
  /// 
  /// [vin] - VIN номер для проверки
  /// Возвращает true если контрольная сумма верна
  static bool _validateChecksum(String vin) {
    // Весовые коэффициенты для каждого символа VIN
    final weights = [8, 7, 6, 5, 4, 3, 2, 10, 0, 9, 8, 7, 6, 5, 4, 3, 2];
    
    // Значения символов (A=1, B=2, ..., H=8, J=1, K=2, ..., N=4, P=7, R=9, S=2, ..., Z=9)
    final charValues = {
      'A': 1, 'B': 2, 'C': 3, 'D': 4, 'E': 5, 'F': 6, 'G': 7, 'H': 8,
      'J': 1, 'K': 2, 'L': 3, 'M': 4, 'N': 5, 'P': 7, 'R': 9,
      'S': 2, 'T': 3, 'U': 4, 'V': 5, 'W': 6, 'X': 7, 'Y': 8, 'Z': 9,
      '0': 0, '1': 1, '2': 2, '3': 3, '4': 4, '5': 5, '6': 6, '7': 7, '8': 8, '9': 9
    };

    int sum = 0;
    for (int i = 0; i < vin.length; i++) {
      // Пропускаем 9-й символ (контрольная сумма)
      if (i == 8) continue;
      
      final char = vin[i];
      final value = charValues[char] ?? 0;
      sum += value * weights[i];
    }

    final checksum = sum % 11;
    final ninthChar = vin[8];
    
    // Если контрольная сумма 10, то 9-й символ должен быть 'X'
    if (checksum == 10) {
      return ninthChar == 'X';
    }
    
    // Иначе 9-й символ должен быть равен контрольной сумме
    return ninthChar == checksum.toString();
  }

  /// Получение информации из VIN номера
  /// 
  /// [vin] - VIN номер
  /// Возвращает Map с информацией о производителе, модели и годе
  static Map<String, dynamic> decode(String vin) {
    if (!isValid(vin)) {
      return {'error': 'Невалидный VIN номер'};
    }

    // Пример декодирования (упрощенная версия)
    // В реальном приложении здесь должна быть более сложная логика
    // с использованием баз данных производителей
    return {
      'manufacturer': _getManufacturer(vin.substring(0, 3)),
      'vehicleAttributes': vin.substring(3, 8),
      'checkDigit': vin[8],
      'modelYear': _getModelYear(vin[9]),
      'plantCode': vin.substring(10, 11),
      'sequentialNumber': vin.substring(11, 17),
    };
  }

  /// Получение производителя по WMI (первые 3 символа)
  static String _getManufacturer(String wmi) {
    // Это упрощенная реализация
    // В реальном приложении здесь должна быть база данных WMI
    final manufacturers = {
      '1HGBH': 'General Motors',
      '1N4AL': 'Nissan',
      '2T1BUR': 'Toyota',
      'JH4NA': 'Honda',
      'WBAVA': 'BMW',
      'WDDHF': 'Mercedes-Benz',
      'WVWZZ': 'Volkswagen',
    };

    // Поиск по префиксу
    for (final entry in manufacturers.entries) {
      if (wmi.startsWith(entry.key.substring(0, 3))) {
        return entry.value;
      }
    }

    return 'Неизвестный производитель';
  }

  /// Получение года модели по символу
  static int _getModelYear(String yearChar) {
    final yearMap = {
      'A': 1980, 'B': 1981, 'C': 1982, 'D': 1983, 'E': 1984, 'F': 1985, 'G': 1986, 'H': 1987,
      'J': 1988, 'K': 1989, 'L': 1990, 'M': 1991, 'N': 1992, 'P': 1993, 'R': 1994, 'S': 1995,
      'T': 1996, 'V': 1997, 'W': 1998, 'X': 1999, 'Y': 2000, '1': 2001, '2': 2002, '3': 2003,
      '4': 2004, '5': 2005, '6': 2006, '7': 2007, '8': 2008, '9': 2009, 'A': 2010, 'B': 2011,
      'C': 2012, 'D': 2013, 'E': 2014, 'F': 2015, 'G': 2016, 'H': 2017, 'J': 2018, 'K': 2019,
      'L': 2020, 'M': 2021, 'N': 2022, 'P': 2023, 'R': 2024, 'S': 2025, 'T': 2026, 'V': 2027,
      'W': 2028, 'X': 2029, 'Y': 2030,
    };

    // Для простоты возвращаем текущий год + 10 если символ не найден
    return yearMap[yearChar] ?? (DateTime.now().year + 10);
  }
}