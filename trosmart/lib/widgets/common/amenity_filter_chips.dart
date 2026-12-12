import 'package:flutter/material.dart';
import '../../models/admin/tien_ich_model.dart';
import '../../shared/app_theme.dart';

/// Displays selectable amenity FilterChips styled consistently with TroSmart's light purple palette.
class AmenityFilterChips extends StatelessWidget {
  final List<TienIchModel> items;
  final Set<int> selectedIds;
  final void Function(int maTienIch, bool selected) onSelected;
  final String emptyText;

  const AmenityFilterChips({
    super.key,
    required this.items,
    required this.selectedIds,
    required this.onSelected,
    this.emptyText = 'Chưa có dữ liệu tiện ích',
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.chipBorder),
        ),
        child: Text(
          emptyText,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items.map((item) {
          final selected = selectedIds.contains(item.maTienIch);

          return FilterChip(
            selected: selected,
            label: Text(item.tenTienIch),
            onSelected: (value) => onSelected(item.maTienIch, value),
            backgroundColor: Colors.white,
            selectedColor: AppTheme.chipSelectedBg,
            checkmarkColor: AppTheme.adminPurple,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            selectedShadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            labelStyle: TextStyle(
              color: selected ? AppTheme.adminPurple : const Color(0xFF191622),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
            side: BorderSide(
              color: selected ? AppTheme.adminPurple : AppTheme.chipBorder,
            ),
          );
        }).toList(),
      ),
    );
  }
}

