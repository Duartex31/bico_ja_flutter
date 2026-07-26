import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';
import '../../../shared/widgets/coming_soon.dart';

/// Grade de ações rápidas no perfil do prestador.
///
/// As 3 primeiras (Orçamento, Mensagem, Favoritar) portam fielmente a
/// grade `{/* Action Buttons */}` do `ProviderDetailScreen` original.
///
/// **"Ligar" é um requisito novo** (não existe no protótipo Figma, que é
/// uma demo web sem acesso a telefone) — adicionado como 4ª ação, com o
/// mesmo estilo visual dos outros botões. Ao tocar, abre o discador
/// **nativo** do aparelho via `url_launcher` (`tel:`); nenhuma tela de
/// ligação é criada dentro do app.
class ActionButtonsGrid extends StatelessWidget {
  final Provider provider;
  final VoidCallback onFavorite;
  final bool favorited;

  const ActionButtonsGrid({
    super.key,
    required this.provider,
    required this.onFavorite,
    required this.favorited,
  });

  Future<void> _call(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: provider.phone);
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      showComingSoon(context, 'Ligação');
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      (icon: LucideIcons.phone, label: 'Ligar', color: AppColors.secondary, onTap: () => _call(context)),
      (icon: LucideIcons.calculator, label: 'Orçamento', color: AppColors.primary, onTap: () => showComingSoon(context, 'Orçamento')),
      (icon: LucideIcons.messageCircle, label: 'Mensagem', color: const Color(0xFF7C3AED), onTap: () => showComingSoon(context, 'Chat')),
      (
        icon: LucideIcons.heart,
        label: favorited ? 'Favoritado' : 'Favoritar',
        color: favorited ? const Color(0xFFEF4444) : const Color(0xFF9CA3AF),
        onTap: onFavorite,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: buttons.map((b) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: b.onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFF3F4F6)),
                    boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Column(
                    children: [
                      Icon(b.icon, size: 18, color: b.color),
                      const SizedBox(height: 6),
                      Text(
                        b.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFF374151)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
