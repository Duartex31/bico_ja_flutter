import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/level_badge.dart';
import '../../../shared/widgets/star_rating.dart';
import '../../../shared/widgets/status_badge.dart';

/// Card de prestador na lista "Perto de Você" — porta fiel do botão-card
/// correspondente em `HomeScreen` no App.tsx: avatar com StatusDot,
/// nome + selo de verificado, profissão · distância, estrelas, preço e
/// StatusBadge à direita.
class NearbyProviderCard extends StatelessWidget {
  final Provider provider;
  final VoidCallback onTap;

  const NearbyProviderCard({super.key, required this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF3F4F6)),
            boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 6, offset: Offset(0, 2))],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AvatarWidget(photoId: provider.photo, size: 54),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: StatusDotWidget(status: provider.status, size: 14),
                  ),
                ],
              ),
              const SizedBox(width: 14),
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
                    Text(
                      '${provider.profession} · ${provider.distance}',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StarRatingWidget(rating: provider.rating, size: 10),
                        const SizedBox(width: 6),
                        Text('(${provider.reviews})', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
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
                  const SizedBox(height: 6),
                  ProviderStatusBadgeWidget(status: provider.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
