import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/pulse.dart';

/// Banner "Serviços em Andamento" — só aparece quando há pedidos com
/// status `em_andamento` ou `contratado`. Porta fiel do bloco laranja
/// correspondente em `HomeScreen` no App.tsx.
class ActiveServicesBanner extends StatelessWidget {
  final int inProgressCount;
  final int scheduledCount;
  final VoidCallback onTap;

  const ActiveServicesBanner({
    super.key,
    required this.inProgressCount,
    required this.scheduledCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final parts = <String>[
      if (inProgressCount > 0) '$inProgressCount ativo agora',
      '$scheduledCount agendado${scheduledCount != 1 ? 's' : ''}',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.activeServicesBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.activeServicesBorder, width: 1.5),
            ),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: const Color(0xFFFFEDD5), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(LucideIcons.package, size: 18, color: Color(0xFFEA580C)),
                    ),
                    if (inProgressCount > 0)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: PulseWidget(
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF97316),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Serviços em Andamento',
                          style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.activeServicesText, fontWeight: FontWeight.w900)),
                      Text(parts.join(' · '),
                          style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFFC2410C))),
                    ],
                  ),
                ),
                const Icon(LucideIcons.chevronRight, size: 15, color: Color(0xFFF97316)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
