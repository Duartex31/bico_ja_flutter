import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/app_mode_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/social_opportunity.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';

/// Feed do módulo Social (Sprint V4) — Marketplace de Oportunidades.
/// **Mode-aware**: em Modo Presencial mostra só oportunidades
/// presenciais (Social Presencial); em Modo Digital, só remotas
/// (Social Digital) — os dois módulos nunca se misturam, controlado
/// direto por `appModeProvider` (o mesmo já usado no resto do app,
/// nenhum estado novo).
///
/// Segue o Design System já existente: mesmo cabeçalho com gradiente da
/// Home/Contratação Rápida, mesmos chips de categoria, mesmo cartão
/// branco com borda `#F3F4F6` usado em todo o app.
class SocialFeedScreen extends ConsumerStatefulWidget {
  final void Function(SocialOpportunity opportunity) onOpenOpportunity;
  final VoidCallback onPostOpportunity;

  const SocialFeedScreen({super.key, required this.onOpenOpportunity, required this.onPostOpportunity});

  @override
  ConsumerState<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends ConsumerState<SocialFeedScreen> {
  String? _selectedCategory;

  /// Modo local do Social (Presencial/Digital). Inicia `null` e, no
  /// primeiro build, assume o modo global do app; a partir daí o
  /// usuário alterna livremente pelas abas — funciona tanto no modo
  /// Cliente quanto no modo Prestador (Sprint V4.2 — item 5).
  AppMode? _localMode;

  @override
  Widget build(BuildContext context) {
    final AppMode appMode = _localMode ?? ref.read(appModeProvider);
    _localMode = appMode;
    final isPresencial = appMode == AppMode.presencial;
    final repo = SocialRepository.instance;
    final categories = repo.categoriesFor(appMode);
    final allOpportunities = repo.getOpportunities(appMode);
    final opportunities = _selectedCategory == null ? allOpportunities : allOpportunities.where((o) => o.category == _selectedCategory).toList();

    final headerColors = isPresencial ? AppColors.homeHeaderPresencial : AppColors.homeHeaderRemoto;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: const Alignment(-0.6, -1), end: const Alignment(0.6, 1), colors: headerColors),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                        child: Icon(isPresencial ? LucideIcons.hammer : LucideIcons.laptop, size: 16, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isPresencial ? 'Social Presencial' : 'Social Digital',
                        style: AppTextStyles.h2.copyWith(color: Colors.white, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPresencial
                        ? 'Publique um serviço e receba propostas de profissionais perto de você'
                        : 'Publique um projeto e receba propostas de profissionais remotos',
                    style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.75)),
                  ),
                ],
              ),
            ),
            // Seletor Presencial / Digital (item 5) — permite navegar
            // entre os dois módulos do Social, tanto no modo Cliente
            // quanto no modo Prestador.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    _ModeTab(
                      label: 'Presencial',
                      icon: LucideIcons.hammer,
                      selected: isPresencial,
                      onTap: () => setState(() {
                        _localMode = AppMode.presencial;
                        _selectedCategory = null;
                      }),
                    ),
                    _ModeTab(
                      label: 'Digital',
                      icon: LucideIcons.laptop,
                      selected: !isPresencial,
                      onTap: () => setState(() {
                        _localMode = AppMode.remoto;
                        _selectedCategory = null;
                      }),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _CategoryChip(
                      label: 'Todos',
                      icon: LucideIcons.layoutGrid,
                      color: AppColors.primary,
                      background: AppColors.accent,
                      selected: _selectedCategory == null,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    const SizedBox(width: 8),
                    for (final cat in categories) ...[
                      _CategoryChip(
                        label: cat.label,
                        icon: cat.icon,
                        color: cat.foreground,
                        background: cat.background,
                        selected: _selectedCategory == cat.label,
                        onTap: () => setState(() => _selectedCategory = cat.label),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: opportunities.isEmpty
                  ? Center(
                      child: Text('Nenhuma oportunidade por aqui ainda', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                      itemCount: opportunities.length,
                      itemBuilder: (context, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _OpportunityCard(opportunity: opportunities[i], onTap: () => widget.onOpenOpportunity(opportunities[i])),
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onPostOpportunity,
        backgroundColor: isPresencial ? AppColors.secondary : AppColors.primary,
        icon: const Icon(LucideIcons.plus, color: Colors.white),
        label: Text(isPresencial ? 'Publicar Serviço' : 'Publicar Projeto', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected ? [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2))] : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: selected ? AppColors.primary : AppColors.mutedForeground),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.bodySmallMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: selected ? AppColors.primary : AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color background;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({required this.label, required this.icon, required this.color, required this.background, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: selected ? color : background, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? Colors.white : color),
            const SizedBox(width: 6),
            Text(label, style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w700, color: selected ? Colors.white : color)),
          ],
        ),
      ),
    );
  }
}

class _OpportunityCard extends StatelessWidget {
  final SocialOpportunity opportunity;
  final VoidCallback onTap;

  const _OpportunityCard({required this.opportunity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AvatarWidget(photoId: opportunity.clientPhotoId, size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(opportunity.clientName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w800)),
                        Text(opportunity.postedAt, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
                      ],
                    ),
                  ),
                  if (opportunity.urgent)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(999)),
                      child: Text('Urgente', style: AppTextStyles.bodySmall.copyWith(color: AppColors.destructive, fontSize: 10, fontWeight: FontWeight.w800)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(opportunity.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(opportunity.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563))),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(999)),
                    child: Text(opportunity.category, style: AppTextStyles.bodySmall.copyWith(fontSize: 11, color: const Color(0xFF4B5563))),
                  ),
                  const SizedBox(width: 8),
                  Icon(LucideIcons.clock, size: 12, color: AppColors.mutedForeground),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(opportunity.timeRemainingLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(opportunity.budgetLabel, style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w900)),
                  Row(
                    children: [
                      Icon(LucideIcons.users, size: 13, color: AppColors.mutedForeground),
                      const SizedBox(width: 4),
                      Text('${opportunity.proposalsCount} propostas', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
