import 'package:flutter/material.dart';

/// Утилиты для создания адаптивного дизайна
/// 
/// Обеспечивает корректное отображение на различных размерах экранов
/// и ориентациях устройств
class ResponsiveUtils {
  // Предотвращение создания экземпляров
  ResponsiveUtils._();

  // === BREAKPOINTS ===
  
  /// Breakpoints для различных размеров экранов
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
  
  /// Специальный breakpoint для высоких узких экранов (например, эмуляторы)
  static const double highResolutionBreakpoint = 1000;
  
  /// Минимальная ширина для двухколоночного макета
  static const double twoColumnMinWidth = 700;
  
  /// Минимальная ширина для трехколоночного макета
  static const double threeColumnMinWidth = 1000;

  // === ПРОВЕРКИ ТИПОВ УСТРОЙСТВ ===
  
  /// Проверка, является ли устройство мобильным
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }
  
  /// Проверка, является ли устройство планшетом
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < desktopBreakpoint;
  }
  
  /// Проверка, является ли устройство десктопом
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }
  
  /// Проверка, является ли экран высокого разрешения (например, эмуляторы)
  static bool isHighResolution(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final aspectRatio = height / width;
    
    // Высокое разрешение: ширина > 1000px и соотношение сторон > 2.5
    return width >= highResolutionBreakpoint && aspectRatio > 2.5;
  }
  
  /// Проверка ориентации экрана
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }
  
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  // === АДАПТИВНЫЕ РАЗМЕРЫ ===
  
  /// Получить количество колонок для сетки в зависимости от размера экрана
  static int getGridCrossAxisCount(BuildContext context, {
    int mobileColumns = 1,
    int tabletColumns = 2,
    int desktopColumns = 3,
  }) {
    if (isHighResolution(context)) {
      // Для высокого разрешения используем меньше колонок для лучшей читаемости
      return isLandscape(context) ? tabletColumns : mobileColumns;
    } else if (isDesktop(context)) {
      return desktopColumns;
    } else if (isTablet(context)) {
      return tabletColumns;
    }
    return mobileColumns;
  }
  
  /// Получить количество колонок с учетом ориентации
  static int getOrientationAwareCrossAxisCount(BuildContext context, {
    int portraitColumns = 1,
    int landscapeColumns = 2,
  }) {
    if (isLandscape(context)) {
      return landscapeColumns;
    }
    return portraitColumns;
  }
  
  /// Получить адаптивную ширину для контента
  static double getContentWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (isHighResolution(context)) {
      // Для высокого разрешения ограничиваем максимальную ширину
      return (screenWidth * 0.95).clamp(300.0, 800.0);
    } else if (isDesktop(context)) {
      return screenWidth * 0.8; // 80% ширины на десктопе
    } else if (isTablet(context)) {
      return screenWidth * 0.9; // 90% ширины на планшете
    }
    return screenWidth; // 100% ширины на мобильном
  }
  
  /// Получить адаптивные отступы
  static EdgeInsets getAdaptivePadding(BuildContext context, {
    double mobileH = 16,
    double mobileV = 8,
    double tabletH = 24,
    double tabletV = 12,
    double desktopH = 32,
    double desktopV = 16,
  }) {
    if (isHighResolution(context)) {
      // Для высокого разрешения используем увеличенные отступы
      return EdgeInsets.symmetric(horizontal: desktopH * 1.5, vertical: desktopV);
    } else if (isDesktop(context)) {
      return EdgeInsets.symmetric(horizontal: desktopH, vertical: desktopV);
    } else if (isTablet(context)) {
      return EdgeInsets.symmetric(horizontal: tabletH, vertical: tabletV);
    }
    return EdgeInsets.symmetric(horizontal: mobileH, vertical: mobileV);
  }
  
  /// Получить адаптивный размер шрифта
  static double getAdaptiveFontSize(BuildContext context, double baseSize) {
    if (isHighResolution(context)) {
      // Для высокого разрешения увеличиваем размер шрифта для лучшей читаемости
      return baseSize * 1.3;
    } else if (isDesktop(context)) {
      return baseSize * 1.2;
    } else if (isTablet(context)) {
      return baseSize * 1.1;
    }
    return baseSize;
  }
  
  /// Получить адаптивную высоту для компонентов
  static double getAdaptiveHeight(BuildContext context, double baseHeight) {
    if (isTablet(context) || isDesktop(context)) {
      return baseHeight * 1.2;
    }
    return baseHeight;
  }

  // === МАКЕТЫ ===
  
  /// Определить, нужно ли использовать двухколоночный макет
  static bool shouldUseTwoColumnLayout(BuildContext context) {
    return MediaQuery.of(context).size.width >= twoColumnMinWidth;
  }
  
  /// Определить, нужно ли использовать трехколоночный макет
  static bool shouldUseThreeColumnLayout(BuildContext context) {
    return MediaQuery.of(context).size.width >= threeColumnMinWidth;
  }
  
  /// Получить подходящий макет для статистических карточек
  static Widget buildResponsiveStatsLayout({
    required BuildContext context,
    required List<Widget> children,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (isHighResolution(context)) {
      // Для высокого разрешения используем 2x2 сетку в альбомной, 1 колонку в портретной
      if (isLandscape(context)) {
        return Column(
          children: [
            Row(
              children: children.take(2).map((child) => Expanded(child: child)).toList(),
            ),
            if (children.length > 2)
              const SizedBox(height: 16),
            if (children.length > 2)
              Row(
                children: children.skip(2).map((child) => Expanded(child: child)).toList(),
              ),
          ],
        );
      } else {
        return Column(
          children: children.map((child) => 
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: child,
            )
          ).toList(),
        );
      }
    } else if (screenWidth >= threeColumnMinWidth) {
      // Трехколоночный макет для больших экранов
      return Row(
        children: children.map((child) => Expanded(child: child)).toList(),
      );
    } else if (screenWidth >= twoColumnMinWidth) {
      // Двухколоночный макет для средних экранов
      return Column(
        children: [
          Row(
            children: children.take(2).map((child) => Expanded(child: child)).toList(),
          ),
          if (children.length > 2)
            const SizedBox(height: 12),
          if (children.length > 2)
            Row(
              children: children.skip(2).map((child) => Expanded(child: child)).toList(),
            ),
        ],
      );
    } else {
      // Одноколоночный макет для маленьких экранов
      return Column(
        children: children,
      );
    }
  }
  
  /// Получить адаптивную сетку
  static Widget buildResponsiveGrid({
    required BuildContext context,
    required List<Widget> children,
    double childAspectRatio = 1.0,
    double mainAxisSpacing = 16,
    double crossAxisSpacing = 16,
  }) {
    final crossAxisCount = getGridCrossAxisCount(context);
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        mainAxisSpacing: mainAxisSpacing,
        crossAxisSpacing: crossAxisSpacing,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }

  // === СПЕЦИФИЧНЫЕ УТИЛИТЫ ===
  
  /// Получить высоту AppBar с учетом размера экрана
  static double getAppBarHeight(BuildContext context) {
    if (isHighResolution(context)) {
      return kToolbarHeight + 12; // Увеличенная высота для высокого разрешения
    } else if (isTablet(context) || isDesktop(context)) {
      return kToolbarHeight + 8; // Увеличенная высота для больших экранов
    }
    return kToolbarHeight;
  }
  
  /// Получить размер иконок с учетом экрана
  static double getIconSize(BuildContext context, double baseSize) {
    if (isTablet(context)) {
      return baseSize * 1.2;
    } else if (isDesktop(context)) {
      return baseSize * 1.4;
    }
    return baseSize;
  }
  
  /// Получить радиус скругления с учетом размера экрана
  static double getBorderRadius(BuildContext context, double baseRadius) {
    if (isTablet(context) || isDesktop(context)) {
      return baseRadius * 1.2;
    }
    return baseRadius;
  }
  
  /// Проверить, нужно ли показывать боковую панель
  static bool shouldShowSidePanel(BuildContext context) {
    return isTablet(context) || isDesktop(context);
  }
  
  /// Получить максимальную ширину диалогов
  static double getDialogMaxWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (isDesktop(context)) {
      return screenWidth * 0.4;
    } else if (isTablet(context)) {
      return screenWidth * 0.6;
    }
    return screenWidth * 0.9;
  }
}

