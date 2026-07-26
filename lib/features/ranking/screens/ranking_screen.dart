import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/premium_level_badge.dart';

/// Tela explicativa do Ranking Bico Já (Sprint V4.2 — item 6). Aberta
/// ao tocar no selo de nível. Explica o que é o ranking, como funciona,
/// como subir de nível e quais critérios são considerados, além de
/// mostrar todos os cinco níveis com seus selos premium.
class RankingScreen extends StatelessWidget {
  const RankingScreen({super.key});

  static const _criteria = [
    (icon: LucideIcons.circleCheck, title: 'Serviços concluídos', desc: 'O principal fator: quanto mais serviços você conclui, mais alto seu nível.'),
    (icon: LucideIcons.star, title: 'Avaliações', desc: 'A nota média que os clientes dão aos seus serviços.'),
    (icon: LucideIcons.messageCircle, title: 'Qualidade das avaliações', desc: 'Notas altas em qualidade, comunicação, pontualidade e custo-benefício.'),
    (icon: LucideIcons.timer, title: 'Tempo de resposta', desc: 'Responder rápido às solicitações e mensagens melhora sua posição.'),
    (icon: LucideIcons.circleX, title: 'Cancelamentos', desc: 'Cancelar serviços aceitos reduz sua reputação.'),
    (icon: LucideIcons.badgeCheck, title: 'Perfil verificado', desc: 'Ter a identidade verificada aumenta a confiança e ajuda na reputação.'),
    (icon: LucideIcons.calendarClock, title: 'Tempo na plataforma', desc: 'Prestadores mais antigos e ativos ganham consistência ao longo do tempo.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Ranking Bico Já')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Cabeçalho.
          Center(
            child: Column(
              children: [
                const PremiumLevelBadge(level: ProfessionalLevel.rubi, size: 88),
                const SizedBox(height: 12),
                Text('Ranking Bico Já', style: AppTextStyles.h1.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                  'Um sistema de reputação que reconhece os melhores prestadores da plataforma.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          _SectionTitle('O que é o Ranking'),
          Text(
            'O Ranking Bico Já mede a reputação de cada prestador com base no seu '
            'desempenho real na plataforma. Quanto melhor o seu trabalho e mais '
            'clientes satisfeitos, mais alto o seu nível — e mais destaque o seu '
            'perfil recebe nas buscas, cards, chat e no Social.',
            style: _bodyStyle,
          ),
          const SizedBox(height: 24),

          _SectionTitle('Como funciona'),
          Text(
            'Seu nível é definido principalmente pela quantidade de serviços '
            'concluídos, e reforçado pela qualidade do seu atendimento. À medida '
            'que você conclui mais serviços e mantém boas avaliações, sobe '
            'automaticamente de nível — do Bronze ao Rubi.',
            style: _bodyStyle,
          ),
          const SizedBox(height: 24),

          _SectionTitle('Todos os níveis'),
          const SizedBox(height: 4),
          for (final level in ProfessionalLevel.values) _LevelRow(level: level),
          const SizedBox(height: 24),

          _SectionTitle('Como subir de nível'),
          Text(
            'Para evoluir no ranking, foque em:',
            style: _bodyStyle,
          ),
          const SizedBox(height: 12),
          for (final c in _criteria)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                    child: Icon(c.icon, size: 18, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.title, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(c.desc, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  static final _bodyStyle = AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF4B5563), height: 1.6);
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
    );
  }
}

class _LevelRow extends StatelessWidget {
  final ProfessionalLevel level;
  const _LevelRow({required this.level});

  @override
  Widget build(BuildContext context) {
    final next = level.rank < ProfessionalLevel.values.length - 1
        ? ProfessionalLevel.values[level.rank + 1]
        : null;
    final range = next != null ? '${level.minJobs}–${next.minJobs - 1} serviços' : '${level.minJobs}+ serviços';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          PremiumLevelBadge(level: level, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(level.label, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900, color: level.color)),
                const SizedBox(height: 2),
                Text(range, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: level.background, borderRadius: BorderRadius.circular(999)),
            child: Text('Nível ${level.rank + 1}', style: AppTextStyles.bodySmall.copyWith(color: level.color, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
