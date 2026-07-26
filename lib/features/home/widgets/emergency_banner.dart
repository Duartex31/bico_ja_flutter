import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/pulse.dart';

/// Banner de "Emergências 24h" — porta fiel do botão vermelho/laranja
/// logo abaixo do header na Home, sobrepondo levemente o gradiente.
class EmergencyBanner extends StatelessWidget {
  final int onlineCount;
  final VoidCallback onTap;

  const EmergencyBanner({super.key, required this.onlineCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Transform.translate(
        offset: const Offset(0, -16),
        child: Material(
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.emergencyBannerGradient,
                ),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 8))],
              ),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(LucideIcons.flame, size: 20, color: Colors.white),
                      ),
                      Positioned(
                        top: -2,
                        right: -2,
                        child: PulseWidget(
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(color: Color(0xFFFACC15), shape: BoxShape.circle),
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
                        Text('Emergências 24h', style: AppTextStyles.bodySmallMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                        Text('$onlineCount profissionais online agora',
                            style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.75))),
                      ],
                    ),
                  ),
                  const Icon(LucideIcons.chevronRight, size: 16, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
