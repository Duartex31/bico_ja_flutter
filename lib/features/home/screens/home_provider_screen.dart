import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/providers/user_profile_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/name_utils.dart';
import '../../../core/utils/price_utils.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/verified_badge.dart';

/// Home do Prestador — painel do dia a dia de quem está no Modo
/// Prestador: saudação, solicitações novas, atendimentos ativos e
/// saldo, com atalhos para Solicitações, Agenda e Carteira. Reaproveita
/// integralmente os repositórios já existentes (nenhum dado novo),
/// mesma linguagem visual (gradiente verde — cor do Modo Prestador) já
/// usada em `HomeHeader`/`ModeSelectScreen`.
class HomeProviderScreen extends ConsumerWidget {
  final VoidCallback onGoToRequests;
  final VoidCallback onGoToWallet;
  final VoidCallback onOpenAgenda;

  /// Abre o módulo Social (Sprint V4.2 — item 5): o prestador também
  /// acessa o Social, com as abas Presencial e Digital.
  final VoidCallback onOpenSocial;

  const HomeProviderScreen({
    super.key,
    required this.onGoToRequests,
    required this.onGoToWallet,
    required this.onOpenAgenda,
    required this.onOpenSocial,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userFirstName = firstNameOf(ref.watch(currentUserProvider));
    final isVerified = ref.watch(userProfileProvider).isVerified;
    final pendingRequests = ServiceRequestRepository.instance.getPending().length;
    final activeOrders = ServiceOrderRepository.instance
        .getAll()
        .where((o) => o.status == ServiceOrderStatus.contratado || o.status == ServiceOrderStatus.emAndamento)
        .length;
    final balance = WalletRepository.instance.balance;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.6, -1),
                  end: Alignment(0.6, 1),
                  colors: [Color(0xFF052E1A), Color(0xFF00924A)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          userFirstName != null ? 'Olá, $userFirstName!' : 'Olá!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                        ),
                      ),
                      if (isVerified) ...[
                        const SizedBox(width: 8),
                        const VerifiedBadge(verified: true, fontSize: 10),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('Modo Prestador', style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.7))),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: _StatPill(label: 'Solicitações novas', value: '$pendingRequests', icon: LucideIcons.bellRing)),
                      const SizedBox(width: 10),
                      Expanded(child: _StatPill(label: 'Atendimentos ativos', value: '$activeOrders', icon: LucideIcons.clock)),
                    ],
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Saldo disponível', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                            Text(formatBRL(balance), style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900, color: AppColors.secondary)),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: onGoToWallet,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.secondary,
                          side: const BorderSide(color: AppColors.secondary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Carteira'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _BannerTile(
                icon: LucideIcons.clipboardList,
                color: AppColors.primary,
                title: 'Novas Solicitações',
                subtitle: pendingRequests > 0 ? '$pendingRequests aguardando sua resposta' : 'Nenhuma solicitação nova no momento',
                onTap: onGoToRequests,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _BannerTile(
                icon: LucideIcons.users,
                color: const Color(0xFF0EA5E9),
                title: 'Social',
                subtitle: 'Encontre oportunidades presenciais e digitais',
                onTap: onOpenSocial,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: _BannerTile(
                icon: LucideIcons.calendarDays,
                color: const Color(0xFF7C3AED),
                title: 'Agenda',
                subtitle: 'Veja seus próximos atendimentos',
                onTap: onOpenAgenda,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatPill({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(height: 6),
          Text(value, style: AppTextStyles.h3.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.75), fontSize: 11)),
        ],
      ),
    );
  }
}

class _BannerTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _BannerTile({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});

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
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
                    Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, size: 16, color: Color(0xFFD1D5DB)),
            ],
          ),
        ),
      ),
    );
  }
}
