import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/enums.dart';

/// Selo compacto "✓ Conta Verificada" (Módulo 2 — Verificação de
/// Identidade). Só renderiza algo quando `verified` é `true` — em
/// qualquer outro caso retorna `SizedBox.shrink()`, então pode ser
/// colocado incondicionalmente em qualquer tela (Perfil, tela do
/// prestador, cabeçalho de solicitações, etc.) sem `if` externo.
///
/// Reaproveitado em `MyProfileScreen`, `EditProfileScreen` e
/// `MyRequestsScreen` — único ponto de verdade para esse selo, evitando
/// a duplicação de estilo que existia antes (cor, ícone e texto
/// repetidos em cada tela).
class VerifiedBadge extends StatelessWidget {
  final bool verified;
  final double fontSize;

  const VerifiedBadge({super.key, required this.verified, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    if (!verified) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: AppColors.secondary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.badgeCheck, size: fontSize + 1, color: AppColors.secondary),
          const SizedBox(width: 4),
          Text(
            'Conta Verificada',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.secondary, fontWeight: FontWeight.w800, fontSize: fontSize),
          ),
        ],
      ),
    );
  }
}

/// Chip de status da verificação (Pendente/Em análise/Aprovado/
/// Reprovado) — usado em `EditProfileScreen` durante o processo de
/// verificação. Quando aprovado, mostra o mesmo `VerifiedBadge` acima
/// em vez de repetir o texto do status.
class VerificationStatusChip extends StatelessWidget {
  final VerificationStatus status;

  const VerificationStatusChip({super.key, required this.status});

  Color _color() {
    switch (status) {
      case VerificationStatus.pendente:
        return const Color(0xFF9CA3AF);
      case VerificationStatus.emAnalise:
        return const Color(0xFFCA8A04);
      case VerificationStatus.aprovado:
        return AppColors.secondary;
      case VerificationStatus.reprovado:
        return AppColors.destructive;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (status == VerificationStatus.aprovado) {
      return const VerifiedBadge(verified: true);
    }

    final color = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
      child: Text(
        'Status: ${status.label}',
        style: AppTextStyles.bodySmallMedium.copyWith(color: color, fontWeight: FontWeight.w800),
      ),
    );
  }
}
