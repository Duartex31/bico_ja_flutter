import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/chat_item.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/service_order.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/coming_soon.dart';
import '../../reviews/screens/rate_service_screen.dart';
import '../../wallet/screens/wallet_screen.dart' show PayProviderCard;

/// As 6 etapas da timeline visual (Módulo 4). Puramente de exibição —
/// não é um novo status de negócio: é derivada do `ServiceOrderStatus`
/// já existente (`_stageIndexFor`), sem alterar o enum nem o repositório.
const _stages = ['Solicitado', 'Aceito', 'Prestador a caminho', 'Chegou', 'Em execução', 'Finalizado'];

/// Índice (0-5) da etapa atual da timeline, derivado do
/// `ServiceOrderStatus` já existente no app:
/// - `contratado` ("Aguardando Atendimento") → concluiu até "Aceito".
/// - `emAndamento` → concluiu até uma das 3 etapas intermediárias
///   (varia deterministicamente por `order.id`, só para a lista de
///   demonstração não parecer toda idêntica).
/// - `concluido` → todas as 6 etapas concluídas.
/// - `cancelado` → tratado à parte (ver `_CancelledBanner`).
int _stageIndexFor(ServiceOrder order) {
  switch (order.status) {
    case ServiceOrderStatus.contratado:
      return 1;
    case ServiceOrderStatus.emAndamento:
      const variants = [2, 3, 4];
      return variants[order.id % variants.length];
    case ServiceOrderStatus.concluido:
      return 5;
    case ServiceOrderStatus.cancelado:
      return -1;
  }
}

/// Módulo 4 — Serviços em Andamento. Lista os pedidos ativos do cliente
/// (`ServiceOrderStatus.contratado`/`emAndamento`), cada um com a
/// timeline visual completa, foto e nome do profissional, endereço,
/// horário, e os botões Abrir Chat / Ligar / Cancelar (quando
/// permitido). Reaproveita `ServiceOrderRepository`, `ChatRepository` e
/// `AvatarWidget` já existentes — nenhum dado novo é introduzido.
class OngoingServicesScreen extends StatefulWidget {
  final void Function(ChatItem chat) onOpenChat;
  final VoidCallback onGoToChats;

  const OngoingServicesScreen({super.key, required this.onOpenChat, required this.onGoToChats});

  @override
  State<OngoingServicesScreen> createState() => _OngoingServicesScreenState();
}

class _OngoingServicesScreenState extends State<OngoingServicesScreen> {
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final allOrders = ServiceOrderRepository.instance.getAll();
    final orders = allOrders.where((o) => o.status == ServiceOrderStatus.contratado || o.status == ServiceOrderStatus.emAndamento).toList();
    // Finalizados aguardando pagamento pelo app — "Pagar Prestador"
    // também precisa estar acessível aqui, não só na Carteira.
    final awaitingPayment = allOrders.where((o) => o.status == ServiceOrderStatus.concluido && !o.paidViaApp).toList();
    // Item 2 (V4.2): serviços concluídos ainda não avaliados — o app
    // incentiva a avaliação automaticamente aqui.
    final toReview = allOrders.where((o) => o.status == ServiceOrderStatus.concluido && !o.reviewed).toList();

    final isEmpty = orders.isEmpty && awaitingPayment.isEmpty && toReview.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Serviços em Andamento')),
      body: isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(24)),
                      child: const Icon(LucideIcons.packageSearch, size: 30, color: AppColors.primary),
                    ),
                    const SizedBox(height: 16),
                    Text('Nenhum serviço em andamento', style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      'Assim que você contratar um profissional, o acompanhamento aparece aqui.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final order in orders)
                  _OngoingServiceCard(
                    order: order,
                    onOpenChat: widget.onOpenChat,
                    onGoToChats: widget.onGoToChats,
                    onChanged: _refresh,
                  ),
                if (awaitingPayment.isNotEmpty) ...[
                  if (orders.isNotEmpty) const SizedBox(height: 8),
                  Text('Aguardando Pagamento', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  for (final order in awaitingPayment)
                    PayProviderCard(
                      order: order,
                      onPaid: () {
                        WalletRepository.instance.payProvider(order.id);
                        _refresh();
                      },
                    ),
                ],
                if (toReview.isNotEmpty) ...[
                  if (orders.isNotEmpty || awaitingPayment.isNotEmpty) const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(LucideIcons.star, size: 18, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 8),
                      Text('Avalie seus serviços', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sua avaliação ajuda outros clientes e valoriza os bons profissionais.',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
                  ),
                  const SizedBox(height: 12),
                  for (final order in toReview)
                    _RateServicePrompt(
                      order: order,
                      onRate: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => RateServiceScreen(order: order, onSubmitted: () {})),
                        );
                        _refresh();
                      },
                    ),
                ],
              ],
            ),
    );
  }
}