/// Виджет-обертка для создания адаптивного контента
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ResponsiveConstraints constraints) builder;
  
  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final responsiveConstraints = ResponsiveConstraints(
          maxWidth: constraints.maxWidth,
          maxHeight: constraints.maxHeight,
          isMobile: ResponsiveUtils.isMobile(context),
          isTablet: ResponsiveUtils.isTablet(context),
          isDesktop: ResponsiveUtils.isDesktop(context),
          isHighResolution: ResponsiveUtils.isHighResolution(context),
          isLandscape: ResponsiveUtils.isLandscape(context),
          isPortrait: ResponsiveUtils.isPortrait(context),
        );
        
        return builder(context, responsiveConstraints);
      },
    );
  }
}

/// Класс для передачи информации о размерах экрана
class ResponsiveConstraints {
  final double maxWidth;
  final double maxHeight;
  final bool isMobile;
  final bool isTablet;
  final bool isDesktop;
  final bool isHighResolution;
  final bool isLandscape;
  final bool isPortrait;
  
  const ResponsiveConstraints({
    required this.maxWidth,
    required this.maxHeight,
    required this.isMobile,
    required this.isTablet,
    required this.isDesktop,
    required this.isHighResolution,
    required this.isLandscape,
    required this.isPortrait,
  });
}