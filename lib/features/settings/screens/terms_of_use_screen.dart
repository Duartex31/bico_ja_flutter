import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/price_utils.dart';

/// Termo de Uso do Bico Já. Conteúdo de referência (não é um parecer
/// jurídico), cobrindo as cláusulas padrão de um app de contratação de
/// serviços, com destaque especial para a regra de taxa da plataforma e
/// bloqueio de conta — pedida explicitamente para constar aqui.
class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Termo de Uso')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Última atualização: julho de 2026', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 20),

          const _Section(
            title: '1. Aceitação dos Termos',
            body: 'Ao criar uma conta ou utilizar o Bico Já, você concorda integralmente com '
                'este Termo de Uso e com a nossa Política de Privacidade. Caso não concorde '
                'com alguma condição aqui descrita, não utilize o aplicativo.',
          ),
          const _Section(
            title: '2. Sobre o Serviço',
            body: 'O Bico Já é uma plataforma de intermediação que conecta clientes a '
                'profissionais autônomos prestadores de serviços ("prestadores"). O Bico Já '
                'não presta os serviços anunciados nem emprega os prestadores — atua apenas '
                'como intermediário tecnológico entre as partes.',
          ),
          const _Section(
            title: '3. Cadastro e Conta',
            body: 'Você é responsável por manter a veracidade e atualização dos seus dados '
                'cadastrais, pela guarda de suas credenciais de acesso e por todas as '
                'atividades realizadas em sua conta. Contas de prestadores podem passar por '
                'verificação de identidade antes da liberação completa das funcionalidades.',
          ),
          const _Section(
            title: '4. Responsabilidades do Cliente',
            body: 'O cliente é responsável por fornecer informações corretas sobre o serviço '
                'solicitado, o endereço de atendimento e por avaliar a idoneidade do '
                'profissional antes da contratação. O Bico Já recomenda sempre contratar e '
                'pagar profissionais através do aplicativo.',
          ),
          const _Section(
            title: '5. Responsabilidades do Prestador',
            body: 'O prestador declara possuir a qualificação necessária para os serviços que '
                'anuncia, e é o único responsável pela execução, qualidade e prazos '
                'combinados com o cliente. O Bico Já não se responsabiliza por danos '
                'decorrentes da má execução de um serviço.',
          ),

          // ── Cláusula em destaque — taxa da plataforma e bloqueio ──
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFECACA), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.triangleAlert, size: 18, color: AppColors.destructive),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '6. Taxa da Plataforma e Bloqueio de Conta',
                        style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.destructive, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _BulletText(
                  'Toda contratação realizada através do Bico Já está sujeita a uma taxa de '
                  'serviço de $kAppFeeRateLabel, paga integralmente pelo CLIENTE, somada ao valor do '
                  'serviço no momento da contratação.',
                ),
                _BulletText(
                  'O PRESTADOR recebe o valor do serviço integralmente, sem qualquer '
                  'desconto de taxa. A taxa da plataforma nunca é cobrada do prestador.',
                ),
                _BulletText(
                  'No resumo da contratação e no pagamento pelo aplicativo, o cliente '
                  'visualiza o detalhamento: valor do serviço + taxa da plataforma '
                  '($kAppFeeRateLabel) = total pago.',
                ),
                _BulletText(
                  'O bloqueio de conta por pendência da taxa da plataforma aplica-se '
                  'EXCLUSIVAMENTE ao cliente. O prestador NUNCA perde acesso ao aplicativo '
                  'por questões de taxa.',
                ),
                _BulletText(
                  'Caso o cliente possua taxa(s) da plataforma em aberto, sua conta poderá '
                  'ser bloqueada para novas contratações até a regularização. A única forma '
                  'de desbloquear é quitar a(s) pendência(s) pelo aplicativo.',
                ),
              ],
            ),
          ),

          const _Section(
            title: '7. Cancelamentos',
            body: 'Solicitações ainda não aceitas pelo prestador podem ser canceladas '
                'livremente pelo cliente. Após o início do deslocamento do prestador, '
                'cancelamentos podem estar sujeitos a critérios adicionais, informados no '
                'momento da solicitação.',
          ),
          const _Section(
            title: '8. Avaliações',
            body: 'Clientes e prestadores podem avaliar uns aos outros ao final de cada '
                'serviço. As avaliações devem refletir experiências reais e não podem conter '
                'conteúdo ofensivo, discriminatório ou falso.',
          ),
          const _Section(
            title: '9. Propriedade Intelectual',
            body: 'A marca Bico Já, seu layout, funcionalidades e conteúdo são de '
                'propriedade da plataforma, sendo vedada a reprodução, cópia ou uso '
                'não autorizado.',
          ),
          const _Section(
            title: '10. Privacidade',
            body: 'O tratamento de dados pessoais segue a nossa Política de Privacidade, '
                'em conformidade com a legislação aplicável.',
          ),
          const _Section(
            title: '11. Alterações deste Termo',
            body: 'Este Termo pode ser atualizado periodicamente. Alterações relevantes '
                'serão comunicadas dentro do aplicativo antes de entrarem em vigor.',
          ),
          const _Section(
            title: '12. Foro',
            body: 'Fica eleito o foro da comarca do domicílio do usuário para dirimir '
                'quaisquer controvérsias oriundas deste Termo, com renúncia a qualquer '
                'outro, por mais privilegiado que seja.',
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
      padding: const EdgeInsets.only(bottom: 20),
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

class _BulletText extends StatelessWidget {
  final String text;
  const _BulletText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: AppColors.destructive, shape: BoxShape.circle)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF7F1D1D), height: 1.5))),
        ],
      ),
    );
  }
}
