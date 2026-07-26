import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';

/// Seção "Área de Atendimento" — porta fiel do bloco correspondente em
/// `ProviderDetailScreen` no App.tsx, com o botão "Ver no Mapa"
/// (Sprint V3 — Módulo de Localização) adicionado ao final.
class ServiceAreaSection extends StatelessWidget {
  final Provider provider;

  /// Abre o `MapScreen` centralizado neste prestador. Opcional — se não
  /// for passado, o botão simplesmente não aparece (mantém compatível
  /// com qualquer uso anterior desta seção).
  final VoidCallback? onOpenMap;

  const ServiceAreaSection({super.key, required this.provider, this.onOpenMap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.mapPinned, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text('Área de Atendimento', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.serviceArea.map((area) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: Text(area, style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.primary, fontSize: 12)),
              );
            }).toList(),
          ),
          if (onOpenMap != null) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onOpenMap,
              icon: const Icon(LucideIcons.map, size: 15),
              label: const Text('Ver no Mapa'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: Color(0xFFDBEAFE)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
