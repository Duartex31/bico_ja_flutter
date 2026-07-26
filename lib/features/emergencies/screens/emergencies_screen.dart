import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/mock/mock_categories.dart';
import '../../../data/models/emergency_provider.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/coming_soon.dart';
import '../../../shared/widgets/pulse.dart';
import '../../../shared/widgets/status_badge.dart';

/// Módulo 3 — Serviços de Emergência. Porta fiel do bloco de
/// Emergências do App.tsx: cabeçalho com gradiente vermelho/laranja
/// (reaproveita `AppColors.emergencyBannerGradient`, o mesmo tom já
/// usado no `EmergencyBanner` da Home), chips de categoria
/// (`mockEmergencyCategories`, já existentes), contador de
/// profissionais online, e cards com selo de categoria sobre o avatar,
/// distância + ETA, preço da chamada e status — terminando no botão
/// "Chamar Agora", que abre o discador **nativo** do aparelho (mesmo
/// padrão de `ActionButtonsGrid`/`ChatDetailScreen`; nenhuma tela de
/// ligação interna é criada).
class EmergenciesScreen extends StatefulWidget {
  const EmergenciesScreen({super.key});

  @override
  State<EmergenciesScreen> createState() => _EmergenciesScreenState();
}

class _EmergenciesScreenState extends State<EmergenciesScreen> {
  /// Rótulo da categoria unificada selecionada (`null` = Todos).
  String? _selectedCategory;

  /// Casa a categoria "crua" do prestador de emergência (ex.:
  /// "eletricista") com o rótulo unificado escolhido (ex.: "Elétrico").
  /// Comparação flexível por prefixo/contains, insensível a acento
  /// simples e maiúsculas.
  bool _matchesCategory(String providerCategory, String selectedLabel) {
    String norm(String s) => s
        .toLowerCase()
        .replaceAll('á', 'a').replaceAll('â', 'a').replaceAll('ã', 'a')
        .replaceAll('é', 'e').replaceAll('ê', 'e')
        .replaceAll('í', 'i').replaceAll('ó', 'o').replaceAll('ô', 'o')
        .replaceAll('ú', 'u').replaceAll('ç', 'c');
    final a = norm(providerCategory);
    final b = norm(selectedLabel);
    // "Elétrico" ↔ "eletricista": compara pelas primeiras letras em comum.
    final stem = b.length > 4 ? b.substring(0, 4) : b;
    return a.contains(b) || b.contains(a) || a.startsWith(stem);
  }

  Future<void> _call(EmergencyProvider p) async {
    final uri = Uri(scheme: 'tel', path: p.phone);
    final launched = await launchUrl(uri);
    if (!launched && mounted) showComingSoon(context, 'Ligação');
  }

  /// "Contratar Agora" — contratação instantânea: cria o pedido já
  /// agendado para o horário atual, sem nenhuma etapa de escolha de
  /// data/horário (regra explícita deste botão).
  Future<void> _hireNow(EmergencyProvider p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Contratar agora'),
        content: Text('Contratar ${p.name} imediatamente por ${p.priceCall}? O atendimento já entra como agendado para agora.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Contratar', style: TextStyle(color: AppColors.destructive)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    EmergencyRepository.instance.hireInstantly(p);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${p.name} contratado! Acompanhe em Serviços em Andamento.'),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    context.push(AppRoutes.ongoingServices);
  }

  @override
  Widget build(BuildContext context) {
    final repo = EmergencyRepository.instance;
    final all = repo.getAll();
    final results = _selectedCategory == null
        ? all
        : all.where((p) => _matchesCategory(p.category, _selectedCategory!)).toList();
    final onlineCount = repo.onlineCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Cabeçalho ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.6, -1),
                  end: Alignment(0.6, 1),
                  colors: AppColors.emergencyBannerGradient,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(LucideIcons.arrowLeft, size: 22, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      PulseWidget(
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(LucideIcons.flame, size: 18, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('Emergências 24h', style: AppTextStyles.h2.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$onlineCount profissionais online agora',
                    style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.8), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),

            // ── Chips de categoria ──
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    // "Todos" — item fixo à frente da lista unificada.
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedCategory = null),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedCategory == null ? AppColors.destructive : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.flame, size: 14, color: _selectedCategory == null ? Colors.white : const Color(0xFF4B5563)),
                              const SizedBox(width: 6),
                              Text(
                                'Todos',
                                style: AppTextStyles.bodySmallMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: _selectedCategory == null ? Colors.white : const Color(0xFF4B5563),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    ...mockEmergencyCategories.where((c) => c.id != 'all').map((cat) {
                      final selected = _selectedCategory == cat.label;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat.label),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? cat.foreground : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(cat.icon, size: 14, color: selected ? Colors.white : cat.foreground),
                                const SizedBox(width: 6),
                                Text(
                                  cat.label,
                                  style: AppTextStyles.bodySmallMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: selected ? Colors.white : const Color(0xFF4B5563),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // ── Resultados ──
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text('Nenhum profissional nessa categoria', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: results.length,
                      itemBuilder: (context, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _EmergencyCard(provider: results[i], onCall: () => _call(results[i]), onHireNow: () => _hireNow(results[i])),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  final EmergencyProvider provider;
  final VoidCallback onCall;
  final VoidCallback onHireNow;

  const _EmergencyCard({required this.provider, required this.onCall, required this.onHireNow});

  IconData get _categoryIcon {
    final match = mockEmergencyCategories.where((c) => c.id == provider.category);
    return match.isNotEmpty ? match.first.icon : LucideIcons.wrench;
  }

  Color get _categoryColor {
    final match = mockEmergencyCategories.where((c) => c.id == provider.category);
    return match.isNotEmpty ? match.first.foreground : AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(
                      imageUrl: provider.avatarUrl(size: 56),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(width: 56, height: 56, color: AppColors.accent),
                      errorWidget: (_, __, ___) => Container(
                        width: 56,
                        height: 56,
                        color: AppColors.accent,
                        child: const Icon(Icons.person, color: AppColors.primary),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -4,
                    right: -4,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(color: _categoryColor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: Icon(_categoryIcon, size: 11, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(provider.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(LucideIcons.star, size: 12, color: Color(0xFFFBBF24)),
                        const SizedBox(width: 4),
                        Text('${provider.rating}', style: AppTextStyles.bodySmallMedium),
                        const SizedBox(width: 4),
                        Text('(${provider.reviews})', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ProviderStatusBadgeWidget(status: provider.status),
                  ],
                ),
              ),
              Text(provider.priceCall, style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MetaPill(icon: LucideIcons.mapPin, label: '${provider.distKm.toStringAsFixed(1)} km'),
              const SizedBox(width: 8),
              _MetaPill(icon: LucideIcons.clock, label: 'chega em ${provider.etaMin} min'),
            ],
          ),
          const SizedBox(height: 12),
          if (!provider.online)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Indisponível no momento', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: provider.online ? onCall : null,
                  icon: const Icon(LucideIcons.phone, size: 15),
                  label: const Text('Chamar Agora'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: provider.online ? AppColors.destructive : AppColors.mutedForeground,
                    side: BorderSide(color: provider.online ? const Color(0xFFFECACA) : const Color(0xFFE5E7EB)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: provider.online ? onHireNow : null,
                  icon: const Icon(LucideIcons.zap, size: 15),
                  label: const Text('Contratar Agora'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: provider.online ? AppColors.destructive : const Color(0xFFE5E7EB),
                    foregroundColor: provider.online ? Colors.white : AppColors.mutedForeground,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppColors.mutedForeground),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11, color: AppColors.mutedForeground)),
        ],
      ),
    );
  }
}
