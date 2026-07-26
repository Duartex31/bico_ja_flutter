import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/providers/user_mode_provider.dart';
import '../../../core/providers/user_profile_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../shared/widgets/level_badge.dart';
import '../../../shared/widgets/verified_badge.dart';

/// Aba "Perfil" — resumo da conta (nome, foto) com atalhos para Editar
/// Perfil, Histórico, Avaliações e Configurações, e o ponto central da
/// reorganização de arquitetura desta sprint: **uma única conta**, que
/// pode ser usada como Cliente (padrão) ou, depois de aprovada, também
/// como Prestador — com o alternador de modo aqui.
///
/// `ConsumerWidget` — exatamente o mesmo tipo de widget usado por
/// `HomeScreen`. Todas as telas de aba usam `Scaffold(appBar:, body:)`
/// simples, sem `bottomNavigationBar` próprio (responsabilidade
/// exclusiva do `ScaffoldWithNavBar`) e sem `Stack`/`Positioned`.
class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userName = ref.watch(currentUserProvider);
    final profile = ref.watch(userProfileProvider);
    final mode = ref.watch(userModeProvider);
    final photoPath = profile.photoPath;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent,
              ),
              clipBehavior: Clip.antiAlias,
              child: photoPath != null
                  ? Image.file(File(photoPath), width: 96, height: 96, fit: BoxFit.cover)
                  : const Center(child: Icon(LucideIcons.user, size: 40, color: AppColors.primary)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Flexible(
                child: Text(
                  userName ?? 'Meu Perfil',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.h2,
                ),
              ),
              if (profile.isVerified) ...[
                const SizedBox(width: 8),
                VerifiedBadge(verified: profile.isVerified),
              ],
            ],
          ),
          const SizedBox(height: 4),
          if (userName != null)
            Text(
              'Conta única — Cliente e Prestador no mesmo login',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
            ),

          // ── Reputação (Sprint V4 — Social) — aparece assim que o
          // usuário conclui o cadastro profissional (item 7: já entra
          // no modo Prestador imediatamente, sem esperar a aprovação
          // da identidade, que corre em segundo plano). ──
          if (profile.hasAppliedAsProvider) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                LevelBadge(level: profile.level, tappable: true),
                const SizedBox(width: 10),
                Icon(LucideIcons.star, size: 13, color: const Color(0xFFFBBF24)),
                const SizedBox(width: 3),
                Text('${profile.ratingAverage.toStringAsFixed(1)} (${profile.reviewCount})', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 10),
                Icon(LucideIcons.checkCheck, size: 13, color: AppColors.mutedForeground),
                const SizedBox(width: 3),
                Text('${profile.completedJobs} concluídos', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
              ],
            ),
          ],
          const SizedBox(height: 20),

          // ── Modo Cliente/Prestador (ou convite para se tornar prestador) ──
          // Item 7: assim que o cadastro profissional é concluído
          // (`hasAppliedAsProvider`), o usuário JÁ pode alternar para o
          // Modo Prestador — a análise da identidade ocorre em segundo
          // plano. Só quem ainda não se cadastrou vê o convite.
          if (profile.hasAppliedAsProvider)
            _ModeSwitchCard(mode: mode, onChanged: (m) => ref.read(userModeProvider.notifier).set(m))
          else
            const _BecomeProviderCard(status: null),

          // Aviso de identidade em análise — enquanto não aprovada, o
          // usuário usa tudo normalmente e recebe o selo de Verificado
          // só depois da aprovação (item 7).
          if (profile.hasAppliedAsProvider && !profile.isVerified) ...[
            const SizedBox(height: 12),
            const _IdentityAnalysisNotice(),
          ],
          const SizedBox(height: 20),

          _MenuTile(icon: LucideIcons.userPen, label: 'Editar Perfil', onTap: () => context.push(AppRoutes.editProfile)),
          if (profile.hasAppliedAsProvider)
            _MenuTile(icon: LucideIcons.clipboardList, label: 'Novas Solicitações', onTap: () => context.push(AppRoutes.myRequests)),
          _MenuTile(icon: LucideIcons.history, label: 'Histórico', onTap: () => context.push(AppRoutes.history)),
          _MenuTile(icon: LucideIcons.star, label: 'Avaliações', onTap: () => context.push(AppRoutes.myReviews)),
          _MenuTile(icon: LucideIcons.settings, label: 'Configurações', onTap: () => context.push(AppRoutes.settings)),

          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await SessionRepository.instance.logout();
              // Limpa a saudação/nome imediatamente — assim, se outro
              // usuário logar em seguida, nenhum nome antigo "vaza" por
              // um instante na Home. Também volta para o Modo Cliente,
              // já que toda sessão nova começa como Cliente.
              ref.read(currentUserProvider.notifier).clear();
              await ref.read(userModeProvider.notifier).set(UserMode.cliente);
              if (context.mounted) context.go(AppRoutes.splash);
            },
            icon: const Icon(LucideIcons.logOut, size: 18),
            label: const Text('Sair'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.destructive,
              side: const BorderSide(color: Color(0xFFFECACA)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Alternador Cliente/Prestador — só aparece depois que o cadastro
/// profissional foi aprovado (`UserProfile.isApprovedProvider`).
class _ModeSwitchCard extends StatelessWidget {
  final UserMode mode;
  final ValueChanged<UserMode> onChanged;

  const _ModeSwitchCard({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
      child: Row(
        children: UserMode.values.map((m) {
          final selected = m == mode;
          final color = m == UserMode.prestador ? AppColors.secondary : AppColors.primary;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? color.withValues(alpha: 0.12) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(m == UserMode.prestador ? LucideIcons.briefcaseBusiness : LucideIcons.userRound, size: 16, color: selected ? color : AppColors.mutedForeground),
                    const SizedBox(width: 8),
                    Text(
                      'Modo ${m.label}',
                      style: AppTextStyles.bodyMediumMedium.copyWith(color: selected ? color : AppColors.mutedForeground, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Convite "Quero me tornar um Prestador" — leva ao cadastro
/// profissional (reaproveita `EditProfileScreen`, que já tem toda a
/// seção de Cadastro de Prestador + Verificação de Identidade). Se o
/// usuário já aplicou, mostra o status da análise em vez do convite.
class _BecomeProviderCard extends StatelessWidget {
  final VerificationStatus? status;
  const _BecomeProviderCard({required this.status});

  @override
  Widget build(BuildContext context) {
    final applied = status != null;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(AppRoutes.editProfile),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: applied ? const Color(0xFFFDE68A) : const Color(0xFFDBEAFE)),
            color: applied ? const Color(0xFFFFFBEB) : AppColors.accent,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Icon(LucideIcons.briefcaseBusiness, size: 20, color: applied ? const Color(0xFFCA8A04) : AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      applied ? 'Cadastro em análise' : 'Quero me tornar um Prestador',
                      style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      applied ? 'Status: ${status!.label} — avisaremos quando aprovado.' : 'Ofereça seus serviços e comece a ganhar pelo Bico Já.',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
                    ),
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

/// Aviso "identidade em análise" — texto exato pedido no item 7 da
/// Sprint V4.1. Aparece enquanto o cadastro de prestador não foi
/// aprovado, sem bloquear nenhum acesso.
class _IdentityAnalysisNotice extends StatelessWidget {
  const _IdentityAnalysisNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.clock, size: 18, color: Color(0xFFCA8A04)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Sua identidade está em análise. Você já pode utilizar '
              'normalmente o aplicativo. Após a aprovação você receberá o '
              'selo de Verificado.',
              style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF92400E), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF3F4F6)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 19, color: AppColors.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(label, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w700)),
                ),
                const Icon(LucideIcons.chevronRight, size: 16, color: Color(0xFFD1D5DB)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
