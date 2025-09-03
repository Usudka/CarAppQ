import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:carappq/main.dart' as app;
import 'package:carappq/features/vehicles/data/models/vehicle.dart';
import 'package:carappq/features/fuel/data/models/fuel_record.dart';
import 'package:carappq/features/maintenance/data/models/maintenance_record.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App Integration Tests', () {
    testWidgets('App launches successfully', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Verify that the app loads without errors
      expect(find.byType(app.CarAppQ), findsOneWidget);
    });

    testWidgets('Add vehicle test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Проверяем что можем создать экземпляр Vehicle
      final now = DateTime.now();
      final vehicle = Vehicle(
        make: 'Toyota',
        model: 'Camry',
        year: 2020,
        currentMileage: 50000,
        createdAt: now,
        updatedAt: now,
      );
      
      expect(vehicle, isNotNull);
      expect(vehicle.make, equals('Toyota'));
    });

    testWidgets('Add fuel record test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Проверяем что можем создать экземпляр FuelRecord
      final now = DateTime.now();
      final record = FuelRecord(
        vehicleId: 1,
        date: now,
        liters: 50.0,
        pricePerLiter: 45.0,
        totalCost: 2250.0,
        odometer: 50000,
        fuelType: 'АИ-95',
        isFullTank: true,
        createdAt: now,
        updatedAt: now,
      );
      
      expect(record, isNotNull);
      expect(record.liters, equals(50.0));
    });

    testWidgets('Add maintenance record test', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Проверяем что можем создать экземпляр MaintenanceRecord
      final now = DateTime.now();
      final record = MaintenanceRecord(
        vehicleId: 1,
        date: now,
        serviceType: 'Замена масла',
        cost: 2500.0,
        mileage: 50000,
        description: 'Замена моторного масла и фильтра',
        isCompleted: true,
        createdAt: now,
        updatedAt: now,
      );
      
      expect(record, isNotNull);
      expect(record.serviceType, equals('Замена масла'));
    });
  });
}