/// Cartão de incentivo à avaliação de um serviço concluído (item 2).
class _RateServicePrompt extends StatelessWidget {
  final ServiceOrder order;
  final VoidCallback onRate;
  const _RateServicePrompt({required this.order, required this.onRate});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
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
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onRate,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: const Text('Avaliar'),
          ),
        ],
      ),
    );
  }
}

class _OngoingServiceCard extends StatelessWidget {
  final ServiceOrder order;
  final void Function(ChatItem chat) onOpenChat;
  final VoidCallback onGoToChats;
  final VoidCallback onChanged;

  const _OngoingServiceCard({required this.order, required this.onOpenChat, required this.onGoToChats, required this.onChanged});

  Future<void> _call(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: order.provider.phone);
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) showComingSoon(context, 'Ligação');
  }

  void _openChat(BuildContext context) {
    final chat = ChatRepository.instance.findByProviderId(order.provider.id);
    if (chat != null) {
      onOpenChat(chat);
    } else {
      onGoToChats();
    }
  }

  Future<void> _cancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancelar serviço'),
        content: const Text('Tem certeza que deseja cancelar este serviço?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Voltar')),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Cancelar serviço', style: TextStyle(color: AppColors.destructive)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ServiceOrderRepository.instance.updateStatus(order.id, ServiceOrderStatus.cancelado);
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Cancelar só é permitido antes do profissional iniciar o
    // deslocamento (status "Aguardando Atendimento").
    final canCancel = order.status == ServiceOrderStatus.contratado;
    final stageIndex = _stageIndexFor(order);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarWidget(photoId: order.provider.photo, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.service, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
                    Text(order.provider.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                  ],
                ),
              ),
              Text(order.price, style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(LucideIcons.mapPin, size: 12, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Expanded(child: Text(order.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground))),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(LucideIcons.clock, size: 12, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Text('${order.date} às ${order.time}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
            ],
          ),
          const SizedBox(height: 16),
          _ServiceTimeline(currentStage: stageIndex),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openChat(context),
                  icon: const Icon(LucideIcons.messageCircle, size: 15),
                  label: const Text('Chat'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: Color(0xFFDBEAFE)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _call(context),
                  icon: const Icon(LucideIcons.phone, size: 15),
                  label: const Text('Ligar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(color: Color(0xFFDCFCE7)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              if (canCancel) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _cancel(context),
                    icon: const Icon(LucideIcons.x, size: 15),
                    label: const Text('Cancelar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.destructive,
                      side: const BorderSide(color: Color(0xFFFECACA)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Timeline vertical com as 6 etapas — círculo preenchido + linha
/// conectando as etapas já concluídas, círculo com contorno na etapa
/// atual, cinza nas futuras. Usa só cores já existentes no Design
/// System (`AppColors.primary`, `AppColors.secondary`, cinza neutro).
class _ServiceTimeline extends StatelessWidget {
  final int currentStage;
  const _ServiceTimeline({required this.currentStage});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(_stages.length, (i) {
        final done = i <= currentStage;
        final isCurrent = i == currentStage;
        final isLast = i == _stages.length - 1;
        final color = done ? (isCurrent && i == _stages.length - 1 ? AppColors.secondary : AppColors.primary) : const Color(0xFFD1D5DB);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: done ? color : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2),
                    ),
                    child: done ? const Icon(LucideIcons.check, size: 11, color: Colors.white) : null,
                  ),
                  if (!isLast) Expanded(child: Container(width: 2, color: i < currentStage ? AppColors.primary : const Color(0xFFE5E7EB))),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 18, top: 1),
                  child: Text(
                    _stages[i],
                    style: AppTextStyles.bodySmallMedium.copyWith(
                      color: done ? AppColors.foreground : AppColors.mutedForeground,
                      fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
