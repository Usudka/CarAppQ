# CarAppQ

CarAppQ is a comprehensive Flutter-based car management application for Android that helps users manage vehicle maintenance, track fuel consumption, and receive intelligent reminders.

## Features

### ✅ Completed Modules

#### Vehicles Management
- Add/edit/delete vehicles
- Detailed vehicle information
- Vehicle statistics and analytics
- Advanced search and filtering
- Batch operations

#### Fuel Management
- Full CRUD operations for fuel records
- Automatic fuel consumption calculations
- Statistics and analytics
- Search and filtering

#### Maintenance Management
- Add maintenance records
- Filterable maintenance list
- Maintenance statistics

#### Settings
- Full application settings
- Notification and reminder configuration
- Theme and language management
- Settings export/import
- Diagnostic information

#### Notifications
- Full notification system
- Maintenance reminders
- Dashboard integration
- Overdue and upcoming reminders

#### Analytics
- Basic expense analytics
- Charts and diagrams
- Trends and forecasting
- Comparative analysis
- **Export reports in CSV/PDF formats**

#### Core Services
- SQLite database operations
- Routing system
- State management (Provider)
- **Complete data export functionality (CSV/PDF)**

### 🚀 Key Features

1. **Complete Data Export** - Export all data (vehicles, fuel records, maintenance records, analytics) to CSV or PDF formats
2. **Intelligent Reminders** - Automatic maintenance reminders based on vehicle data
3. **Comprehensive Analytics** - Detailed statistics and trends for all vehicle-related expenses
4. **Responsive Design** - Works on phones and tablets with adaptive layouts
5. **Offline First** - All data stored locally with no internet required

## Technical Stack

- **Framework**: Flutter 3.1+
- **State Management**: Provider
- **Database**: SQLite (sqflite)
- **UI Components**: Material Design
- **Local Notifications**: flutter_local_notifications
- **Data Export**: pdf, csv packages
- **Internationalization**: intl package

## Installation

1. Clone the repository
2. Run `flutter pub get`
3. Connect an Android device or start an emulator
4. Run `flutter run`

## Export Functionality

The application provides comprehensive export capabilities for all data types:

- **Vehicles**: Export vehicle list to CSV or PDF
- **Fuel Records**: Export fuel records to CSV or PDF
- **Maintenance Records**: Export maintenance records to CSV or PDF
- **Analytics**: Export analytics reports to CSV or PDF

All export files are saved to the device's documents directory with timestamped filenames.

## Architecture

The application follows a modular architecture with separate features for vehicles, fuel, maintenance, settings, and analytics. Each feature has its own data models, repositories, providers, and UI components.

## Contributing

This project is actively developed with regular updates and improvements. Check the tasks.md file for current development status and upcoming features.

## License

This project is proprietary and intended for personal use.