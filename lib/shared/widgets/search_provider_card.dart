import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/provider.dart';
import 'avatar.dart';
import 'level_badge.dart';
import 'mode_badge.dart';
import 'star_rating.dart';
import 'status_badge.dart';

/// Card de resultado de busca — porta fiel do card usado em `SearchScreen`
/// no App.tsx: maior que o card "Perto de Você" da Home, com nota
/// numérica, `StatusBadge`, `ModeBadge`, uma tag e o tempo de resposta.
class SearchProviderCard extends StatelessWidget {
  final Provider provider;
  final VoidCallback onTap;

  const SearchProviderCard({super.key, required this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF3F4F6)),
            boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 6, offset: Offset(0, 2))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AvatarWidget(photoId: provider.photo, size: 60),
                      Positioned(bottom: 0, right: 0, child: StatusDotWidget(status: provider.status, size: 15)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                provider.name,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ),
                            if (provider.verified) ...[
                              const SizedBox(width: 4),
                              const Icon(LucideIcons.badgeCheck, size: 13, color: AppColors.primary),
                            ],
                            const SizedBox(width: 6),
                            LevelBadge(level: provider.level, compact: true),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text('${provider.profession} · ${provider.location}',
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                        const SizedBox(height: 6),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            StarRatingWidget(rating: provider.rating),
                            Text(provider.rating.toStringAsFixed(1),
                                style: AppTextStyles.bodySmallMedium.copyWith(color: const Color(0xFFD97706))),
                            Text('(${provider.reviews})', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                            ProviderStatusBadgeWidget(status: provider.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(provider.price, style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(provider.distance, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ModeBadgeWidget(mode: provider.mode),
                        if (provider.tags.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(999)),
                            child: Text(
                              provider.tags.first,
                              style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.primary, fontSize: 11),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.clock, size: 10, color: AppColors.mutedForeground),
                      const SizedBox(width: 4),
                      Text('Resp. ${provider.responseTime}',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
