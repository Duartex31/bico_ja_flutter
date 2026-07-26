import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/social_proposal.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/level_badge.dart';

/// Detalhe de uma oportunidade do Social (Sprint V4) — descrição
/// completa, orçamento, prazo, localização (se presencial) e a lista de
/// propostas já enviadas, cada uma com o selo de nível do profissional.
/// Botão fixo "Enviar Proposta" no rodapé.
class OpportunityDetailScreen extends StatefulWidget {
  final int opportunityId;
  final VoidCallback onSendProposal;

  const OpportunityDetailScreen({super.key, required this.opportunityId, required this.onSendProposal});

  @override
  State<OpportunityDetailScreen> createState() => _OpportunityDetailScreenState();
}

class _OpportunityDetailScreenState extends State<OpportunityDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final opportunity = SocialRepository.instance.getById(widget.opportunityId);
    if (opportunity == null) {
      return const Scaffold(body: Center(child: Text('Oportunidade não encontrada')));
    }
    final proposals = SocialRepository.instance.getProposalsFor(opportunity.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Oportunidade')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Row(
            children: [
              AvatarWidget(photoId: opportunity.clientPhotoId, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(opportunity.clientName, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
                    Text(opportunity.postedAt, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              if (opportunity.urgent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(999)),
                  child: Text('Urgente', style: AppTextStyles.bodySmall.copyWith(color: AppColors.destructive, fontWeight: FontWeight.w800)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(opportunity.title, style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(opportunity.description, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF4B5563), height: 1.5)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
            child: Column(
              children: [
                _InfoRow(icon: LucideIcons.wallet, label: 'Orçamento', value: opportunity.budgetLabel),
                const Divider(height: 20, color: Color(0xFFF3F4F6)),
                _InfoRow(icon: LucideIcons.calendarClock, label: 'Prazo', value: opportunity.deadline),
                const Divider(height: 20, color: Color(0xFFF3F4F6)),
                _InfoRow(icon: LucideIcons.tag, label: 'Categoria', value: opportunity.category),
                if (opportunity.location != null) ...[
                  const Divider(height: 20, color: Color(0xFFF3F4F6)),
                  _InfoRow(icon: LucideIcons.mapPin, label: 'Localização', value: opportunity.location!),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('Propostas', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(999)),
                child: Text('${proposals.length}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (proposals.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Nenhuma proposta enviada ainda. Seja o primeiro!', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
            ),
          for (final proposal in proposals) _ProposalTile(proposal: proposal),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFF3F4F6)))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: widget.onSendProposal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text('Enviar Proposta'),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.mutedForeground),
        const SizedBox(width: 10),
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
        const Spacer(),
        Flexible(
          child: Text(value, textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

class _ProposalTile extends StatelessWidget {
  final SocialProposal proposal;
  const _ProposalTile({required this.proposal});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF3F4F6))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarWidget(photoId: proposal.providerPhotoId, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(proposal.providerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 6),
                    LevelBadge(level: proposal.providerLevel, compact: true),
                  ],
                ),
              ),
              Text('R\$ ${proposal.amount.toStringAsFixed(0)}', style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 10),
          Text(proposal.message, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563), height: 1.4)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(LucideIcons.calendarClock, size: 12, color: AppColors.mutedForeground),
              const SizedBox(width: 4),
              Text(proposal.deadline, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
              if (proposal.hasPortfolioAttached) ...[
                const SizedBox(width: 10),
                Icon(LucideIcons.paperclip, size: 12, color: AppColors.mutedForeground),
                const SizedBox(width: 4),
                Text('Portfólio anexado', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
