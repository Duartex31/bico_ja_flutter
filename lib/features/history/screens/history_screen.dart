import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/price_utils.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/service_order.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/level_badge.dart';
import '../../../shared/widgets/status_badge.dart';

/// Histórico de serviços (Fase 5 da V2) — separa Em andamento,
/// Finalizados, Cancelados e Todos, com filtro por período.
/// Reaproveita `ServiceOrderRepository` (já usado pela Home) e o
/// `ServiceStatusBadgeWidget` do design system.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

enum _HistoryTab { andamento, finalizados, cancelados, todos }

class _HistoryScreenState extends State<HistoryScreen> {
  _HistoryTab _tab = _HistoryTab.todos;
  String _period = 'Todos';

  static const _periods = ['Todos', 'Últimos 7 dias', 'Últimos 30 dias'];

  List<ServiceOrder> get _filtered {
    final all = ServiceOrderRepository.instance.getAll();
    switch (_tab) {
      case _HistoryTab.andamento:
        return all.where((s) => s.status == ServiceOrderStatus.emAndamento || s.status == ServiceOrderStatus.contratado).toList();
      case _HistoryTab.finalizados:
        return all.where((s) => s.status == ServiceOrderStatus.concluido).toList();
      case _HistoryTab.cancelados:
        return all.where((s) => s.status == ServiceOrderStatus.cancelado).toList();
      case _HistoryTab.todos:
        return all;
    }
  }

  Future<void> _confirmPayProvider(BuildContext context, ServiceOrder order) async {
    final base = parseBasePrice(order.price);
    final fee = base * kAppFeeRate;
    final total = base + fee;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pagar Prestador'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogRow('Valor do serviço', formatBRL(base)),
            const SizedBox(height: 6),
            _dialogRow('Taxa da plataforma (${kAppFeeRateLabel})', formatBRL(fee), muted: true),
            const Divider(height: 20),
            _dialogRow('Total pago', formatBRL(total), bold: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Confirmar')),
        ],
      ),
    );
    if (confirmed == true) {
      WalletRepository.instance.payProvider(order.id);
      setState(() {});
    }
  }

  Widget _dialogRow(String label, String value, {bool bold = false, bool muted = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: muted ? AppColors.mutedForeground : const Color(0xFF4B5563))),
        Text(value, style: AppTextStyles.bodySmall.copyWith(fontWeight: bold ? FontWeight.w900 : FontWeight.w600, color: bold ? AppColors.primary : AppColors.foreground)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Histórico')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _HistoryTab.values.map((t) {
                  final on = t == _tab;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _tab = t),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: on ? AppColors.primary : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _tabLabel(t),
                          style: AppTextStyles.bodySmallMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: on ? Colors.white : const Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                const Icon(LucideIcons.calendarDays, size: 14, color: AppColors.mutedForeground),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _period,
                  underline: const SizedBox.shrink(),
                  style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.foreground),
                  items: _periods.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (v) => setState(() => _period = v ?? 'Todos'),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text('Nenhum serviço encontrado', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final s = items[i];
                      final needsPayment = s.status == ServiceOrderStatus.concluido && !s.paidViaApp;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: needsPayment ? const Color(0xFFFDE68A) : const Color(0xFFF3F4F6)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                AvatarWidget(photoId: s.provider.photo, size: 48),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(s.service, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                                      Text('${s.provider.name} · ${s.date}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Flexible(child: ServiceStatusBadgeWidget(status: s.status)),
                                          const SizedBox(width: 6),
                                          LevelBadge(level: s.provider.level, compact: true),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(s.price, style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w900)),
                              ],
                            ),
                            if (needsPayment) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _confirmPayProvider(context, s),
                                  icon: const Icon(LucideIcons.wallet, size: 15),
                                  label: const Text('Pagar Prestador'),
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
                            // Item 4: avaliar serviço finalizado ainda
                            // não avaliado.
                            if (s.status == ServiceOrderStatus.concluido && !s.reviewed) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    await context.push(AppRoutes.rateService, extra: s);
                                    if (context.mounted) setState(() {});
                                  },
                                  icon: const Icon(LucideIcons.star, size: 15),
                                  label: const Text('Avaliar serviço'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(color: AppColors.primary),
                                    padding: const EdgeInsets.symmetric(vertical: 11),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ],
                            if (s.status == ServiceOrderStatus.concluido && s.reviewed) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(LucideIcons.circleCheck, size: 14, color: AppColors.secondary),
                                  const SizedBox(width: 6),
                                  Text('Serviço avaliado', style: AppTextStyles.bodySmall.copyWith(color: AppColors.secondary, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _tabLabel(_HistoryTab t) {
    switch (t) {
      case _HistoryTab.andamento:
        return 'Em andamento';
      case _HistoryTab.finalizados:
        return 'Finalizados';
      case _HistoryTab.cancelados:
        return 'Cancelados';
      case _HistoryTab.todos:
        return 'Todos';
    }
  }
}
