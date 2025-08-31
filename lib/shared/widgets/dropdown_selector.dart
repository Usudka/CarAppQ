import 'package:flutter/material.dart';

/// Универсальный виджет всплывающего списка
class DropdownSelector<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<MapEntry<T, String>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final bool isExpanded;
  final IconData? icon;

  const DropdownSelector({
    super.key,
    required this.label,
    this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.isExpanded = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: icon != null ? Icon(icon) : null,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item.key,
              child: Text(item.value),
            );
          }).toList(),
          onChanged: onChanged,
          hint: hint != null ? Text(hint!) : null,
          isExpanded: isExpanded,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}