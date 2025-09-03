import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../providers/settings_provider.dart';
import '../pages/settings_screen.dart';

/// Вкладка настроек для главного экрана
/// 
/// Отображает основные настройки и быстрый доступ к полному экрану настроек
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  'Ошибка загрузки настроек',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  provider.errorMessage ?? 'Неизвестная ошибка',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: provider.loadSettings,
                  child: const Text('Повторить'),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Быстрые настройки',
            backgroundColor: AppTheme.settingsColor,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
                tooltip: 'Все настройки',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Быстрые настройки
                _buildQuickSettingsCard(context, provider),
                
                const SizedBox(height: 16),
                
                // Информация о текущих настройках
                _buildCurrentSettingsCard(context, provider),
                
                const SizedBox(height: 16),
                
                // Ярлыки к основным разделам
                _buildShortcutsCard(context, provider),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Карточка быстрых настроек
  Widget _buildQuickSettingsCard(BuildContext context, SettingsProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.flash_on, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Быстрые настройки',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Темная тема
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Темная тема'),
              subtitle: const Text('Темное оформление интерфейса'),
              value: provider.isDarkTheme,
              onChanged: provider.isSaving ? null : provider.setDarkTheme,
              contentPadding: EdgeInsets.zero,
            ),
            
            const Divider(),
            
            // Уведомления
            SwitchListTile(
              secondary: const Icon(Icons.notifications),
              title: const Text('Уведомления'),
              subtitle: const Text('Push-уведомления о важных событиях'),
              value: provider.notificationsEnabled,
              onChanged: provider.isSaving ? null : provider.setNotifications,
              contentPadding: EdgeInsets.zero,
            ),
            
            const Divider(),
            
            // Напоминания о ТО
            SwitchListTile(
              secondary: const Icon(Icons.build),
              title: const Text('Напоминания о ТО'),
              subtitle: const Text('Уведомления о техобслуживании'),
              value: provider.maintenanceReminders,
              onChanged: provider.notificationsEnabled && !provider.isSaving
                  ? provider.setMaintenanceReminders
                  : null,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  /// Карточка текущих настроек
  Widget _buildCurrentSettingsCard(BuildContext context, SettingsProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Текущие настройки',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildSettingRow(
              context,
              'Валюта',
              '${provider.settings.currency} (${provider.currencySymbol})',
              Icons.attach_money,
            ),
            
            _buildSettingRow(
              context,
              'Расстояние',
              provider.distanceUnitName,
              Icons.straighten,
            ),
            
            _buildSettingRow(
              context,
              'Топливо',
              provider.fuelUnitName,
              Icons.local_gas_station,
            ),
            
            _buildSettingRow(
              context,
              'Язык',
              provider.settings.languageName,
              Icons.language,
            ),
          ],
        ),
      ),
    );
  }

  /// Карточка ярлыков
  Widget _buildShortcutsCard(BuildContext context, SettingsProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shortcut, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Быстрый доступ',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Кнопки быстрого доступа
            Row(
              children: [
                Expanded(
                  child: _buildShortcutButton(
                    context,
                    'Все настройки',
                    Icons.settings,
                    () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildShortcutButton(
                    context,
                    'Резервная копия',
                    Icons.backup,
                    () {
                      _showBackupDialog(context);
                    },
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Row(
              children: [
                Expanded(
                  child: _buildShortcutButton(
                    context,
                    'О приложении',
                    Icons.info,
                    () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildShortcutButton(
                    context,
                    'Сбросить',
                    Icons.restore,
                    () {
                      _showResetDialog(context, provider);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Строка настройки
  Widget _buildSettingRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  /// Кнопка ярлыка
  Widget _buildShortcutButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Диалог резервного копирования
  void _showBackupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Резервное копирование'),
        content: const Text(
          'Функция резервного копирования будет реализована в следующих версиях приложения.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ОК'),
          ),
        ],
      ),
    );
  }

  /// Диалог сброса настроек
  void _showResetDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сброс настроек'),
        content: const Text(
          'Вы уверены, что хотите сбросить все настройки к значениям по умолчанию? '
          'Это действие нельзя отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await provider.resetToDefaults();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Настройки сброшены к значениям по умолчанию'
                          : 'Не удалось сбросить настройки',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Сбросить'),
          ),
        ],
      ),
    );
  }
}