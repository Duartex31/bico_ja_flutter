import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Filtro de modalidade — porta fiel do toggle Todos/Presencial/Remoto
/// em `SearchScreen` no App.tsx.
enum SearchModeFilter { todos, presencial, remoto }

class SearchModeFilterRow extends StatelessWidget {
  final SearchModeFilter value;
  final ValueChanged<SearchModeFilter> onChanged;

  const SearchModeFilterRow({super.key, required this.value, required this.onChanged});

  static const _options = [
    (value: SearchModeFilter.todos, label: 'Todos', icon: LucideIcons.layers),
    (value: SearchModeFilter.presencial, label: 'Presencial', icon: LucideIcons.mapPinned),
    (value: SearchModeFilter.remoto, label: 'Remoto', icon: LucideIcons.wifi),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _options.map((opt) {
        final active = opt.value == value;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onChanged(opt.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: active ? AppColors.primary : const Color(0xFFE5E7EB)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(opt.icon, size: 12, color: active ? Colors.white : const Color(0xFF6B7280)),
                  const SizedBox(width: 6),
                  Text(opt.label,
                      style: AppTextStyles.bodySmallMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : const Color(0xFF6B7280),
                      )),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
