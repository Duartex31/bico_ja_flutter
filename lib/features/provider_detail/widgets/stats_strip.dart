import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';
import '../../../data/repositories/repositories.dart';

/// Faixa de 4 estatísticas — porta fiel do bloco `STATS STRIP` em
/// `ProviderDetailScreen` no App.tsx (Nota/Avaliações/Serviços/Resposta,
/// cada uma com uma cor de destaque diferente).
///
/// Sprint V4.2 (item 2): Nota e Avaliações usam os valores "ao vivo"
/// (`ReviewRepository.liveRatingFor/liveCountFor`), refletindo
/// imediatamente as avaliações enviadas nesta sessão.
class StatsStrip extends StatelessWidget {
  final Provider provider;

  const StatsStrip({super.key, required this.provider});

  static const _colors = [Color(0xFFF59E0B), Color(0xFF1652F0), Color(0xFF00924A), Color(0xFF7C3AED)];

  @override
  Widget build(BuildContext context) {
    final liveRating = ReviewRepository.instance.liveRatingFor(provider);
    final liveCount = ReviewRepository.instance.liveCountFor(provider);
    final reviewsLabel = liveCount > 999 ? '${(liveCount / 1000).toStringAsFixed(1)}k' : '$liveCount';

    final stats = [
      ('Nota', liveRating.toStringAsFixed(1)),
      ('Avaliações', reviewsLabel),
      ('Serviços', '${provider.completedJobs}'),
      ('Resposta', provider.responseTime),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Row(
        children: List.generate(stats.length, (i) {
          final (label, value) = stats[i];
          return Expanded(
            child: Column(
              children: [
                Text(value, style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900, color: _colors[i])),
                const SizedBox(height: 2),
                Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 10, color: const Color(0xFF9CA3AF))),
              ],
            ),
          );
        }),
      ),
    );
  }
}
