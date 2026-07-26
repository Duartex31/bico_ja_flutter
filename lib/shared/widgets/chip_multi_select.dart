import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Seletor múltiplo em chips — reutilizado em `EditProfileScreen` para
/// Especialidades, Categorias, Serviços prestados e Dias disponíveis.
/// Mesmo estilo visual dos chips já usados em `AboutSection`/
/// `ServiceAreaSection` (design system existente).
class ChipMultiSelect extends StatelessWidget {
  final String label;
  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  const ChipMultiSelect({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final on = selected.contains(opt);
            return GestureDetector(
              onTap: () {
                final next = List<String>.from(selected);
                if (on) {
                  next.remove(opt);
                } else {
                  next.add(opt);
                }
                onChanged(next);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: on ? AppColors.accent : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: on ? AppColors.primary : Colors.transparent),
                ),
                child: Text(
                  opt,
                  style: AppTextStyles.bodySmallMedium.copyWith(
                    color: on ? AppColors.primary : const Color(0xFF4B5563),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
