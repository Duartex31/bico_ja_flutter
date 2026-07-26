import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/price_utils.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/service_order.dart';
import '../../../data/models/wallet_transaction.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';

/// Aba "Carteira" — saldo, ganhos, entradas/saídas, extrato, saque,
/// Aba "Carteira" do Prestador — saldo, ganhos, entradas/saídas,
/// extrato e saque. O prestador recebe o valor do serviço integralmente
/// (a taxa da plataforma é paga pelo Cliente, item 8) e nunca é
/// bloqueado por taxa (item 9). Dados derivados de `WalletRepository`,
/// que por sua vez deriva dos `ServiceOrder` existentes — sem duplicar
/// dados mockados.
///
/// Preparado para integração futura com gateway de pagamento; nenhum
/// pagamento/saque real é processado nesta versão.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  void _refresh() => setState(() {});

  Future<void> _openWithdrawSheet(BuildContext context) async {
    final repo = WalletRepository.instance;
    final ctrl = TextEditingController();
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sacar', style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('Saldo disponível: ${formatBRL(repo.balance)}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: ctrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    autofocus: true,
                    decoration: InputDecoration(
                      prefixText: 'R\$ ',
                      hintText: '0,00',
                      errorText: error,
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        final amount = double.tryParse(ctrl.text.replaceAll(',', '.')) ?? 0;
                        final ok = repo.withdraw(amount);
                        if (!ok) {
                          setSheetState(() => error = amount <= 0 ? 'Informe um valor válido' : 'Saldo insuficiente');
                          return;
                        }
                        Navigator.of(sheetContext).pop();
                        _refresh();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Confirmar Saque'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _payProvider(ServiceOrder order) async {
    WalletRepository.instance.payProvider(order.id);
    _refresh();
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('Pagamento de ${order.provider.name} confirmado!'),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletRepo = WalletRepository.instance;

    // Item 8/9 (Sprint V4.1): a taxa da plataforma é paga pelo CLIENTE
    // no ato da contratação; o prestador recebe o valor integral e
    // NUNCA é bloqueado por taxa. Por isso a Carteira do prestador não
    // exibe mais "Taxas a Pagar" nem tela de bloqueio.

    final extract = walletRepo.getExtract();
    final pendingPayments = walletRepo.getPendingProviderPayments();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Carteira')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, Color(0xFF0F3F9E)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saldo disponível', style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.75))),
                const SizedBox(height: 6),
                Text(formatBRL(walletRepo.balance), style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openWithdrawSheet(context),
                    icon: const Icon(LucideIcons.arrowUpFromLine, size: 16),
                    label: const Text('Sacar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Ganhos', value: formatBRL(walletRepo.totalEarnings), icon: LucideIcons.trendingUp, color: AppColors.secondary)),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(label: 'Entradas', value: formatBRL(walletRepo.totalIn), icon: LucideIcons.arrowDownToLine, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _StatCard(label: 'Saques', value: formatBRL(walletRepo.totalOut), icon: LucideIcons.arrowUpFromLine, color: const Color(0xFFEF4444))),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Taxa paga pelo cliente',
                  value: formatBRL(walletRepo.platformFeeChargedToClients),
                  icon: LucideIcons.percent,
                  color: const Color(0xFFCA8A04),
                ),
              ),
            ],
          ),

          // ── Pagar Prestador (lado cliente) — item 8: mostra o
          // detalhamento Valor do serviço + Taxa (10%) = Total pago. ──
          if (pendingPayments.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Pagar Prestador', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(
              'Serviços concluídos aguardando pagamento pelo app. A taxa da plataforma ($kAppFeeRateLabel) é somada ao valor do serviço.',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
            ),
            const SizedBox(height: 12),
            for (final order in pendingPayments) PayProviderCard(order: order, onPaid: () => _payProvider(order)),
          ],

          const SizedBox(height: 24),
          Text('Extrato', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (extract.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Center(child: Text('Nenhuma movimentação ainda', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground))),
            ),
          for (final t in extract) _ExtractTile(transaction: t),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 8),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
        ],
      ),
    );
  }
}

/// Card "Pagar Prestador" — reaproveitado (mesmo visual) em
/// `HistoryScreen` e `OngoingServicesScreen`.
class PayProviderCard extends StatelessWidget {
  final ServiceOrder order;
  final VoidCallback onPaid;

  const PayProviderCard({super.key, required this.order, required this.onPaid});

  @override
  Widget build(BuildContext context) {
    final base = parseBasePrice(order.price);
    final fee = base * kAppFeeRate;
    final total = base + fee;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFFDE68A))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarWidget(photoId: order.provider.photo, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.service, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                    Text(order.provider.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Detalhamento da taxa (item 8): valor + taxa 10% = total.
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                _FeeLine(label: 'Valor do serviço', value: formatBRL(base)),
                const SizedBox(height: 4),
                _FeeLine(label: 'Taxa da plataforma ($kAppFeeRateLabel)', value: formatBRL(fee), muted: true),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Divider(color: Color(0xFFFDE68A), height: 1),
                ),
                _FeeLine(label: 'Total pago', value: formatBRL(total), bold: true),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onPaid,
              icon: const Icon(LucideIcons.wallet, size: 15),
              label: Text('Pagar ${formatBRL(total)}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFCA8A04),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Linha de detalhamento de valor (reutilizada no card "Pagar
/// Prestador"). Item 8 da Sprint V4.1.
class _FeeLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool muted;
  const _FeeLine({required this.label, required this.value, this.bold = false, this.muted = false});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.bodySmall.copyWith(
      fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
      color: muted ? AppColors.mutedForeground : (bold ? AppColors.primary : AppColors.foreground),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: muted ? AppColors.mutedForeground : const Color(0xFF4B5563))),
        Text(value, style: style),
      ],
    );
  }
}

class _ExtractTile extends StatelessWidget {
  final WalletTransaction transaction;
  const _ExtractTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isEntrada = transaction.type == WalletTransactionType.entrada;
    final color = isEntrada ? AppColors.secondary : const Color(0xFFEF4444);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF3F4F6))),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(isEntrada ? LucideIcons.arrowDownToLine : LucideIcons.arrowUpFromLine, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w700)),
                Text(transaction.date, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
              ],
            ),
          ),
          Text(
            '${isEntrada ? '+' : '-'}${formatBRL(transaction.amount)}',
            style: AppTextStyles.bodySmallMedium.copyWith(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
