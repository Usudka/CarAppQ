/// Константы приложения CarAppQ
/// 
/// Содержит основные константы для конфигурации приложения,
/// включая настройки базы данных, уведомлений и UI параметры
class AppConstants {
  // Предотвращение создания экземпляров
  AppConstants._();
  
  // === ИНФОРМАЦИЯ О ПРИЛОЖЕНИИ ===
  static const String appName = 'CarAppQ';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Автомобильный органайзер';
  
  // === БАЗА ДАННЫХ ===
  static const String databaseName = 'carappq.db';
  static const int databaseVersion = 4; // Обновлена версия базы данных для соответствия DatabaseService
  
  // Имена таблиц
  static const String vehiclesTable = 'vehicles';
  static const String maintenanceTable = 'maintenance_records';
  static const String fuelTable = 'fuel_records';
  static const String serviceIntervalsTable = 'service_intervals';
  static const String categoriesTable = 'maintenance_categories';
  
  // === УВЕДОМЛЕНИЯ ===
  static const String notificationChannelId = 'carappq_maintenance';
  static const String notificationChannelName = 'Напоминания о техобслуживании';
  static const String notificationChannelDescription = 
      'Уведомления о предстоящем техническом обслуживании автомобиля';
  
  // ID типов уведомлений
  static const int maintenanceReminderNotificationId = 1000;
  static const int urgentMaintenanceNotificationId = 2000;
  static const int insuranceReminderNotificationId = 3000;
  
  // === ПОРОГОВЫЕ ЗНАЧЕНИЯ ===
  // Статус обслуживания (в днях и километрах)
  static const int normalStatusDaysThreshold = 30;
  static const int warningStatusDaysThreshold = 7;
  static const int normalStatusKmThreshold = 1000;
  static const int warningStatusKmThreshold = 200;
  
  // Лимиты валидации
  static const int maxVehicleYear = 2030;
  static const int minVehicleYear = 1900;
  static const double maxMileage = 9999999.0;
  static const double maxFuelAmount = 999.0;
  static const double maxServiceCost = 999999.0;
  static const double maxMaintenanceCost = 999999.0;
  
  // === UI КОНСТАНТЫ ===
  // Размеры экранов
  static const double tabletBreakpoint = 600.0;
  static const double desktopBreakpoint = 1200.0;
  
  // Отступы и размеры
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 8.0;
  
  // Размеры кнопок (accessibility)
  static const double minTouchTarget = 48.0;
  static const double iconSize = 24.0;
  static const double largeIconSize = 32.0;
  
  // === ИНТЕРВАЛЫ ОБСЛУЖИВАНИЯ ===
  // Стандартные интервалы в километрах
  static const Map<String, int> defaultServiceIntervals = {
    'Замена масла': 10000,
    'Замена фильтра': 15000,
    'Замена тормозной жидкости': 40000,
    'Замена охлаждающей жидкости': 60000,
    'Замена свечей зажигания': 30000,
    'Проверка тормозов': 20000,
  };
  
  // Стандартные интервалы в днях
  static const Map<String, int> defaultTimeIntervals = {
    'Замена масла': 365,
    'Замена фильтра': 365,
    'Замена тормозной жидкости': 730, // 2 года
    'Замена охлаждающей жидкости': 1095, // 3 года
    'Проверка кондиционера': 365,
    'Техосмотр': 365,
  };
  
  // === ТИПЫ ТОПЛИВА ===
  static const List<String> fuelTypes = [
    'АИ-92',
    'АИ-95',
    'АИ-98',
    'ДТ',
    'Газ',
    'Электричество',
  ];
  
  // === ПОПУЛЯРНЫЕ МАРКИ АВТОМОБИЛЕЙ В РОССИИ ===
  // Заменено на мировые популярные марки (см. car_makes_data.dart)
  // Обновлено до актуальных данных 2025 года
  static const List<String> popularCarMakes = [
    'Acura',
    'Alfa Romeo',
    'Aston Martin',
    'Audi',
    'BMW',
    'BYD',
    'Bentley',
    'Bugatti',
    'Buick',
    'Cadillac',
    'Changan',
    'Chery',
    'Chevrolet',
    'Chrysler',
    'Datsun',
    'Dodge',
    'Ferrari',
    'Fiat',
    'Ford',
    'GMC',
    'Geely',
    'Genesis',
    'Great Wall',
    'Haval',
    'Honda',
    'Hongqi',
    'Hummer',
    'Hyundai',
    'Infiniti',
    'Jaguar',
    'Jeep',
    'Kia',
    'Lada',
    'Lamborghini',
    'Land Rover',
    'Lexus',
    'Li Ideal',
    'Lincoln',
    'Lotus',
    'MINI',
    'Mahindra',
    'Maserati',
    'Mazda',
    'McLaren',
    'Mercedes-Benz',
    'Mitsubishi',
    'NIO',
    'Nissan',
    'Perodua',
    'Porsche',
    'Proton',
    'Ram',
    'Renault',
    'Rolls-Royce',
    'Saab',
    'Scion',
    'SsangYong',
    'Subaru',
    'Suzuki',
    'Tata',
    'Tesla',
    'Toyota',
    'Volkswagen',
    'Volvo',
    'XPeng',
  ];
  
