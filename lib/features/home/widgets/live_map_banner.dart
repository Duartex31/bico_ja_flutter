import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Banner "Profissionais no Mapa" — exibido só no modo Presencial.
/// Porta fiel do bloco escuro correspondente em `HomeScreen` no App.tsx.
class LiveMapBanner extends StatelessWidget {
  final int nearbyCount;
  final double radiusKm;
  final VoidCallback onTap;

  const LiveMapBanner({super.key, required this.nearbyCount, required this.radiusKm, required this.onTap});

  @override
  Widget build(BuildContext context) {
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
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.liveMapGradient,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.liveMapBorder),
              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2))],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(LucideIcons.navigation, size: 22, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profissionais no Mapa',
                          style: AppTextStyles.bodySmallMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                      Text('$nearbyCount profissionais em até ${radiusKm.toStringAsFixed(0)} km',
                          style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: const Icon(LucideIcons.chevronRight, size: 14, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
