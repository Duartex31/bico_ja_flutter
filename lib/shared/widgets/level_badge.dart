import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/enums.dart';
import 'premium_level_badge.dart';

/// Selo do nível profissional (Bronze/Prata/Ouro/Diamante/Rubi) —
/// widget único reaproveitado em todos os lugares pedidos: perfil,
/// cards, chat, Social, histórico e solicitações.
///
/// Sprint V4.2:
/// - item 7: passa a exibir o emblema premium (`PremiumLevelBadge`, com
///   a letra "B" e acabamento por nível) no lugar do ícone simples.
/// - item 6: quando `tappable` é `true`, tocar o selo abre a tela
///   explicativa do Ranking (`/ranking`).
class LevelBadge extends StatelessWidget {
  final ProfessionalLevel level;
  final double fontSize;
  final bool compact;
  final bool tappable;

  const LevelBadge({
    super.key,
    required this.level,
    this.fontSize = 11,
    this.compact = false,
    this.tappable = false,
  });

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: compact ? 2 : 4),
      decoration: BoxDecoration(color: level.background, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PremiumLevelBadge(level: level, size: (fontSize + 2) * 1.5),
          if (!compact) ...[
            const SizedBox(width: 5),
            Text(level.label, style: AppTextStyles.bodySmall.copyWith(color: level.color, fontSize: fontSize, fontWeight: FontWeight.w800)),
          ],
        ],
      ),
    );

    if (!tappable) return badge;

    return GestureDetector(
      onTap: () => context.push(AppRoutes.ranking),
      child: badge,
    );
  }
}