  // === ПОПУЛЯРНЫЕ МОДЕЛИ АВТОМОБИЛЕЙ В РОССИИ ===
  // Заменено на мировые популярные модели (см. car_makes_data.dart)
  // Обновлено до актуальных данных 2025 года
  static const Map<String, List<String>> popularCarModels = {
    // Acura
    'Acura': ['ILX', 'Integra', 'MDX', 'NSX', 'RDX', 'RLX', 'TLX'],
    // Alfa Romeo
    'Alfa Romeo': ['4C', 'Giulia', 'Stelvio', 'Tonale'],
    // Aston Martin
    'Aston Martin': ['DB11', 'DBS', 'DBX', 'Valhalla', 'Vantage', 'Vulcan'],
    // Audi
    'Audi': ['A1', 'A3', 'A4', 'A5', 'A6', 'A7', 'A8', 'Q2', 'Q3', 'Q4 e-tron', 'Q5', 'Q7', 'Q8', 'e-tron', 'e-tron GT'],
    // BMW
    'BMW': ['1 Series', '2 Series', '3 Series', '4 Series', '5 Series', '6 Series', '7 Series', '8 Series', 'M2', 'M3', 'M4', 'M5', 'M6', 'M8', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'XM', 'Z4', 'i3', 'i4', 'i7', 'iX', 'iX1', 'iX3'],
    // BYD
    'BYD': ['Atto 3', 'Dolphin', 'F0', 'Han', 'Qin', 'Seal', 'Song', 'Tang', 'Yuan', 'e2'],
    // Bentley
    'Bentley': ['Bentayga', 'Continental', 'Flying Spur', 'Mulsanne'],
    // Bugatti
    'Bugatti': ['Centodieci', 'Chiron', 'Divo', 'La Voiture Noire'],
    // Buick
    'Buick': ['Encore', 'Encore GX', 'Envision', 'LaCrosse', 'Lucerne', 'Regal', 'Verano'],
    // Cadillac
    'Cadillac': ['CT4', 'CT5', 'CT6', 'Escalade', 'Escalade ESV', 'Lyriq', 'XT4', 'XT5', 'XT6', 'XTS'],
    // Changan
    'Changan': ['Alsvin', 'Benni', 'CS35', 'CS55', 'CS75', 'CS85', 'CS95', 'EADO', 'Lamore', 'Raeton', 'UNI-T', 'UNI-V', 'UNI-Z'],
    // Chery
    'Chery': ['A1', 'A3', 'A5', 'Arrizo', 'Bonus', 'Cowin', 'E3', 'E5', 'QQ', 'Tiggo', 'Tiggo 2', 'Tiggo 3', 'Tiggo 4', 'Tiggo 5', 'Tiggo 7', 'Tiggo 8', 'Tiggo 9'],
    // Chevrolet
    'Chevrolet': ['Blazer', 'Bolt EUV', 'Bolt EV', 'Camaro', 'Colorado', 'Corvette', 'Equinox', 'Express', 'Impala', 'Malibu', 'Silverado 1500', 'Silverado 2500 HD', 'Silverado 3500 HD', 'Spark', 'Suburban', 'Tahoe', 'Trailblazer', 'Traverse', 'Trax'],
    // Chrysler
    'Chrysler': ['300', 'Aspen', 'Pacifica', 'Town & Country', 'Voyager'],
    // Datsun
    'Datsun': ['GO', 'GO+', 'Redi-GO', 'mi-DO', 'on-DO'],
    // Dodge
    'Dodge': ['Challenger', 'Charger', 'Durango', 'Grand Caravan', 'Journey', 'Ram 1500', 'Ram 2500', 'Ram 3500', 'Viper'],
    // Ferrari
    'Ferrari': ['296 GTB', '488', '812', 'F8', 'Purosangue', 'Roma', 'SF90'],
    // Fiat
    'Fiat': ['124 Spider', '500', '500L', '500X', 'Panda', 'Punto', 'Tipo'],
    // Ford
    'Ford': ['Bronco', 'Bronco Sport', 'E-Transit', 'Edge', 'Escape', 'Expedition', 'Explorer', 'F-150', 'F-150 Lightning', 'F-250 Super Duty', 'F-350 Super Duty', 'F-450 Super Duty', 'Fiesta', 'Focus', 'Fusion', 'GT', 'Maverick', 'Mustang', 'Mustang Mach-E', 'Ranger', 'Super Duty', 'Transit', 'Transit Connect'],
    // GMC
    'GMC': ['Acadia', 'Canyon', 'Hummer EV', 'Savana', 'Sierra 1500', 'Sierra 2500 HD', 'Sierra 3500 HD', 'Terrain', 'Yukon', 'Yukon XL'],
    // Geely
    'Geely': ['Atlas', 'Binrui', 'Boyue', 'Coolray', 'Emgrand', 'Emgrand EC7', 'GC9', 'GX3', 'GX7', 'Geometry A', 'Geometry C', 'Jiaji', 'LC', 'Livan X3', 'Livan X6', 'Livan X7', 'Monjaro', 'Preface', 'Tugella', 'Xingrui', 'Xingyue'],
    // Genesis
    'Genesis': ['Electrified G90', 'Electrified GV70', 'G70', 'G80', 'G90', 'GV60', 'GV70', 'GV80'],
    // Great Wall
    'Great Wall': ['Haval H1', 'Haval H2', 'Haval H3', 'Haval H4', 'Haval H5', 'Haval H6', 'Haval H6 Coupe', 'Haval H7', 'Haval H8', 'Haval H9', 'Haval Jolion', 'Haval M6', 'ORA Funky Cat', 'ORA Good Cat', 'ORA White Cat', 'Pao', 'Peri', 'Sailor', 'Tank 300', 'Tank 500', 'Wingle'],
    // Haval
    'Haval': ['F7', 'H2', 'H6', 'H9', 'Jolion', 'M6', 'M7'],
    // Honda
    'Honda': ['Accord', 'CR-V', 'Civic', 'Clarity', 'HR-V', 'Insight', 'Odyssey', 'Passport', 'Pilot', 'Ridgeline'],
    // Hongqi
    'Hongqi': ['E-HS3', 'E-HS9', 'H5', 'H7', 'H9', 'HS5', 'HS7', 'L5', 'S9'],
    // Hummer
    'Hummer': ['EV', 'H1', 'H2', 'H3'],
    // Hyundai
    'Hyundai': ['Accent', 'Elantra', 'Elantra N', 'Ioniq 5', 'Ioniq 6', 'Ioniq 7', 'Kona', 'Nexo', 'Palisade', 'Santa Cruz', 'Santa Fe', 'Sonata', 'Tucson', 'Veloster'],
    // Infiniti
    'Infiniti': ['Q50', 'Q60', 'Q70', 'QX30', 'QX50', 'QX55', 'QX60', 'QX80'],
    // Jaguar
    'Jaguar': ['E-PACE', 'F-PACE', 'F-TYPE', 'I-PACE', 'XE', 'XF', 'XJ', 'XK'],
    // Jeep
    'Jeep': ['Cherokee', 'Commander', 'Compass', 'Gladiator', 'Grand Cherokee', 'Grand Cherokee L', 'Liberty', 'Patriot', 'Renegade', 'Wrangler', 'Wrangler Unlimited'],
    // Kia
    'Kia': ['Carnival', 'Ceed', 'EV6', 'EV9', 'Forte', 'K5', 'Niro', 'Rio', 'Seltos', 'Sorento', 'Soul', 'Sportage', 'Stinger', 'Telluride'],
    // Lada
    'Lada': ['Granta', 'Kalina', 'Largus', 'Niva', 'Priora', 'Vesta', 'XRay'],
    // Lamborghini
    'Lamborghini': ['Aventador', 'Countach', 'Essenza', 'Huracán', 'Sian', 'Urus'],
    // Land Rover
    'Land Rover': ['Defender', 'Discovery', 'Discovery Sport', 'Range Rover', 'Range Rover Evoque', 'Range Rover Sport', 'Range Rover Velar'],
    // Lexus
    'Lexus': ['ES', 'GS', 'GX', 'IS', 'LC', 'LS', 'LX', 'NX', 'RC', 'RX', 'SC', 'UX'],
    // Li Ideal
    'Li Ideal': ['L6', 'L7', 'L8', 'L9', 'ONE'],
    // Lincoln
    'Lincoln': ['Aviator', 'Continental', 'Corsair', 'MKC', 'MKS', 'MKT', 'MKX', 'MKZ', 'Nautilus', 'Navigator'],
    // Lotus
    'Lotus': ['Elise', 'Emira', 'Evija', 'Evora', 'Exige'],
    // MINI
    'MINI': ['Clubman', 'Convertible', 'Countryman', 'Coupe', 'Hardtop', 'Paceman', 'Roadster'],
    // Mahindra
    'Mahindra': ['Bolero', 'KUV100', 'Marazzo', 'NuvoSport', 'Scorpio', 'TUV300', 'Verito', 'XUV300', 'XUV500', 'XUV700'],
    // Maserati
    'Maserati': ['Ghibli', 'GranTurismo', 'Grecale', 'Levante', 'MC20', 'Quattroporte'],
    // Mazda
    'Mazda': ['CX-3', 'CX-30', 'CX-5', 'CX-50', 'CX-7', 'CX-9', 'CX-90', 'MAZDA3', 'MAZDA6', 'MX-30', 'MX-5 Miata'],
    // McLaren
    'McLaren': ['570S', '600LT', '720S', '765LT', 'Artura', 'GT', 'P1', 'Senna'],
    // Mercedes-Benz
    'Mercedes-Benz': ['A-Class', 'C-Class', 'CLA', 'CLS', 'E-Class', 'EQB', 'EQE', 'EQS', 'EQS SUV', 'G-Class', 'GLA', 'GLB', 'GLC', 'GLE', 'GLS', 'M-Class', 'S-Class', 'SL', 'SLC'],
    // Mitsubishi
    'Mitsubishi': ['3000GT', 'ASX', 'Cordia', 'Diamante', 'Eclipse', 'Eclipse Cross', 'Endeavor', 'Expo', 'Galant', 'Lancer', 'Lancer Evolution', 'Mirage', 'Mirage G4', 'Montero', 'Montero Sport', 'Outlander', 'Outlander PHEV', 'Outlander Sport', 'Raider', 'Sigma', 'Starion', 'Tredia', 'i-MiEV'],
    // NIO
    'NIO': ['EC6', 'EC7', 'EL6', 'EL7', 'EL8', 'ES6', 'ES7', 'ES8', 'ET5', 'ET7', 'ET9'],
    // Nissan
    'Nissan': ['370Z', 'Altima', 'Armada', 'Frontier', 'GT-R', 'Juke', 'Kicks', 'Leaf', 'Maxima', 'Murano', 'NV200', 'Pathfinder', 'Rogue', 'Rogue Sport', 'Sentra', 'Titan', 'Versa', 'Z'],
    // Perodua
    'Perodua': ['Alza', 'Axia', 'Bezza', 'Kancil', 'Kenari', 'Myvi', 'Nauta', 'Persona', 'Rusa', 'Viva'],
    // Porsche
    'Porsche': ['718 Boxster', '718 Cayman', '911', 'Cayenne', 'Macan', 'Panamera', 'Taycan'],
    // Proton
    'Proton': ['Iriz', 'Persona', 'Saga', 'Satria', 'X50', 'X70', 'X90'],
    // Ram
    'Ram': ['ProMaster', 'ProMaster City', 'Ram 1500', 'Ram 2500', 'Ram 3500', 'Ram TRX'],
    // Renault
    'Renault': ['Arkana', 'Captur', 'Clio', 'Duster', 'Fluence', 'Kadjar', 'Kangoo', 'Kaptur', 'Koleos', 'Laguna', 'Latitude', 'Logan', 'Master', 'Megane', 'Modus', 'Sandero', 'Scenic', 'Talisman', 'Twingo', 'Twizy', 'Zoe'],
    // Rolls-Royce
    'Rolls-Royce': ['Cullinan', 'Dawn', 'Ghost', 'Phantom', 'Spectre', 'Wraith'],
    // Saab
    'Saab': ['9-3', '9-5', '900', '9000'],
    // Scion
    'Scion': ['FR-S', 'iA', 'iM', 'iQ', 'tC', 'xA', 'xB', 'xD'],
    // SsangYong
    'SsangYong': ['Actyon', 'Chairman', 'Istana', 'Korando', 'Kyron', 'Musso', 'Rexton', 'Rodius', 'Stavic', 'Tivoli'],
    // Subaru
    'Subaru': ['Ascent', 'BRZ', 'Crosstrek', 'Forester', 'Impreza', 'Legacy', 'Outback', 'Solterra', 'Tribeca', 'WRX', 'XV Crosstrek'],
    // Suzuki
    'Suzuki': ['Alto', 'Baleno', 'Celerio', 'Ciaz', 'Dzire', 'Ertiga', 'Grand Vitara', 'Ignis', 'Jimny', 'Kizashi', 'S-Cross', 'Swift', 'Vitara'],
    // Tata
    'Tata': ['Altroz', 'Gravitas', 'Harrier', 'Hexa', 'Indica', 'Indigo', 'Nexon', 'Safari', 'Sumo', 'Tiago', 'Tigor', 'Xenon'],
    // Tesla
    'Tesla': ['Cybertruck', 'Model 3', 'Model S', 'Model X', 'Model Y', 'Roadster'],
    // Toyota
    'Toyota': ['4Runner', '86', 'Avalon', 'Camry', 'Corolla', 'Corolla Cross', 'Corolla Hatchback', 'Crown', 'GR86', 'Highlander', 'Land Cruiser', 'Matrix', 'Mirai', 'Prius', 'Prius Prime', 'RAV4', 'RAV4 Prime', 'Sequoia', 'Sienna', 'Supra', 'Tacoma', 'Tundra', 'Venza', 'bZ4X'],
    // Volkswagen
    'Volkswagen': ['Arteon', 'Atlas', 'Beetle', 'GTI', 'Golf', 'Golf GTI', 'Golf R', 'ID.3', 'ID.4', 'ID.5', 'ID.6', 'ID.7', 'ID.Buzz', 'Jetta', 'Jetta GLI', 'Passat', 'Taos', 'Tiguan', 'Touareg', 'Up'],
    // Volvo
    'Volvo': ['C30', 'C40', 'C70', 'S40', 'S60', 'S80', 'S90', 'V50', 'V60', 'V70', 'V90', 'XC40', 'XC60', 'XC70', 'XC90'],
    // XPeng
    'XPeng': ['G3', 'G6', 'G9', 'P5', 'P7', 'X9'],
  };
  
