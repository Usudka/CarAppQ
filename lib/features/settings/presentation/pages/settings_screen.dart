import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/dropdown_selector.dart';
import '../providers/settings_provider.dart';
import 'about_screen.dart';

/// Экран настроек приложения
/// 
/// Отображает все доступные настройки приложения
/// с возможностью их изменения
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.settingsColor,
        foregroundColor: Colors.white,
        title: const Text('Настройки'),
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        toolbarHeight: ResponsiveUtils.getAppBarHeight(context),
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export',
                child: ListTile(
                  leading: Icon(Icons.download),
                  title: Text('Экспорт настроек'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'import',
                child: ListTile(
                  leading: Icon(Icons.upload),
                  title: Text('Импорт настроек'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'reset',
                child: ListTile(
                  leading: Icon(Icons.restore, color: Colors.red),
                  title: Text('Сбросить настройки', style: TextStyle(color: Colors.red)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: ResponsiveBuilder(
        builder: (context, constraints) {
          return Consumer<SettingsProvider>(
            builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Ошибка загрузки настроек',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.errorMessage ?? 'Неизвестная ошибка',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.refresh(),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: ResponsiveUtils.getAdaptivePadding(context),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ResponsiveUtils.getContentWidth(context),
              ),
              child: Column(
              children: [
                // Основные настройки
                _buildSection(
                  context,
                  'Основные настройки',
                  [
                    _buildCurrencyTile(context, provider),
                    _buildDistanceUnitTile(context, provider),
                    _buildFuelUnitTile(context, provider),
                    _buildLanguageTile(context, provider),
                  ],
                ),

                // Настройки темы
                _buildSection(
                  context,
                  'Внешний вид',
                  [
                    _buildDarkThemeTile(context, provider),
                  ],
                ),

                // Настройки уведомлений
                _buildSection(
                  context,
                  'Уведомления',
                  [
                    _buildNotificationsTile(context, provider),
                    _buildMaintenanceRemindersTile(context, provider),
                    _buildFuelRemindersTile(context, provider),
                    if (provider.maintenanceReminders || provider.settings.fuelReminders)
                      _buildReminderDaysTile(context, provider),
                  ],
                ),

                // Настройки безопасности
                _buildSection(
                  context,
                  'Безопасность',
                  [
                    _buildConfirmDeleteTile(context, provider),
                  ],
                ),

                // Настройки резервного копирования
                _buildSection(
                  context,
                  'Резервное копирование',
                  [
                    _buildAutoBackupTile(context, provider),
                    if (provider.settings.autoBackup)
                      _buildBackupFrequencyTile(context, provider),
                  ],
                ),

                // Информация и поддержка
                _buildSection(
                  context,
                  'Информация',
                  [
                    _buildAboutTile(context),
                    _buildDiagnosticTile(context, provider),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
            ),
          );
            },
          );
        },
      ),
    );
  }

  /// Построение секции настроек
  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  /// Настройка валюты
  Widget _buildCurrencyTile(BuildContext context, SettingsProvider provider) {
    const currencies = {
      'RUB': 'Российский рубль (₽)',
      'USD': 'Доллар США (\$)',
      'EUR': 'Евро (€)',
      'UAH': 'Украинская гривна (₴)',
      'KZT': 'Казахстанский тенге (₸)',
    };

    return ListTile(
      leading: const Icon(Icons.attach_money),
      title: const Text('Валюта'),
      subtitle: Text(currencies[provider.currency] ?? provider.currency),
      onTap: () => _showSelectionDialog(
        context,
        'Выберите валюту',
        currencies,
        provider.currency,
        provider.setCurrency,
      ),
    );
  }

  /// Настройка единицы расстояния
  Widget _buildDistanceUnitTile(BuildContext context, SettingsProvider provider) {
    const units = {
      'km': 'Километры',
      'miles': 'Мили',
    };

    return ListTile(
      leading: const Icon(Icons.straighten),
      title: const Text('Единица расстояния'),
      subtitle: Text(units[provider.distanceUnit] ?? provider.distanceUnit),
      onTap: () => _showSelectionDialog(
        context,
        'Выберите единицу расстояния',
        units,
        provider.distanceUnit,
        provider.setDistanceUnit,
      ),
    );
  }

  /// Настройка единицы топлива
  Widget _buildFuelUnitTile(BuildContext context, SettingsProvider provider) {
    const units = {
      'liters': 'Литры',
      'gallons': 'Галлоны',
    };

    return ListTile(
      leading: const Icon(Icons.local_gas_station),
      title: const Text('Единица объема топлива'),
      subtitle: Text(units[provider.fuelUnit] ?? provider.fuelUnit),
      onTap: () => _showSelectionDialog(
        context,
        'Выберите единицу объема',
        units,
        provider.fuelUnit,
        provider.setFuelUnit,
      ),
    );
  }

  /// Настройка языка
  Widget _buildLanguageTile(BuildContext context, SettingsProvider provider) {
    const languages = {
      'ru': 'Русский',
      'en': 'English',
    };

    return ListTile(
      leading: const Icon(Icons.language),
      title: const Text('Язык'),
      subtitle: Text(languages[provider.language] ?? provider.language),
      onTap: () => _showSelectionDialog(
        context,
        'Выберите язык',
        languages,
        provider.language,
        provider.setLanguage,
      ),
    );
  }

  /// Настройка темной темы
  Widget _buildDarkThemeTile(BuildContext context, SettingsProvider provider) {
    final themeOptions = {
      'system': 'Как в системе',
      'light': 'Светлая',
      'dark': 'Темная',
    };

    String getCurrentThemeValue() {
      if (provider.isDarkTheme && provider.settings.themeMode != 'system') {
        return 'dark';
      } else if (!provider.isDarkTheme && provider.settings.themeMode != 'system') {
        return 'light';
      } else {
        return 'system';
      }
    }

    return ListTile(
      leading: const Icon(Icons.dark_mode),
      title: const Text('Тема оформления'),
      subtitle: Text(themeOptions[getCurrentThemeValue()] ?? 'Как в системе'),
      onTap: () => _showThemeSelectionDialog(
        context,
        'Тема оформления',
        themeOptions,
        getCurrentThemeValue(),
        provider,
      ),
    );
  }

  /// Диалог выбора темы
  void _showThemeSelectionDialog(
    BuildContext context,
    String title,
    Map<String, String> options,
    String currentValue,
    SettingsProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 300,
          child: DropdownSelector<String>(
            label: title,
            value: currentValue,
            items: options.entries.map((e) => MapEntry(e.key, e.value)).toList(),
            onChanged: (value) async {
              if (value != null) {
                Navigator.of(context).pop();
                bool success;
                
                switch (value) {
                  case 'system':
                    success = await provider.setThemeMode('system');
                    break;
                  case 'light':
                    success = await provider.setThemeMode('light');
                    break;
                  case 'dark':
                    success = await provider.setThemeMode('dark');
                    break;
                  default:
                    success = false;
                }
                
                if (!success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Не удалось сохранить настройку'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            isExpanded: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  /// Настройка уведомлений
  Widget _buildNotificationsTile(BuildContext context, SettingsProvider provider) {
    return SwitchListTile(
      secondary: const Icon(Icons.notifications),
      title: const Text('Уведомления'),
      subtitle: const Text('Включить push-уведомления'),
      value: provider.notificationsEnabled,
      onChanged: provider.isSaving ? null : provider.setNotifications,
    );
  }

  /// Настройка напоминаний о ТО
  Widget _buildMaintenanceRemindersTile(BuildContext context, SettingsProvider provider) {
    return SwitchListTile(
      secondary: const Icon(Icons.build),
      title: const Text('Напоминания о ТО'),
      subtitle: const Text('Уведомления о необходимом техобслуживании'),
      value: provider.maintenanceReminders,
      onChanged: provider.notificationsEnabled && !provider.isSaving
          ? provider.setMaintenanceReminders
          : null,
    );
  }

  /// Настройка напоминаний о заправке
  Widget _buildFuelRemindersTile(BuildContext context, SettingsProvider provider) {
    return SwitchListTile(
      secondary: const Icon(Icons.local_gas_station),
      title: const Text('Напоминания о заправке'),
      subtitle: const Text('Уведомления о низком уровне топлива'),
      value: provider.settings.fuelReminders,
      onChanged: provider.notificationsEnabled && !provider.isSaving
          ? provider.setFuelReminders
          : null,
    );
  }

  /// Настройка дней до напоминания
  Widget _buildReminderDaysTile(BuildContext context, SettingsProvider provider) {
    return ListTile(
      leading: const Icon(Icons.schedule),
      title: const Text('Напоминать за'),
      subtitle: Text('${provider.settings.reminderDaysBefore} дней до срока'),
      onTap: () => _showNumberDialog(
        context,
        'Количество дней',
        'За сколько дней напоминать о необходимости ТО?',
        provider.settings.reminderDaysBefore,
        1,
        30,
        provider.setReminderDaysBefore,
      ),
    );
  }

  /// Настройка подтверждения удаления
  Widget _buildConfirmDeleteTile(BuildContext context, SettingsProvider provider) {
    return SwitchListTile(
      secondary: const Icon(Icons.delete_forever),
      title: const Text('Подтверждение удаления'),
      subtitle: const Text('Запрашивать подтверждение при удалении'),
      value: provider.confirmDeleteActions,
      onChanged: provider.isSaving ? null : provider.setConfirmDeleteActions,
    );
  }

  /// Настройка автоматического резервного копирования
  Widget _buildAutoBackupTile(BuildContext context, SettingsProvider provider) {
    return SwitchListTile(
      secondary: const Icon(Icons.backup),
      title: const Text('Автоматическое резервное копирование'),
      subtitle: const Text('Регулярно создавать резервные копии данных'),
      value: provider.settings.autoBackup,
      onChanged: (value) async {
        await provider.saveSettings(
          provider.settings.copyWith(autoBackup: value),
        );
      },
    );
  }

  /// Настройка частоты резервного копирования
  Widget _buildBackupFrequencyTile(BuildContext context, SettingsProvider provider) {
    // Опции частоты резервного копирования
    final frequencyOptions = {
      1: 'Ежедневно',
      7: 'Еженедельно',
      30: 'Ежемесячно',
    };

    return ListTile(
      leading: const Icon(Icons.schedule),
      title: const Text('Частота резервного копирования'),
      subtitle: Text(frequencyOptions[provider.settings.backupFrequency] ?? 
             'Каждые ${provider.settings.backupFrequency} дней'),
      onTap: () => _showFrequencySelectionDialog(
        context,
        'Частота резервного копирования',
        frequencyOptions,
        provider.settings.backupFrequency,
        provider,
      ),
    );
  }

  /// Диалог выбора частоты резервного копирования
  void _showFrequencySelectionDialog(
    BuildContext context,
    String title,
    Map<int, String> options,
    int currentValue,
    SettingsProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 300,
          child: DropdownSelector<int>(
            label: title,
            value: currentValue,
            items: options.entries.map((e) => MapEntry(e.key, e.value)).toList(),
            onChanged: (value) async {
              if (value != null) {
                Navigator.of(context).pop();
                final newSettings = provider.settings.copyWith(backupFrequency: value);
                final success = await provider.saveSettings(newSettings);
                if (!success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Не удалось сохранить настройку'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            isExpanded: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }
      onTap: () => _showNumberDialog(
        context,
        'Частота резервного копирования',
        'Как часто создавать резервные копии (в днях)?',
        provider.settings.backupFrequency,
        1,
        30,
        (value) async {
          final result = await provider.saveSettings(
            provider.settings.copyWith(backupFrequency: value),
          );
          return result;
        },
      ),
    );
  }

  /// О приложении
  Widget _buildAboutTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.info),
      title: const Text('О приложении'),
      subtitle: const Text('Информация о версии и разработчиках'),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const AboutScreen(),
          ),
        );
      },
    );
  }

  /// Диагностическая информация
  Widget _buildDiagnosticTile(BuildContext context, SettingsProvider provider) {
    return ListTile(
      leading: const Icon(Icons.bug_report),
      title: const Text('Диагностика'),
      subtitle: const Text('Техническая информация для отладки'),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: () => _showDiagnosticInfo(context, provider),
    );
  }

  /// Диалог выбора значения
  void _showSelectionDialog(
    BuildContext context,
    String title,
    Map<String, String> options,
    String currentValue,
    Future<bool> Function(String) onSelected,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 300,
          child: DropdownSelector<String>(
            label: title,
            value: currentValue,
            items: options.entries.map((e) => MapEntry(e.key, e.value)).toList(),
            onChanged: (value) async {
              if (value != null) {
                Navigator.of(context).pop();
                final success = await onSelected(value);
                if (!success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Не удалось сохранить настройку'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            isExpanded: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  /// Диалог ввода числа
  void _showNumberDialog(
    BuildContext context,
    String title,
    String hint,
    int currentValue,
    int min,
    int max,
    Future<bool> Function(int) onChanged,
  ) {
    final controller = TextEditingController(text: currentValue.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              final value = int.tryParse(controller.text);
              if (value != null && value >= min && value <= max) {
                Navigator.of(context).pop();
                final success = await onChanged(value);
                if (!success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Не удалось сохранить настройку'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Введите число от $min до $max'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  /// Показать диагностическую информацию
  void _showDiagnosticInfo(BuildContext context, SettingsProvider provider) async {
    final info = await provider.getDiagnosticInfo();
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Диагностическая информация'),
        content: SingleChildScrollView(
          child: Text(
            info.entries
                .map((e) => '${e.key}: ${e.value}')
                .join('\n'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  /// Обработка действий меню
  void _handleMenuAction(String action) async {
    final provider = context.read<SettingsProvider>();
    
    switch (action) {
      case 'export':
        final settings = await provider.exportSettings();
        if (settings != null && mounted) {
          // TODO: Реализовать сохранение в файл или поделиться
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Экспорт настроек будет реализован в следующих версиях'),
            ),
          );
        }
        break;
        
      case 'import':
        // TODO: Реализовать выбор файла и импорт
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Импорт настроек будет реализован в следующих версиях'),
          ),
        );
        break;
        
      case 'reset':
        _showResetConfirmation();
        break;
    }
  }

  /// Подтверждение сброса настроек
  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Сбросить настройки?'),
        content: const Text(
          'Вы уверены, что хотите сбросить все настройки к значениям по умолчанию?\n\n'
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
              final provider = context.read<SettingsProvider>();
              final success = await provider.resetToDefaults();
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success 
                          ? 'Настройки сброшены' 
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