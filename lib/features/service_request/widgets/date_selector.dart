import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Seletor de data (6 dias, scroll horizontal) — porta fiel do bloco
/// "Selecionar Data" em `ServiceRequestScreen` no App.tsx.
class DateSelector extends StatelessWidget {
  static const days = ['13/06 Qui', '14/06 Sex', '15/06 Sáb', '16/06 Dom', '17/06 Seg', '18/06 Ter'];

  final String value;
  final ValueChanged<String> onChanged;

  const DateSelector({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: days.map((d) {
          final parts = d.split(' ');
          final date = parts[0];
          final weekday = parts[1];
          final on = date == value;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(date),
              child: Container(
                width: 56,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: on ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: on ? null : Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  children: [
                    Text(weekday,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmallMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          color: on ? Colors.white : const Color(0xFF374151),
                        )),
                    Text(date,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 11,
                          color: on ? Colors.white.withValues(alpha: 0.75) : const Color(0xFF9CA3AF),
                        )),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
