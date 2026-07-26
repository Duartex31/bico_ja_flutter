import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';
import '../../../shared/widgets/star_rating.dart';

/// Seção "Avaliações" — barras de critério (Qualidade, Pontualidade,
/// Comunicação, Profissionalismo, Custo-benefício) + lista de reviews
/// recentes. Porta fiel do bloco correspondente em `ProviderDetailScreen`
/// no App.tsx.
class ReviewsSection extends StatelessWidget {
  final Provider provider;
  const ReviewsSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final b = provider.ratingBreakdown;
    final criteria = [
      ('Qualidade', b.qualidade),
      ('Pontualidade', b.pontualidade),
      ('Comunicação', b.comunicacao),
      ('Profissionalismo', b.profissionalismo),
      ('Custo-benefício', b.custoBeneficio),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Avaliações', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF3F4F6)),
            ),
            child: Column(
              children: criteria.map((c) {
                final (label, value) = c;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563)),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (value / 5).clamp(0, 1),
                            minHeight: 6,
                            backgroundColor: const Color(0xFFF3F4F6),
                            valueColor: const AlwaysStoppedAnimation(Color(0xFFFBBF24)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(value.toStringAsFixed(1), style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          for (final r in provider.reviewsList)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3F4F6)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          r.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(r.date, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  StarRatingWidget(rating: r.rating.toDouble(), size: 11),
                  const SizedBox(height: 6),
                  Text(r.text, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563), height: 1.4)),
                  if (r.hasPhoto) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
