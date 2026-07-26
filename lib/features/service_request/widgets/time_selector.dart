import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Seletor de horário (grade 4 colunas) — porta fiel do bloco
/// "Selecionar Horário" em `ServiceRequestScreen` no App.tsx.
class TimeSelector extends StatelessWidget {
  static const times = ['07:00', '08:00', '09:00', '10:00', '11:00', '14:00', '15:00', '16:00'];

  final String value;
  final ValueChanged<String> onChanged;

  const TimeSelector({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.8,
      children: times.map((t) {
        final on = t == value;
        return GestureDetector(
          onTap: () => onChanged(t),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: on ? null : Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Text(
              t,
              style: AppTextStyles.bodySmallMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: on ? Colors.white : const Color(0xFF374151),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