  // === ЦВЕТА СТАТУСОВ ===
  static const Map<String, int> statusColors = {
    'normal': 0xFF4CAF50,    // Зеленый
    'warning': 0xFFFF9800,   // Оранжевый
    'critical': 0xFFF44336,  // Красный
    'unknown': 0xFF9E9E9E,   // Серый
  };
  
  // === НАСТРОЙКИ ПРОИЗВОДИТЕЛЬНОСТИ ===
  static const int maxListItemsPerPage = 50;
  static const int cacheExpirationHours = 24;
  static const int maxBackupFilesCount = 5;
  
  // === ФОРМАТЫ ДАННЫХ ===
  static const String dateFormat = 'dd.MM.yyyy';
  static const String dateTimeFormat = 'dd.MM.yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  
  // === НАСТРОЙКИ ЭКСПОРТА ===
  static const List<String> exportFormats = ['PDF', 'Excel', 'CSV'];
  static const String defaultExportFormat = 'PDF';
  
  // === НАСТРОЙКИ БЕЗОПАСНОСТИ ===
  static const int maxLoginAttempts = 3;
  static const int lockoutDurationMinutes = 15;
  static const bool requireBiometricAuth = false;
  
  // === СООБЩЕНИЯ ОБ ОШИБКАХ ===
  static const String errorDatabaseConnection = 'Ошибка подключения к базе данных';
  static const String errorNetworkConnection = 'Нет подключения к интернету';
  static const String errorValidation = 'Проверьте правильность введенных данных';
  static const String errorPermissionDenied = 'Недостаточно прав доступа';
  static const String errorFileNotFound = 'Файл не найден';
  
  // === СООБЩЕНИЯ УСПЕХА ===
  static const String successVehicleAdded = 'Автомобиль успешно добавлен';
  static const String successMaintenanceRecorded = 'Запись о техобслуживании сохранена';
  static const String successFuelRecorded = 'Заправка записана';
  static const String successDataExported = 'Данные успешно экспортированы';
}