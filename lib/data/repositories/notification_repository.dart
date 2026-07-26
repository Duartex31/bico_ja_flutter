import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../models/app_notification.dart';
import '../models/enums.dart';
import 'chat_repository.dart';
import 'review_repository.dart';
import 'service_order_repository.dart';
import 'service_request_repository.dart';

/// Repositório da central de notificações (Fase 8 da V2, expandido
/// nesta sprint com solicitações, pagamento e bloqueio de conta).
///
/// Deriva a lista a partir dos repositórios já existentes (chats,
/// solicitações, pedidos, avaliações, taxas) em vez de introduzir uma
/// fonte de dados paralela — cada notificação aqui corresponde a um
/// dado real já presente em outro lugar do app. Como a lista é
/// recalculada a cada leitura, **toda nova solicitação criada via
/// `ServiceRequestRepository.create()` já aparece automaticamente aqui**
/// — não é preciso "disparar" nada manualmente. Fase futura (push
/// real): passa a consumir `firebase_messaging`, mantendo a mesma forma
/// pública.
class NotificationRepository {
  NotificationRepository._();
  static final NotificationRepository instance = NotificationRepository._();

  List<AppNotification> getAll() {
    final notifications = <AppNotification>[];

    // Novas solicitações de serviço (Módulo 1) — uma notificação por
    // solicitação aguardando decisão do prestador (pendente/negociando).
    // É isto que faz "cada nova solicitação gerar uma nova notificação":
    // toda vez que `ServiceRequestScreen` chama `.create()`, o ticket
    // entra em `getPending()` e aparece aqui na próxima leitura.
    for (final ticket in ServiceRequestRepository.instance.getPending()) {
      final isNegotiating = ticket.decisionStatus == RequestDecisionStatus.negociando;
      notifications.add(AppNotification(
        type: NotificationType.newRequest,
        title: isNegotiating ? 'Negociação em andamento' : 'Nova solicitação de serviço',
        message: '${ticket.service} · ${ticket.date} às ${ticket.time}',
        time: ticket.date,
        icon: isNegotiating ? LucideIcons.handshake : LucideIcons.bellRing,
        color: isNegotiating ? AppColors.modeAmbosFg : AppColors.primary,
      ));
    }

    // Mensagens não lidas → uma notificação por chat com não lidas.
    for (final chat in ChatRepository.instance.getAll()) {
      if (chat.unread > 0) {
        notifications.add(AppNotification(
          type: NotificationType.message,
          title: 'Nova mensagem de ${chat.provider.name}',
          message: chat.lastMessage,
          time: chat.time,
          icon: LucideIcons.messageCircle,
          color: const Color(0xFF7C3AED),
        ));
      }
    }

    // Pedidos em andamento/contratados → "serviço aceito".
    for (final order in ServiceOrderRepository.instance.getAll()) {
      if (order.status == ServiceOrderStatus.emAndamento || order.status == ServiceOrderStatus.contratado) {
        notifications.add(AppNotification(
          type: NotificationType.serviceAccepted,
          title: 'Serviço ${order.status == ServiceOrderStatus.emAndamento ? "em andamento" : "confirmado"}',
          message: '${order.service} com ${order.provider.name}',
          time: order.date,
          icon: LucideIcons.checkCheck,
          color: AppColors.secondary,
        ));
      }
      if (order.status == ServiceOrderStatus.cancelado) {
        notifications.add(AppNotification(
          type: NotificationType.serviceCancelled,
          title: 'Serviço cancelado',
          message: '${order.service} com ${order.provider.name}',
          time: order.date,
          icon: LucideIcons.circleX,
          color: const Color(0xFFEF4444),
        ));
      }
      // Serviço concluído ainda não pago pelo app → lembrete de
      // pagamento (botão "Pagar Prestador").
      if (order.status == ServiceOrderStatus.concluido && !order.paidViaApp) {
        notifications.add(AppNotification(
          type: NotificationType.paymentDue,
          title: 'Pague o prestador',
          message: '${order.provider.name} está aguardando o pagamento de "${order.service}"',
          time: order.date,
          icon: LucideIcons.wallet,
          color: const Color(0xFFCA8A04),
        ));
      }
    }

    // Avaliações recebidas.
    for (final review in ReviewRepository.instance.getReceived()) {
      notifications.add(AppNotification(
        type: NotificationType.review,
        title: 'Nova avaliação recebida',
        message: '${review.clientName} avaliou seu serviço com ${review.overall} estrelas',
        time: review.date,
        icon: LucideIcons.star,
        color: const Color(0xFFF59E0B),
      ));
    }

    // Atualização do sistema (fixa, ilustrativa — mesmo padrão de aviso
    // já usado em outras telas do app).
    notifications.add(const AppNotification(
      type: NotificationType.system,
      title: 'Bem-vindo ao Bico Já!',
      message: 'Complete seu perfil para receber mais solicitações.',
      time: 'Agora',
      icon: LucideIcons.sparkles,
      color: AppColors.primary,
      read: true,
    ));

    return notifications;
  }

  int get unreadCount => getAll().where((n) => !n.read).length;
}
