import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/services/maintenance_reminder_service.dart';
import '../../../../shared/routes/app_routes.dart';
import '../../../../shared/constants/app_theme.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../dashboard/presentation/widgets/quick_stats_widget.dart';
import '../../../dashboard/presentation/widgets/maintenance_progress_widget.dart';
import '../../../dashboard/presentation/widgets/recent_activity_widget.dart';
import '../../../dashboard/presentation/widgets/maintenance_reminders_widget.dart';
import '../../../maintenance/presentation/pages/maintenance_list_screen.dart';
import '../../../maintenance/presentation/providers/maintenance_provider.dart';
import '../../../fuel/presentation/pages/fuel_list_screen.dart';
import '../../../fuel/presentation/providers/fuel_provider.dart';
import '../../../settings/presentation/widgets/settings_tab.dart';
import '../providers/vehicle_provider.dart';
import 'vehicle_list_screen.dart';

/// Константы для оптимизации производительности
class _Constants {
  static const double gridSpacing = 12.0;
  static const double cardElevation = 3.0;
  static const double iconContainerRadius = 12.0;
  static const double cardRadius = 16.0;
  static const Duration animationDuration = Duration(milliseconds: 200);
}

/// Главный экран приложения CarAppQ
/// 
/// Содержит bottom navigation и управляет переключением
/// между основными разделами приложения
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _tabAnimationController;
  late Animation<double> _tabFadeAnimation;

  // Список экранов для каждой вкладки
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    
    // Инициализация анимации для переходов между вкладками
    _tabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _tabFadeAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _tabAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _tabAnimationController.forward();
    
    _screens = [
      const DashboardTab(),
      const VehicleListScreen(),
      const MaintenanceTab(),
      const FuelTab(),
      const SettingsTab(),
    ];
  }

  /// Метод для программного переключения вкладок с анимацией
  void _onTabTapped(int index) {
    if (_currentIndex != index) {
      _tabAnimationController.reset();
      setState(() {
        _currentIndex = index;
      });
      _tabAnimationController.forward();
    }
  }

  void _navigateToTab(int index) {
    _onTabTapped(index);
  }

  @override
  void dispose() {
    _tabAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _tabFadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _tabFadeAnimation,
            child: IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Главная',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Автомобили',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build),
            label: 'Техобслуживание',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_gas_station),
            label: 'Заправки',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Настройки',
          ),
        ],
      ),
    );
  }
}

