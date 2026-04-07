import 'package:flutter/material.dart';
import 'package:nuoitrongthuysan/core/theme/app_theme.dart';
import 'package:nuoitrongthuysan/domain/entities/pond.dart';

class PondSelector extends StatelessWidget {
  final List<Pond> ponds;
  final Pond? selected;
  final ValueChanged<Pond> onChanged;
  final bool isDark;

  const PondSelector({
    super.key,
    required this.ponds,
    required this.selected,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.water, color: AppTheme.primary, size: 18),
          const SizedBox(width: 8),
          Text('Chọn ao nuôi',
              style: TextStyle(
                  color: AppTheme.textSecondary(isDark), fontSize: 13)),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated(isDark),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border(isDark)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Pond>(
                  value: selected,
                  isExpanded: true,
                  dropdownColor: AppTheme.surfaceElevated(isDark),
                  style: TextStyle(
                      color: AppTheme.textPrimary(isDark),
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: AppTheme.primary, size: 20),
                  items: ponds.map((pond) => DropdownMenuItem<Pond>(
                    value: pond,
                    child: Text(pond.label),
                  )).toList(),
                  onChanged: (pond) { if (pond != null) onChanged(pond); },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}