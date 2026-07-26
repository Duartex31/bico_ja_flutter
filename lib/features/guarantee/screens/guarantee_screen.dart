import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Tela explicativa da Garantia Bico Já (Sprint V4.2 — item 4). Explica
/// como a garantia funciona, quando é aplicada, os direitos do cliente e
/// do prestador e os processos de contestação e mediação. Segue a
/// identidade visual do app.
class GuaranteeScreen extends StatelessWidget {
  const GuaranteeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Garantia Bico Já')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Cabeçalho.
          Center(
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(28)),
                  child: const Icon(LucideIcons.shieldCheck, size: 44, color: AppColors.primary),
                ),
                const SizedBox(height: 14),
                Text('Garantia Bico Já', style: AppTextStyles.h1.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(
                  'Toda contratação feita pelo aplicativo é protegida, para que cliente e '
                  'prestador tenham segurança do início ao fim.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          _Card(
            icon: LucideIcons.info,
            title: 'Como funciona',
            body: 'Quando você contrata um serviço pelo Bico Já, o combinado (valor, '
                'escopo e prazo) fica registrado na plataforma. Se algo sair do combinado, '
                'você pode abrir uma contestação e o Bico Já media a solução entre as '
                'partes.',
          ),
          _Card(
            icon: LucideIcons.circleCheck,
            title: 'Quando ela é aplicada',
            bullets: [
              'O serviço foi contratado e pago pelo aplicativo.',
              'O serviço não foi executado conforme o combinado.',
              'Houve descumprimento de prazo, escopo ou qualidade acordados.',
              'A contestação é aberta dentro do prazo previsto após a conclusão.',
            ],
          ),
          _Card(
            icon: LucideIcons.userCheck,
            title: 'Direitos do Cliente',
            bullets: [
              'Receber o serviço conforme o combinado.',
              'Abrir contestação caso o serviço não seja entregue como acordado.',
              'Ser mediado de forma imparcial pelo Bico Já.',
              'Reembolso, quando aplicável, conforme a análise da contestação.',
            ],
          ),
          _Card(
            icon: LucideIcons.hardHat,
            title: 'Direitos do Prestador',
            bullets: [
              'Receber pelo serviço executado conforme o combinado.',
              'Apresentar sua versão e provas durante a mediação.',
              'Ser tratado de forma imparcial, sem bloqueio automático por uma '
                  'contestação em aberto.',
              'Proteção contra avaliações e contestações comprovadamente injustas.',
            ],
          ),
          _Card(
            icon: LucideIcons.fileWarning,
            title: 'Processo de contestação',
            steps: [
              'Abra a contestação pelo histórico do serviço, descrevendo o problema.',
              'Anexe fotos, mensagens ou outros documentos que ajudem a comprovar.',
              'O prestador é notificado e tem um prazo para responder.',
            ],
          ),
          _Card(
            icon: LucideIcons.scale,
            title: 'Processo de mediação',
            steps: [
              'O Bico Já analisa as informações das duas partes.',
              'Pode solicitar detalhes adicionais a cliente e prestador.',
              'Uma decisão é comunicada, podendo incluir reembolso, refação do '
                  'serviço ou liberação do pagamento.',
            ],
          ),

          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                const Icon(LucideIcons.lightbulb, size: 18, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'A Garantia Bico Já só vale para serviços contratados e pagos pelo '
                    'aplicativo. Pagamentos combinados por fora não são cobertos.',
                    style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF1E3A8A), height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  final List<String>? bullets;
  final List<String>? steps;

  const _Card({required this.icon, required this.title, this.body, this.bullets, this.steps});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900))),
            ],
          ),
          const SizedBox(height: 12),
          if (body != null)
            Text(body!, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF4B5563), height: 1.5)),
          if (bullets != null)
            for (final b in bullets!)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(b, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563), height: 1.5))),
                  ],
                ),
              ),
          if (steps != null)
            for (var i = 0; i < steps!.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(999)),
                      child: Text('${i + 1}', style: AppTextStyles.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(steps![i], style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563), height: 1.5))),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
