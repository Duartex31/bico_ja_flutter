import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/repositories/repositories.dart';

/// Central de notificações (Fase 8 da V2). Lista derivada de
/// `NotificationRepository` (que por sua vez deriva de chats, pedidos e
/// avaliações já existentes — sem dado mockado duplicado).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = NotificationRepository.instance.getAll();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Notificações')),
      body: notifications.isEmpty
          ? Center(child: Text('Nenhuma notificação por aqui', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground)))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: notifications.length,
              itemBuilder: (context, i) => _NotificationTile(notification: notifications[i]),
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notification.read ? Colors.white : AppColors.accent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: notification.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(notification.icon, size: 18, color: notification.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(notification.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Text(notification.time, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(notification.message, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF4B5563))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
