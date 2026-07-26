import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/status_badge.dart';

/// Agenda do Prestador — lista os atendimentos aceitos (Aguardando
/// Atendimento/Em Andamento), ordenados como uma agenda simples.
/// Reaproveita `ServiceOrderRepository` (mesma fonte de
/// `MyRequestsScreen`/`OngoingServicesScreen`) — nenhum dado novo.
class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = ServiceOrderRepository.instance
        .getAll()
        .where((o) => o.status == ServiceOrderStatus.contratado || o.status == ServiceOrderStatus.emAndamento)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Agenda')),
      body: orders.isEmpty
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
                      child: const Icon(LucideIcons.calendarDays, size: 30, color: AppColors.primary),
                    ),
                    const SizedBox(height: 16),
                    Text('Nenhum compromisso agendado', style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: orders.length,
              itemBuilder: (context, i) {
                final o = orders[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          children: [
                            Text(o.date, textAlign: TextAlign.center, style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 11)),
                            Text(o.time, style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary, fontSize: 10)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      AvatarWidget(photoId: o.provider.photo, size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.service, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
                            Text(o.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                          ],
                        ),
                      ),
                      ServiceStatusBadgeWidget(status: o.status),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
