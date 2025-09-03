import 'package:flutter/material.dart';

class SearchableDropdown<T> extends StatefulWidget {
  final List<T> items;
  final T? value;
  final String? hint;
  final String? label;
  final Widget? prefixIcon;
  final ValueChanged<T?> onChanged;
  final String Function(T) itemToString;
  final String? Function(T?)? validator;
  final bool isExpanded;

  const SearchableDropdown({
    super.key,
    required this.items,
    this.value,
    this.hint,
    this.label,
    this.prefixIcon,
    required this.onChanged,
    required this.itemToString,
    this.validator,
    this.isExpanded = true,
  });

  @override
  State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T> extends State<SearchableDropdown<T>> {
  final TextEditingController _searchController = TextEditingController();
  late List<T> _filteredItems;

  @override
  void initState() {
    super.initState();
    _filteredItems = List.from(widget.items);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      _filteredItems = widget.items
          .where((item) =>
              widget.itemToString(item).toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _onChanged(T? value) {
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.items.isNotEmpty;
    
    return FormField<T?>(
      builder: (FormFieldState<T?> state) {
        return InputDecorator(
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            prefixIcon: widget.prefixIcon,
            border: const OutlineInputBorder(),
            contentPadding: EdgeInsets.zero,
            enabled: isEnabled,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: isEnabled ? () => _showSearchDialog(context) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.value != null
                              ? widget.itemToString(widget.value!)
                              : widget.hint ?? '',
                          style: widget.value != null
                              ? Theme.of(context).textTheme.bodyMedium
                              : Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: isEnabled 
                                        ? Theme.of(context).hintColor
                                        : Theme.of(context).disabledColor,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down,
                        color: isEnabled ? null : Theme.of(context).disabledColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSearchDialog(BuildContext context) {
    _searchController.clear();
    _filteredItems = List.from(widget.items);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(widget.label ?? ''),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Поиск...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _filterItems(value);
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            return ListTile(
                              title: Text(widget.itemToString(item)),
                              onTap: () {
                                _onChanged(item);
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Отмена'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}