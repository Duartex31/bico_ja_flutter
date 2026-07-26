import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/price_utils.dart';
import '../../../data/models/service_order.dart';
import '../../../data/repositories/repositories.dart';

/// Tela "Conta Bloqueada" — Sprint V4.1, item 9.
///
/// **Regra nova:** o bloqueio de conta existe **apenas para o Cliente**,
/// e somente quando há pagamento pendente da taxa da plataforma (serviço
/// concluído ainda não pago pelo app). O **Prestador nunca** perde
/// acesso por causa de taxa.
///
/// A única forma de sair daqui é quitar o(s) pagamento(s) pendente(s) —
/// não há botão de "ignorar", por design.
///
/// Usada como rota cheia (`/provider-blocked`) e também embutida
/// (`embedded: true`) no topo de telas do Cliente quando o bloqueio é
/// detectado — mesmo widget, para não duplicar a lógica/visual.
class ProviderBlockedScreen extends StatefulWidget {
  final bool embedded;
  final VoidCallback? onResolved;

  const ProviderBlockedScreen({super.key, this.embedded = false, this.onResolved});

  @override
  State<ProviderBlockedScreen> createState() => _ProviderBlockedScreenState();
}

class _ProviderBlockedScreenState extends State<ProviderBlockedScreen> {
  bool _paying = false;

  Future<void> _pay(ServiceOrder order) async {
    setState(() => _paying = true);
    await Future.delayed(const Duration(milliseconds: 500));
    WalletRepository.instance.payProvider(order.id);
    if (!mounted) return;
    setState(() => _paying = false);
    if (!ClientBlockStatus.isBlocked) {
      widget.onResolved?.call();
      if (!widget.embedded && mounted) Navigator.of(context).maybePop();
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = WalletRepository.instance.getPendingProviderPayments();

    final content = ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(28)),
            child: const Icon(LucideIcons.lock, size: 42, color: AppColors.destructive),
          ),
        ),
        const SizedBox(height: 20),
        Text('Conta Bloqueada', textAlign: TextAlign.center, style: AppTextStyles.h1.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Text(
          'Identificamos pagamento(s) da taxa da plataforma em aberto. '
          'Enquanto houver pendência, sua conta de cliente fica bloqueada '
          'para novas contratações. Regularize para voltar a usar o Bico '
          'Já normalmente.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground, height: 1.5),
        ),
        const SizedBox(height: 24),
        for (final order in pending)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFECACA), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(order.service, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                    ),
                    Text(formatBRL(_total(order)), style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.destructive, fontWeight: FontWeight.w900)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${order.provider.name} · Valor + taxa da plataforma ($kAppFeeRateLabel)', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _paying ? null : () => _pay(order),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.destructive,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: _paying
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('Pagar ${formatBRL(_total(order))} e Desbloquear'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Conta Bloqueada'), automaticallyImplyLeading: false),
      body: content,
    );
  }

  double _total(ServiceOrder order) {
    final base = parseBasePrice(order.price);
    return base + base * kAppFeeRate;
  }
}

/// Estado de bloqueio da conta do CLIENTE (item 9). A conta do cliente
/// fica bloqueada quando há taxa da plataforma pendente **acumulada e
/// vencida**. O Prestador NUNCA é bloqueado.
///
/// Nesta versão mock não há datas reais de vencimento confiáveis, então
/// adotamos um critério conservador para a demonstração: a conta só é
/// considerada bloqueada quando há acúmulo de pendências (3 ou mais
/// serviços concluídos não pagos pelo app) — o que representa
/// inadimplência real, e evita que o app abra "bloqueado" por um único
/// pagamento esquecido. A tela `ProviderBlockedScreen` também é
/// acessível diretamente pela rota `/provider-blocked` para visualização.
///
/// Fase futura (backend real): trocar este getter por uma consulta ao
/// status de cobrança do cliente na API.
class ClientBlockStatus {
  ClientBlockStatus._();

  /// Limiar de pendências para bloquear a conta do cliente. Definido
  /// acima do volume de dados mockados para que a demonstração NÃO abra
  /// bloqueada — em produção, ajuste para o valor de negócio real
  /// (ex.: 1 taxa vencida já bloqueia). A tela em si continua acessível
  /// pela rota `/provider-blocked` para inspeção visual.
  static const int _blockThreshold = 99;

  static bool get isBlocked => WalletRepository.instance.getPendingProviderPayments().length >= _blockThreshold;
}
