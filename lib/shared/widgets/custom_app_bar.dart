import 'package:flutter/material.dart';
import 'package:carappq/shared/constants/app_theme.dart';
import 'package:carappq/shared/utils/responsive_utils.dart';

/// Унифицированный AppBar для всего приложения
/// 
/// Обеспечивает единообразный внешний вид и поведение
/// во всех разделах приложения
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final bool centerTitle;
  final Widget? leading;
  final bool showBackButton;
  final VoidCallback? onBack;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.backgroundColor,
    this.centerTitle = true,
    this.leading,
    this.showBackButton = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppTheme.primaryColor,
      foregroundColor: Colors.white,
      title: Text(title),
      centerTitle: centerTitle,
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      toolbarHeight: ResponsiveUtils.getAppBarHeight(context),
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack ?? () => Navigator.of(context).pop(),
            )
          : leading,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 3);
}