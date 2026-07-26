import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';

/// Seletor Presencial/Remoto — porta fiel do bloco "Modalidade do
/// Serviço" em `ServiceRequestScreen` no App.tsx. A opção "Remoto" só
/// aparece se o prestador atender remotamente (`mode != presencial`).
class RequestModeSelector extends StatelessWidget {
  final ServiceMode providerMode;
  final AppMode value;
  final ValueChanged<AppMode> onChanged;

  const RequestModeSelector({super.key, required this.providerMode, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final options = [
      (mode: AppMode.presencial, icon: LucideIcons.mapPinned, label: 'Presencial', desc: 'Profissional vai até você'),
      if (providerMode != ServiceMode.presencial)
        (mode: AppMode.remoto, icon: LucideIcons.wifi, label: 'Remoto', desc: 'Via videochamada ou online'),
    ];

    return Row(
      children: options.map((opt) {
        final on = opt.mode == value;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => onChanged(opt.mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: on ? AppColors.accent : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: on ? AppColors.primary : const Color(0xFFE5E7EB), width: 2),
                ),
                child: Column(
                  children: [
                    Icon(opt.icon, size: 22, color: on ? AppColors.primary : const Color(0xFF9CA3AF)),
                    const SizedBox(height: 6),
                    Text(opt.label,
                        style: AppTextStyles.bodySmallMedium.copyWith(
                          fontWeight: FontWeight.w900,
                          color: on ? AppColors.primary : const Color(0xFF374151),
                        )),
                    const SizedBox(height: 2),
                    Text(
                      opt.desc,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 11,
                        height: 1.2,
                        color: on ? const Color(0xFF6366F1) : const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
