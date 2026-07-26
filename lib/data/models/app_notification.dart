import 'package:flutter/material.dart';

enum NotificationType { newRequest, message, serviceAccepted, serviceCancelled, review, system, paymentDue, accountBlocked }

/// Notificação exibida na central de notificações (Fase 8 da V2).
class AppNotification {
  final NotificationType type;
  final String title;
  final String message;
  final String time;
  final bool read;
  final IconData icon;
  final Color color;

  const AppNotification({
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.color,
    this.read = false,
  });
}
