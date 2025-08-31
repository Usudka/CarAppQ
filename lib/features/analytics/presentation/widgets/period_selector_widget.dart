import 'package:flutter/material.dart';

import '../../../../shared/constants/app_theme.dart';
import '../../data/models/analytics_data.dart';

/// Виджет селектора периода для аналитики
/// 
/// Позволяет пользователю выбирать период для анализа данных
class PeriodSelectorWidget extends StatelessWidget {
  final AnalyticsPeriod selectedPeriod;
  final Function(AnalyticsPeriod) onPeriodChanged;
  
  const PeriodSelectorWidget({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.date_range,
                color: AppTheme.infoColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Период анализа',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Горизонтальный список периодов
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AnalyticsPeriod.values
                  .map((period) => _buildPeriodChip(context, period))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Создание чипа для периода
  Widget _buildPeriodChip(BuildContext context, AnalyticsPeriod period) {
    final isSelected = period == selectedPeriod;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(period.displayName),
        selected: isSelected,
        onSelected: (_) => onPeriodChanged(period),
        backgroundColor: isSelected ? null : Colors.grey[100],
        selectedColor: AppTheme.infoColor.withOpacity(0.2),
        checkmarkColor: AppTheme.infoColor,
        labelStyle: TextStyle(
          color: isSelected ? AppTheme.infoColor : Colors.grey[700],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: isSelected ? AppTheme.infoColor : Colors.grey[300]!,
          width: 1,
        ),
        elevation: isSelected ? 2 : 0,
        shadowColor: AppTheme.infoColor.withOpacity(0.3),
      ),
    );
  }
}