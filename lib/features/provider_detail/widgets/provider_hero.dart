import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/provider.dart';
import '../../../shared/widgets/status_badge.dart';

/// Hero da `ProviderDetailScreen` — foto de capa com gradiente, botões
/// de voltar/compartilhar/favoritar, e avatar+nome+status sobrepostos
/// na base. Porta fiel do bloco `{/* ══ HERO ══ */}` em App.tsx.
class ProviderHero extends StatefulWidget {
  final Provider provider;
  final VoidCallback onBack;

  const ProviderHero({super.key, required this.provider, required this.onBack});

  @override
  State<ProviderHero> createState() => _ProviderHeroState();
}

class _ProviderHeroState extends State<ProviderHero> {
  bool _hearted = false;

  /// Compartilhamento nativo do perfil (Sprint V4.2 — item 3). Usa a
  /// folha de compartilhamento do sistema (`share_plus`) com um texto
  /// de convite + a URL pública do perfil.
  Future<void> _shareProfile(Provider p) async {
    final text = 'Confira o perfil de ${p.name} (${p.profession}) no Bico Já:\n${p.publicProfileUrl}';
    await Share.share(text, subject: 'Perfil de ${p.name} no Bico Já');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;

    return SizedBox(
      height: 268,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: p.coverPhotoUrl(),
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: const Color(0xFF1E3A8A)),
            errorWidget: (_, __, ___) => Container(color: const Color(0xFF1E3A8A)),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x38000000),
                  Color(0x14000000),
                  Color(0xA6000000),
                  Color(0xED000000),
                ],
                stops: [0, 0.3, 0.7, 1],
              ),
            ),
          ),

          // Ações do topo.
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CircleButton(icon: LucideIcons.arrowLeft, onTap: widget.onBack),
                Row(
                  children: [
                    _CircleButton(icon: LucideIcons.share2, onTap: () => _shareProfile(p), iconSize: 16),
                    const SizedBox(width: 8),
                    _CircleButton(
                      icon: LucideIcons.heart,
                      onTap: () => setState(() => _hearted = !_hearted),
                      iconSize: 16,
                      background: _hearted ? const Color(0xD8EF4444) : const Color(0x73000000),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Avatar + nome na base.
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.92), width: 3),
                        boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 24, offset: Offset(0, 8))],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(21),
                        child: CachedNetworkImage(
                          imageUrl: p.avatarUrl(size: 100),
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(color: AppColors.accent),
                          errorWidget: (_, __, ___) => Container(color: AppColors.accent),
                        ),
                      ),
                    ),
                    Positioned(bottom: 2, right: 2, child: StatusDotWidget(status: p.status, size: 18)),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                p.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22, height: 1.15),
                              ),
                            ),
                            if (p.verified) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(color: const Color(0xCC3B82F6), borderRadius: BorderRadius.circular(999)),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(LucideIcons.circleCheck, size: 11, color: Colors.white),
                                    SizedBox(width: 3),
                                    Text('VERIFICADO', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(p.profession,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 4),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.mapPin, size: 10, color: Colors.white.withValues(alpha: 0.55)),
                                const SizedBox(width: 4),
                                Text(p.location, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12)),
                              ],
                            ),
                            ProviderStatusBadgeWidget(status: p.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double iconSize;
  final Color background;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.iconSize = 20,
    this.background = const Color(0x73000000),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: iconSize, color: Colors.white),
      ),
    );
  }
}
