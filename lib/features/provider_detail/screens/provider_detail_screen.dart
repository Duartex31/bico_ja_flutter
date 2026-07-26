import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/provider.dart';
import '../../reviews/screens/rate_service_screen.dart';
import '../widgets/about_section.dart';
import '../widgets/action_buttons_grid.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/certifications_section.dart';
import '../widgets/portfolio_section.dart';
import '../widgets/provider_hero.dart';
import '../widgets/reviews_section.dart';
import '../widgets/service_area_section.dart';
import '../widgets/stats_strip.dart';

/// Perfil completo do profissional — porta fiel de `ProviderDetailScreen`
/// em App.tsx, remontada a partir de widgets menores (ver
/// `lib/features/provider_detail/widgets/`).
///
/// Empilhada por cima da bottom nav (fora do `StatefulShellRoute`), sem
/// barra inferior — igual ao comportamento do protótipo original.
class ProviderDetailScreen extends StatefulWidget {
  final Provider provider;
  final VoidCallback onHire;

  /// Abre o `MapScreen` (Sprint V3). Opcional para não quebrar nenhum
  /// outro uso existente desta tela.
  final VoidCallback? onOpenMap;

  const ProviderDetailScreen({super.key, required this.provider, required this.onHire, this.onOpenMap});

  @override
  State<ProviderDetailScreen> createState() => _ProviderDetailScreenState();
}

class _ProviderDetailScreenState extends State<ProviderDetailScreen> {
  bool _favorited = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProviderHero(provider: p, onBack: () => Navigator.of(context).pop()),
                  StatsStrip(provider: p),
                  ActionButtonsGrid(
                    provider: p,
                    favorited: _favorited,
                    onFavorite: () => setState(() => _favorited = !_favorited),
                  ),
                  AboutSection(provider: p),
                  ServiceAreaSection(provider: p, onOpenMap: widget.onOpenMap),
                  PortfolioSection(provider: p),
                  CertificationsSection(provider: p),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => RateServiceScreen(provider: p, onSubmitted: () {}),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                        icon: const Icon(Icons.star_border, size: 18),
                        label: const Text('Avaliar Profissional'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ),
                  ReviewsSection(provider: p),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          BottomCtaBar(provider: p, onHire: widget.onHire),
        ],
      ),
    );
  }
}
