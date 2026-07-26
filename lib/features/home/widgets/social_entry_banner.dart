import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';

/// Banner de entrada para o módulo Social (Sprint V4) — substitui
/// completamente o antigo banner "20% de desconto". Abre Social
/// Presencial ou Social Digital conforme o modo atual do app.
class SocialEntryBanner extends StatelessWidget {
  final AppMode appMode;
  final VoidCallback onTap;

  const SocialEntryBanner({super.key, required this.appMode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPresencial = appMode == AppMode.presencial;
    final colors = isPresencial ? AppColors.homeHeaderPresencial : AppColors.homeHeaderRemoto;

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
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
                  child: Icon(isPresencial ? LucideIcons.hammer : LucideIcons.laptop, size: 20, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPresencial ? 'Social Presencial' : 'Social Digital',
                        style: AppTextStyles.bodyMediumMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        isPresencial ? 'Publique um serviço e receba propostas' : 'Publique um projeto e receba propostas',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                      ),
                    ],
                  ),
                ),
                const Icon(LucideIcons.chevronRight, size: 18, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
