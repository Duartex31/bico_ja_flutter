import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/user_profile_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/service_order.dart';
import '../../../data/models/service_request_ticket.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/mode_badge.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/verified_badge.dart';

/// Tela do prestador para o Módulo 1 — Sistema completo de solicitação
/// de serviços. Duas seções:
///
/// 1. **Novas Solicitações** — tickets aguardando decisão (Aceitar/
///    Recusar/Negociar/Cancelar), vindos de `ServiceRequestScreen` via
///    `ServiceRequestRepository`.
/// 2. **Meus Atendimentos** — pedidos já aceitos, com o status já
///    existente do app (`ServiceOrderStatus`: Aguardando Atendimento →
///    Em Andamento → Finalizado/Cancelado), reaproveitando
///    `ServiceOrderRepository` e `ServiceStatusBadgeWidget` sem nenhuma
///    duplicação de lógica de pedidos.
///
/// Reaproveita o mesmo estilo de card (fundo branco, borda
/// `#F3F4F6`, `borderRadius` 14-16) já usado em `HistoryScreen`,
/// `WalletScreen` e `MyReviewsScreen` — nenhuma interface nova é
/// inventada.
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    // Item 9 (Sprint V4.1): o PRESTADOR nunca perde acesso por causa da
    // taxa. O bloqueio de conta existe apenas para o Cliente (com taxa
    // pendente) — ver `ClientBlockedScreen`. Aqui não há mais bloqueio.

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Solicitações'),
            const SizedBox(width: 8),
            Consumer(
              builder: (context, ref, _) => VerifiedBadge(verified: ref.watch(userProfileProvider).isVerified, fontSize: 10),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.mutedForeground,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: 'Novas'), Tab(text: 'Meus Atendimentos')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PendingRequestsTab(onChanged: _refresh),
          _ActiveOrdersTab(onChanged: _refresh),
        ],
      ),
    );
  }
}

/// Aba "Novas" — solicitações pendentes ou em negociação.
class _PendingRequestsTab extends StatelessWidget {
  final VoidCallback onChanged;
  const _PendingRequestsTab({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final tickets = ServiceRequestRepository.instance.getPending();

    if (tickets.isEmpty) {
      return Center(
        child: Text('Nenhuma solicitação nova no momento', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: tickets.length,
      itemBuilder: (context, i) => _TicketCard(ticket: tickets[i], onChanged: onChanged),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final ServiceRequestTicket ticket;
  final VoidCallback onChanged;

  const _TicketCard({required this.ticket, required this.onChanged});

  Future<void> _negotiate(BuildContext context) async {
    final noteCtrl = TextEditingController(text: ticket.negotiationNote ?? '');
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Negociar'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Ex.: posso ir na quinta às 14h, valor R\$ 90'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(noteCtrl.text.trim()),
            child: Text('Enviar', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
    if (note == null || note.isEmpty) return;
    ServiceRequestRepository.instance.negotiate(ticket.id, note);
    onChanged();
  }

  Future<void> _confirmAndRun(BuildContext context, {required String title, required String message, required VoidCallback action}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Voltar')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Confirmar')),
        ],
      ),
    );
    if (confirmed == true) {
      action();
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNegotiating = ticket.decisionStatus == RequestDecisionStatus.negociando;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarWidget(photoId: ticket.provider.photo, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ticket.service, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
                    Text('${ticket.date} às ${ticket.time}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              ModeBadgeWidget(mode: ticket.mode == AppMode.remoto ? ServiceMode.remoto : ServiceMode.presencial),
            ],
          ),
          const SizedBox(height: 12),
          Text(ticket.description, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563), height: 1.4)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(LucideIcons.mapPin, size: 12, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${ticket.address.street}, ${ticket.address.number} · ${ticket.address.neighborhood}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
                ),
              ),
            ],
          ),
          if (isNegotiating && ticket.negotiationNote != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.modeAmbosBg, borderRadius: BorderRadius.circular(10)),
              child: Text(
                'Sua proposta: ${ticket.negotiationNote}',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.modeAmbosFg, fontWeight: FontWeight.w600),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _confirmAndRun(
                    context,
                    title: 'Aceitar solicitação',
                    message: 'Ao aceitar, este atendimento passa para "Aguardando Atendimento" em Meus Atendimentos.',
                    action: () => ServiceRequestRepository.instance.accept(ticket.id),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('Aceitar'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _negotiate(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.modeAmbosFg,
                    side: BorderSide(color: AppColors.modeAmbosFg.withValues(alpha: 0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Negociar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _confirmAndRun(
                    context,
                    title: 'Recusar solicitação',
                    message: 'Tem certeza que deseja recusar esta solicitação?',
                    action: () => ServiceRequestRepository.instance.decline(ticket.id),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.destructive,
                    side: const BorderSide(color: Color(0xFFFECACA)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Recusar'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _confirmAndRun(
                    context,
                    title: 'Cancelar solicitação',
                    message: 'Tem certeza que deseja cancelar esta solicitação?',
                    action: () => ServiceRequestRepository.instance.cancel(ticket.id),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mutedForeground,
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Cancelar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Aba "Meus Atendimentos" — pedidos já aceitos, com o fluxo de status
/// já existente no app (`ServiceOrderStatus`).
class _ActiveOrdersTab extends StatelessWidget {
  final VoidCallback onChanged;
  const _ActiveOrdersTab({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final orders = ServiceOrderRepository.instance
        .getAll()
        .where((o) => o.status != ServiceOrderStatus.concluido && o.status != ServiceOrderStatus.cancelado)
        .toList();

    if (orders.isEmpty) {
      return Center(
        child: Text('Nenhum atendimento ativo no momento', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: orders.length,
      itemBuilder: (context, i) => _OrderCard(order: orders[i], onChanged: onChanged),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final ServiceOrder order;
  final VoidCallback onChanged;

  const _OrderCard({required this.order, required this.onChanged});

  void _advance(ServiceOrderStatus status) {
    ServiceOrderRepository.instance.updateStatus(order.id, status);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarWidget(photoId: order.provider.photo, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.service, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
                    Text('${order.date} às ${order.time}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              ServiceStatusBadgeWidget(status: order.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(LucideIcons.mapPin, size: 12, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Expanded(
                child: Text(order.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (order.status == ServiceOrderStatus.contratado)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _advance(ServiceOrderStatus.emAndamento),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Iniciar Atendimento'),
              ),
            ),
          if (order.status == ServiceOrderStatus.emAndamento)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _advance(ServiceOrderStatus.concluido),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text('Finalizar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _advance(ServiceOrderStatus.cancelado),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.destructive,
                      side: const BorderSide(color: Color(0xFFFECACA)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
