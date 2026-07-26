import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/price_utils.dart';

/// Política de Privacidade do Bico Já (Sprint V4.1 — item 12).
/// Conteúdo de referência (não é parecer jurídico), atualizado conforme
/// toda a arquitetura atual do app: Cliente e Prestador na mesma conta,
/// serviços presenciais e digitais, Carteira/pagamentos, avaliações,
/// módulo Social e verificação de identidade. Em conformidade com a
/// LGPD (Lei nº 13.709/2018).
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Política de Privacidade')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Última atualização: julho de 2026', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 8),
          Text(
            'Esta Política explica como o Bico Já coleta, usa, compartilha e '
            'protege seus dados pessoais, em conformidade com a Lei Geral de '
            'Proteção de Dados (LGPD — Lei nº 13.709/2018).',
            style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF4B5563), height: 1.5),
          ),
          const SizedBox(height: 20),

          const _Section(
            title: '1. Quem somos',
            body: 'O Bico Já é uma plataforma que conecta clientes a profissionais '
                'autônomos (prestadores). Uma mesma conta pode atuar como Cliente e, '
                'após o cadastro profissional, também como Prestador — sempre sob o '
                'mesmo login.',
          ),
          const _Section(
            title: '2. Dados que coletamos',
            body: 'Coletamos os dados que você fornece e os gerados pelo uso do app:',
          ),
          const _SubBullet('Dados de cadastro: nome, e-mail, telefone e senha.'),
          const _SubBullet('Dados de perfil: foto, cidade, estado, CEP, bio, especialidades e categorias de serviço.'),
          const _SubBullet('Dados do prestador: tipo de pessoa (Física/MEI/Empresa), valores, modalidade de atendimento (presencial, remoto ou híbrido), portfólio, certificações e área de cobertura.'),
          const _SubBullet('Verificação de identidade: documento e selfie, usados apenas para confirmar quem você é e conceder o selo de Verificado.'),
          const _SubBullet('Localização: usada para mostrar profissionais próximos e calcular distâncias (com sua permissão).'),
          const _SubBullet('Dados de uso: serviços solicitados, mensagens no chat, avaliações, oportunidades e propostas no Social.'),
          const _SubBullet('Dados financeiros: histórico de pagamentos, taxa da plataforma e movimentações da Carteira.'),
          const SizedBox(height: 8),

          const _Section(
            title: '3. Como usamos seus dados',
            body: 'Utilizamos seus dados para: operar a plataforma e conectar clientes a '
                'prestadores; processar solicitações, pagamentos e a taxa da plataforma; '
                'exibir avaliações e o nível de reputação; viabilizar o chat; enviar '
                'notificações relevantes; prevenir fraudes; e cumprir obrigações legais.',
          ),

          _Section(
            title: '4. Serviços presenciais e digitais',
            body: 'Em serviços presenciais, seu endereço de atendimento é compartilhado com '
                'o prestador contratado, apenas para a execução do serviço. Em serviços '
                'digitais (remotos), o endereço não é necessário. Em ambos, o valor do '
                'serviço e a taxa da plataforma ($kAppFeeRateLabel, paga pelo cliente) são '
                'processados conforme o Termo de Uso.',
          ),
          const _Section(
            title: '5. Carteira e pagamentos',
            body: 'Os dados de pagamento e da Carteira são usados para registrar ganhos do '
                'prestador (que recebe o valor do serviço integralmente), saques e a taxa '
                'da plataforma paga pelo cliente. Não armazenamos dados completos de '
                'cartão — pagamentos reais são processados por parceiros de pagamento '
                'quando integrados.',
          ),
          const _Section(
            title: '6. Avaliações e reputação',
            body: 'Ao avaliar um serviço, sua nota, critérios (qualidade, comunicação, '
                'pontualidade, custo-benefício) e comentário ficam associados ao perfil do '
                'prestador. O nível de reputação (Bronze a Rubi) é calculado a partir da '
                'sua atividade na plataforma.',
          ),
          const _Section(
            title: '7. Módulo Social',
            body: 'No Social, oportunidades publicadas por clientes e propostas enviadas por '
                'prestadores ficam visíveis aos usuários do módulo, incluindo nome, foto, '
                'descrição, orçamento e categoria. Não publique dados sensíveis que não '
                'deseje tornar visíveis.',
          ),
          const _Section(
            title: '8. Compartilhamento de dados',
            body: 'Compartilhamos dados apenas quando necessário: com a outra parte de uma '
                'contratação (na medida do necessário), com prestadores de infraestrutura e '
                'pagamento, e com autoridades quando exigido por lei. Não vendemos seus '
                'dados pessoais.',
          ),
          const _Section(
            title: '9. Segurança',
            body: 'Adotamos medidas técnicas e organizacionais para proteger seus dados. '
                'Ainda assim, nenhum sistema é totalmente imune; mantenha suas credenciais '
                'em sigilo.',
          ),
          const _Section(
            title: '10. Seus direitos (LGPD)',
            body: 'Você pode solicitar acesso, correção, portabilidade, anonimização ou '
                'exclusão dos seus dados, além de revogar consentimentos. A exclusão da '
                'conta pode ser feita em Configurações › Excluir conta; alguns dados podem '
                'ser retidos quando houver obrigação legal.',
          ),
          const _Section(
            title: '11. Retenção',
            body: 'Mantemos seus dados enquanto sua conta estiver ativa e pelo período '
                'necessário ao cumprimento de obrigações legais e à resolução de '
                'eventuais disputas.',
          ),
          const _Section(
            title: '12. Alterações desta Política',
            body: 'Esta Política pode ser atualizada periodicamente. Mudanças relevantes '
                'serão comunicadas no aplicativo antes de entrarem em vigor.',
          ),
          const _Section(
            title: '13. Contato',
            body: 'Para exercer seus direitos ou tirar dúvidas sobre privacidade, entre em '
                'contato pelo canal de suporte do aplicativo.',
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(body, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF4B5563), height: 1.5)),
        ],
      ),
    );
  }
}

class _SubBullet extends StatelessWidget {
  final String text;
  const _SubBullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563), height: 1.5))),
        ],
      ),
    );
  }
}