/// Вкладка "Главная" - Dashboard с общей информацией
class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutQuart,
    ));
    
    _animationController.forward();
  }

  /// Метод обновления данных
  Future<void> _refreshData() async {
    try {
      // Получаем провайдеры
      final vehicleProvider = Provider.of<VehicleProvider>(context, listen: false);
      final maintenanceProvider = Provider.of<MaintenanceProvider>(context, listen: false);
      final fuelProvider = Provider.of<FuelProvider>(context, listen: false);
      
      // Обновляем все данные параллельно
      await Future.wait([
        vehicleProvider.loadVehicles(),
        maintenanceProvider.refresh(),
        fuelProvider.loadFuelRecords(),
      ]);
      
      // Показываем сообщение об успешном обновлении
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Данные обновлены'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Обработка ошибок
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка обновления: $e'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Расчет активных напоминаний
  int _calculateActiveReminders(VehicleProvider vehicleProvider, MaintenanceProvider maintenanceProvider) {
    // Пока возвращаем простое количество автомобилей
    // В будущем можно добавить MaintenanceReminderService
    final vehicleCount = vehicleProvider.vehicleCount;
    
    if (vehicleCount == 0) return 0;
    
    // Простая логика: каждый автомобиль может иметь 1-2 напоминания
    return (vehicleCount * 1.5).round();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints) {
        return AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Scaffold(
                  appBar: CustomAppBar(
                    title: 'CarAppQ',
                    backgroundColor: AppTheme.homeColor,
                    actions: [
                      IconButton(
                        icon: Icon(
                          Icons.notifications_outlined,
                          size: ResponsiveUtils.getIconSize(context, 24),
                        ),
                        onPressed: () {
                          // TODO: Показать уведомления
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Уведомления будут реализованы в следующих версиях'),
                            ),
                          );
                        },
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          switch (value) {
                            case 'vehicles':
                              // Navigate to vehicles tab using Navigator
                              Navigator.of(context).pop();
                              Navigator.of(context).pushNamed('/vehicles');
                              break;
                            case 'maintenance':
                              // Navigate to maintenance tab using Navigator
                              Navigator.of(context).pop();
                              Navigator.of(context).pushNamed('/maintenance');
                              break;
                            case 'fuel':
                              // Navigate to fuel tab using Navigator
                              Navigator.of(context).pop();
                              Navigator.of(context).pushNamed('/fuel');
                              break;
                            case 'settings':
                              // Navigate to settings tab using Navigator
                              Navigator.of(context).pop();
                              Navigator.of(context).pushNamed('/settings');
                              break;
                            case 'analytics':
                              Navigator.of(context).pop();
                              Navigator.of(context).pushNamed('/analytics');
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'vehicles',
                            child: ListTile(
                              leading: Icon(Icons.directions_car, color: AppTheme.vehiclesColor),
                              title: Text('Автомобили'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'maintenance',
                            child: ListTile(
                              leading: Icon(Icons.build, color: AppTheme.maintenanceColor),
                              title: Text('Техобслуживание'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'fuel',
                            child: ListTile(
                              leading: Icon(Icons.local_gas_station, color: AppTheme.fuelColor),
                              title: Text('Заправки'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'analytics',
                            child: ListTile(
                              leading: Icon(Icons.analytics, color: AppTheme.infoColor),
                              title: Text('Аналитика'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const PopupMenuDivider(),
                          const PopupMenuItem(
                            value: 'settings',
                            child: ListTile(
                              leading: Icon(Icons.settings, color: AppTheme.settingsColor),
                              title: Text('Настройки'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                        icon: const Icon(Icons.apps),
                        tooltip: 'Быстрый доступ',
                      ),
                    ],
                  ),
                  body: RefreshIndicator(
                    onRefresh: _refreshData,
                    color: AppTheme.homeColor,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: ResponsiveUtils.getAdaptivePadding(context),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: ResponsiveUtils.getContentWidth(context),
                          minHeight: MediaQuery.of(context).size.height - 
                              ResponsiveUtils.getAppBarHeight(context) - 
                              MediaQuery.of(context).padding.top,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Приветствие
                            _buildAnimatedWelcomeCard(context, constraints),

                            SizedBox(height: constraints.isTablet || constraints.isDesktop ? 24 : 16),

                            // Быстрая статистика
                            const QuickStatsWidget(),

                            // Прогресс техобслуживания
                            const MaintenanceProgressWidget(),

                            // Последняя активность
                            const RecentActivityWidget(),

                            // Напоминания о техобслуживании
                            const MaintenanceRemindersWidget(),

                            SizedBox(height: constraints.isTablet || constraints.isDesktop ? 24 : 16),

                            // Быстрые действия
                            _buildAnimatedQuickActionsSection(context, constraints),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Построение анимированной приветственной карточки
  Widget _buildAnimatedWelcomeCard(BuildContext context, ResponsiveConstraints constraints) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(
            opacity: value,
            child: _buildWelcomeCard(context, constraints),
          ),
        );
      },
    );
  }

  /// Построение анимированной секции статистики
  Widget _buildAnimatedStatsSection(BuildContext context, ResponsiveConstraints constraints, 
      VehicleProvider vehicleProvider, MaintenanceProvider maintenanceProvider, FuelProvider fuelProvider) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: _buildStatsSection(context, constraints, vehicleProvider, maintenanceProvider, fuelProvider),
          ),
        );
      },
    );
  }

  /// Построение анимированной секции быстрых действий
  Widget _buildAnimatedQuickActionsSection(BuildContext context, ResponsiveConstraints constraints) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1000),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: _buildQuickActionsSection(context, constraints),
          ),
        );
      },
    );
  }

  /// Построение приветственной карточки
  Widget _buildWelcomeCard(BuildContext context, ResponsiveConstraints constraints) {
    final cardRadius = ResponsiveUtils.getBorderRadius(context, 20);
    final iconSize = ResponsiveUtils.getIconSize(context, 36);
    final containerSize = ResponsiveUtils.getIconSize(context, 64);
    
    return Card(
      elevation: constraints.isDesktop ? 6 : 4,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.getCardGradient(AppTheme.homeColor),
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        padding: ResponsiveUtils.getAdaptivePadding(context,
          mobileH: 20, mobileV: 20,
          tabletH: 24, tabletV: 24,
          desktopH: 32, desktopV: 32,
        ),
        child: Row(
          children: [
            Container(
              width: containerSize,
              height: containerSize,
              decoration: BoxDecoration(
                color: AppTheme.homeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(containerSize / 2),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.homeColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.directions_car_rounded,
                size: iconSize,
                color: AppTheme.homeColor,
              ),
            ),
            SizedBox(width: constraints.isDesktop ? 24 : 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Добро пожаловать!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimaryColor,
                      fontSize: ResponsiveUtils.getAdaptiveFontSize(context, 20),
                    ),
                  ),
                  SizedBox(height: constraints.isDesktop ? 12 : 8),
                  Text(
                    'Управляйте своими автомобилями эффективно',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondaryColor,
                      fontSize: ResponsiveUtils.getAdaptiveFontSize(context, 16),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Построение секции статистики с реальными данными
  Widget _buildStatsSection(BuildContext context, ResponsiveConstraints constraints, 
      VehicleProvider vehicleProvider, MaintenanceProvider maintenanceProvider, FuelProvider fuelProvider) {
    
    // Получаем реальные данные
    final vehicleCount = vehicleProvider.vehicleCount;
    final maintenanceCount = maintenanceProvider.recordCount;
    final fuelRecordCount = fuelProvider.recordCount;
    
    // Вычисляем количество напоминаний
    final remindersCount = _calculateActiveReminders(vehicleProvider, maintenanceProvider);
    
    final statCards = [
      _buildStatCard(
        context,
        'Автомобили',
        '$vehicleCount',
        Icons.directions_car_rounded,
        AppTheme.vehiclesColor,
        constraints,
        onTap: () {
          // Переход на вкладку автомобилей
          if (context.findAncestorStateOfType<_HomeScreenState>() != null) {
            final homeState = context.findAncestorStateOfType<_HomeScreenState>()!;
            homeState._onTabTapped(1);
          }
        },
      ),
      _buildStatCard(
        context,
        'Напоминания',
        '$remindersCount',
        Icons.notifications_active_rounded,
        AppTheme.warningColor,
        constraints,
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Раздел напоминаний будет реализован позже'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      ),
      _buildStatCard(
        context,
        'Обслуживание',
        '$maintenanceCount',
        Icons.build_rounded,
        AppTheme.maintenanceColor,
        constraints,
        onTap: () {
          // Переход на вкладку обслуживания
          if (context.findAncestorStateOfType<_HomeScreenState>() != null) {
            final homeState = context.findAncestorStateOfType<_HomeScreenState>()!;
            homeState._onTabTapped(2);
          }
        },
      ),
      _buildStatCard(
        context,
        'Заправки',
        '$fuelRecordCount',
        Icons.local_gas_station_rounded,
        AppTheme.fuelColor,
        constraints,
        onTap: () {
          // Переход на вкладку заправок
          if (context.findAncestorStateOfType<_HomeScreenState>() != null) {
            final homeState = context.findAncestorStateOfType<_HomeScreenState>()!;
            homeState._onTabTapped(3);
          }
        },
      ),
    ];

    // Используем тот же подход, что и для быстрых действий
    if (constraints.isHighResolution) {
      // Для высокого разрешения используем адаптивный макет
      if (constraints.isLandscape) {
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.0,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: statCards,
        );
      } else {
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: statCards,
        );
      }
    }

    if (constraints.isLandscape && constraints.isMobile) {
      // В альбомной ориентации на мобильном - 4 колонки
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.9,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: statCards.length,
        itemBuilder: (context, index) => statCards[index],
      );
    } else if (constraints.isTablet || constraints.isDesktop) {
      // На планшете и десктопе - 4 колонки в одну строку
      return Row(
        children: statCards
            .map((card) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: card,
                  ),
                ))
            .toList(),
      );
    } else {
      // На мобильном в портрете - 2x2 сетка
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.0,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: statCards.length,
        itemBuilder: (context, index) => statCards[index],
      );
    }
  }

  /// Построение секции быстрых действий
  Widget _buildQuickActionsSection(BuildContext context, ResponsiveConstraints constraints) {
    final actions = [
      _QuickAction(
        title: 'Добавить автомобиль',
        icon: Icons.add,
        color: AppTheme.vehiclesColor,
        onTap: () => AppRoutes.navigateToAddVehicle(context),
      ),
      _QuickAction(
        title: 'Сравнение',
        icon: Icons.compare,
        color: AppTheme.infoColor,
        onTap: () => _navigateToComparison(),
      ),
      _QuickAction(
        title: 'Аналитика',
        icon: Icons.analytics,
        color: AppTheme.infoColor,
        onTap: () => Navigator.of(context).pushNamed('/analytics'),
      ),
      _QuickAction(
        title: 'Настройки',
        icon: Icons.settings,
        color: AppTheme.settingsColor,
        onTap: () => _navigateToSettings(),
      ),
    ];

    return Card(
      elevation: constraints.isDesktop ? 4 : 3,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ResponsiveUtils.getBorderRadius(context, 16)),
      ),
      child: Padding(
        padding: ResponsiveUtils.getAdaptivePadding(context,
          mobileH: 16, mobileV: 16,
          tabletH: 20, tabletV: 20,
          desktopH: 24, desktopV: 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flash_on,
                  color: AppTheme.infoColor,
                  size: ResponsiveUtils.getIconSize(context, 20),
                ),
                SizedBox(width: 8),
                Text(
                  'Быстрые действия',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimaryColor,
                  ),
                ),
                Spacer(),
                TextButton(
                  onPressed: () => _showAllQuickActions(context),
                  child: Text(
                    'Все действия',
                    style: TextStyle(
                      color: AppTheme.infoColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: constraints.isDesktop ? 20 : 16),
            ResponsiveUtils.buildResponsiveGrid(
              context: context,
              children: actions.map((action) => _buildQuickActionCard(
                context,
                action.title,
                action.icon,
                action.color,
                action.onTap,
                constraints,
              )).toList(),
              childAspectRatio: 1.2,
              mainAxisSpacing: constraints.isDesktop ? 20 : 16,
              crossAxisSpacing: constraints.isDesktop ? 20 : 16,
            ),
          ],
        ),
      ),
    );
  }

  /// Навигация к сравнению автомобилей
  void _navigateToComparison() {
    final provider = context.read<VehicleProvider>();
    if (provider.vehicleCount < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Нужно минимум 2 автомобиля для сравнения'),
        ),
      );
      return;
    }

    // TODO: Implement comparison dialog
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Сравнение автомобилей будет добавлено в следующих версиях'),
      ),
    );
  }

  /// Навигация к настройкам
  void _navigateToSettings() {
    Navigator.of(context).pushNamed('/settings');
  }

  /// Показать все быстрые действия
  void _showAllQuickActions(BuildContext context) {
    final actions = [
      _QuickAction(
        title: 'Добавить автомобиль',
        icon: Icons.directions_car,
        color: AppTheme.vehiclesColor,
        onTap: () => AppRoutes.navigateToAddVehicle(context),
      ),
      _QuickAction(
        title: 'Сравнение автомобилей',
        icon: Icons.compare,
        color: AppTheme.infoColor,
        onTap: () => _navigateToComparison(),
      ),
      _QuickAction(
        title: 'Аналитика',
        icon: Icons.analytics,
        color: AppTheme.infoColor,
        onTap: () => Navigator.of(context).pushNamed('/analytics'),
      ),
      _QuickAction(
        title: 'Экспорт данных',
        icon: Icons.download,
        color: AppTheme.successColor,
        onTap: () => _exportAllData(),
      ),
      _QuickAction(
        title: 'Импорт данных',
        icon: Icons.upload,
        color: AppTheme.secondaryColor,
        onTap: () => _importData(),
      ),
      _QuickAction(
        title: 'Настройки',
        icon: Icons.settings,
        color: AppTheme.settingsColor,
        onTap: () => _navigateToSettings(),
      ),
      _QuickAction(
        title: 'О приложении',
        icon: Icons.info,
        color: AppTheme.infoColor,
        onTap: () => Navigator.of(context).pushNamed('/about'),
      ),
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.apps,
                  color: AppTheme.infoColor,
                  size: 24,
                ),
                SizedBox(width: 12),
                Text(
                  'Все действия',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: actions.map((action) => SizedBox(
                width: (MediaQuery.of(context).size.width - 64) / 2,
                child: _buildQuickActionCard(
                  context,
                  action.title,
                  action.icon,
                  action.color,
                  action.onTap,
                  const ResponsiveConstraints(
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    isMobile: true,
                    isTablet: false,
                    isDesktop: false,
                    isLandscape: false,
                    isPortrait: true,
                    isHighResolution: false,
                  ),
                ),
              )).toList(),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Экспорт всех данных
  void _exportAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Экспорт данных'),
        content: const Text('Выберите формат для экспорта всех данных:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement export functionality
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Экспорт в PDF будет добавлен в следующих версиях'),
                ),
              );
            },
            child: const Text('PDF'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement export functionality
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Экспорт в CSV будет добавлен в следующих версиях'),
                ),
              );
            },
            child: const Text('CSV'),
          ),
        ],
      ),
    );
  }

  /// Импорт данных
  void _importData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Функция импорта будет добавлена в следующих версиях'),
      ),
    );
  }

  /// Построение сетки быстрых действий
  Widget _buildQuickActionsGrid(BuildContext context, ResponsiveConstraints constraints) {
    final actions = [
      _QuickAction(
        title: 'Добавить автомобиль',
        icon: Icons.add_circle_rounded,
        color: AppTheme.vehiclesColor,
        onTap: () => AppRoutes.navigateToAddVehicle(context),
      ),
      _QuickAction(
        title: 'Записать обслуживание',
        icon: Icons.build_circle_rounded,
        color: AppTheme.maintenanceColor,
        onTap: () => AppRoutes.navigateToAddMaintenance(context),
      ),
      _QuickAction(
        title: 'Добавить заправку',
        icon: Icons.local_gas_station_rounded,
        color: AppTheme.fuelColor,
        onTap: () => AppRoutes.navigateToAddFuel(context),
      ),
      _QuickAction(
        title: 'Посмотреть аналитику',
        icon: Icons.analytics_rounded,
        color: AppTheme.infoColor,
        onTap: () => AppRoutes.navigateToAnalytics(context),
      ),
    ];

    if (constraints.isHighResolution) {
      // Для высокого разрешения используем адаптивный макет
      if (constraints.isLandscape) {
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: actions.map((action) => _buildQuickActionCard(
            context,
            action.title,
            action.icon,
            action.color,
            action.onTap,
            constraints,
          )).toList(),
        );
      } else {
        return Column(
          children: actions.map((action) => 
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                width: double.infinity,
                child: _buildQuickActionCard(
                  context,
                  action.title,
                  action.icon,
                  action.color,
                  action.onTap,
                  constraints,
                ),
              ),
            )
          ).toList(),
        );
      }
    }

    if (constraints.isLandscape && constraints.isMobile) {
      // В альбомной ориентации на мобильном - 4 колонки
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.9,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: actions.length,
        itemBuilder: (context, index) => _buildQuickActionCard(
          context,
          actions[index].title,
          actions[index].icon,
          actions[index].color,
          actions[index].onTap,
          constraints,
        ),
      );
    } else if (constraints.isTablet || constraints.isDesktop) {
      // На планшете и десктопе - 4 колонки в одну строку
      return Row(
        children: actions
            .map((action) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _buildQuickActionCard(
                      context,
                      action.title,
                      action.icon,
                      action.color,
                      action.onTap,
                      constraints,
                    ),
                  ),
                ))
            .toList(),
      );
    } else {
      // На мобильном в портрете - 2x2 сетка
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: actions.length,
        itemBuilder: (context, index) => _buildQuickActionCard(
          context,
          actions[index].title,
          actions[index].icon,
          actions[index].color,
          actions[index].onTap,
          constraints,
        ),
      );
    }
  }

  /// Построение статистической карточки (оптимизированно)
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    ResponsiveConstraints constraints, {
    VoidCallback? onTap,
  }) {
    final iconSize = ResponsiveUtils.getIconSize(context, 28);
    final padding = constraints.isHighResolution 
        ? 20.0
        : constraints.isDesktop 
            ? 18.0 
            : 16.0;
    
    return Card(
      elevation: _Constants.cardElevation,
      shadowColor: color.withValues(alpha: 0.2),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(_Constants.cardRadius)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(_Constants.cardRadius)),
        splashColor: color.withValues(alpha: 0.1),
        highlightColor: color.withValues(alpha: 0.05),
        child: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.getCardGradient(color),
            borderRadius: const BorderRadius.all(Radius.circular(_Constants.cardRadius)),
          ),
          padding: EdgeInsets.all(padding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(constraints.isDesktop ? 14 : 12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: const BorderRadius.all(Radius.circular(_Constants.iconContainerRadius)),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: iconSize,
                  color: color,
                ),
              ),
              SizedBox(height: constraints.isDesktop ? 14 : 10),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: ResponsiveUtils.getAdaptiveFontSize(context, 22),
                ),
              ),
              SizedBox(height: constraints.isDesktop ? 6 : 4),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: ResponsiveUtils.getAdaptiveFontSize(context, 13),
                  color: AppTheme.textPrimaryColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Построение карточки быстрого действия
  Widget _buildQuickActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
    ResponsiveConstraints constraints,
  ) {
    final cardRadius = ResponsiveUtils.getBorderRadius(context, 16);
    final iconSize = ResponsiveUtils.getIconSize(context, 28);
    final padding = constraints.isHighResolution 
        ? 20.0
        : constraints.isDesktop 
            ? 18.0 
            : 16.0;
    
    return Card(
      elevation: constraints.isDesktop ? 4 : 3,
      shadowColor: color.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(cardRadius),
        splashColor: color.withValues(alpha: 0.1),
        highlightColor: color.withValues(alpha: 0.05),
        child: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.getCardGradient(color),
            borderRadius: BorderRadius.circular(cardRadius),
          ),
          padding: EdgeInsets.all(padding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(constraints.isDesktop ? 16 : 14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: iconSize,
                  color: color,
                ),
              ),
              SizedBox(height: constraints.isDesktop ? 16 : 12),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: ResponsiveUtils.getAdaptiveFontSize(context, 13),
                  color: AppTheme.textPrimaryColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Класс для описания быстрого действия
class _QuickAction {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  
  const _QuickAction({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

/// Вкладка техобслуживания
class MaintenanceTab extends StatelessWidget {
  const MaintenanceTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaintenanceListScreen();
  }
}

class FuelTab extends StatelessWidget {
  const FuelTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const FuelListScreen();
  }
}
