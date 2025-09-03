import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';

/// Экран "О приложении"
/// 
/// Отображает информацию о приложении, версии и разработчике
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'О приложении',
        backgroundColor: AppTheme.settingsColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 32),
            
            // Логотип приложения
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.directions_car,
                size: 64,
                color: Theme.of(context).primaryColor,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Название приложения
            Text(
              'CarAppQ',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Описание
            Text(
              'Органайзер для автомобилистов',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Информационные карточки
            _buildInfoCard(
              context,
              'Версия',
              '1.0.0+1',
              Icons.info_outline,
            ),
            
            const SizedBox(height: 12),
            
            _buildInfoCard(
              context,
              'Дата сборки',
              '31 августа 2025',
              Icons.calendar_today,
            ),
            
            const SizedBox(height: 12),
            
            _buildInfoCard(
              context,
              'Платформа',
              'Flutter & Dart',
              Icons.flutter_dash,
            ),
            
            const SizedBox(height: 32),
            
            // Функции приложения
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Возможности приложения',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFeatureItem('Управление автомобилями'),
                    _buildFeatureItem('Учет технического обслуживания'),
                    _buildFeatureItem('Контроль заправок и расходов'),
                    _buildFeatureItem('Статистика и аналитика'),
                    _buildFeatureItem('Напоминания о ТО'),
                    _buildFeatureItem('Резервное копирование данных'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Техническая информация
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Техническая информация',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTechItem('База данных', 'SQLite'),
                    _buildTechItem('Архитектура', 'Clean Architecture'),
                    _buildTechItem('Состояние', 'Provider Pattern'),
                    _buildTechItem('Хранилище', 'SharedPreferences'),
                    _buildTechItem('Минимальный Android', 'API 21 (Android 5.0)'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Контактная информация
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Разработка и поддержка',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildContactItem(
                      context,
                      'Разработчик',
                      'CarAppQ Development Team',
                      Icons.code,
                    ),
                    _buildContactItem(
                      context,
                      'Техническая поддержка',
                      'support@carappq.com',
                      Icons.support_agent,
                      onTap: () => _copyToClipboard(context, 'support@carappq.com'),
                    ),
                    _buildContactItem(
                      context,
                      'Официальный сайт',
                      'www.carappq.com',
                      Icons.web,
                      onTap: () => _copyToClipboard(context, 'www.carappq.com'),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Лицензия
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Лицензия и авторские права',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '© 2025 CarAppQ Development Team. Все права защищены.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Приложение распространяется под лицензией MIT.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Создание информационной карточки
  Widget _buildInfoCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  /// Создание элемента функции
  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(feature),
          ),
        ],
      ),
    );
  }

  /// Создание технического элемента
  Widget _buildTechItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  /// Создание контактного элемента
  Widget _buildContactItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  /// Копирование в буфер обмена
  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Скопировано: $text'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}