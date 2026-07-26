import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/enums.dart';
import 'pulse.dart';

/// Pontinho de status do prestador, sobreposto ao avatar.
/// Porta fiel de `StatusDot` em App.tsx: pontinho colorido com borda
/// branca, pulsando quando o status é "online".
class StatusDotWidget extends StatelessWidget {
  final ProviderStatus status;
  final double size;

  const StatusDotWidget({super.key, required this.status, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return PulseWidget(
      enabled: status == ProviderStatus.online,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: status.dot,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
        ),
      ),
    );
  }
}

/// Pílula de status do prestador (pontinho + label).
/// Porta fiel de `StatusBadge` em App.tsx — usada nos cards de
/// prestador (ex.: lista "Perto de Você" na Home).
class ProviderStatusBadgeWidget extends StatelessWidget {
  final ProviderStatus status;

  const ProviderStatusBadgeWidget({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: status.badgeBackground, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PulseWidget(
            enabled: status == ProviderStatus.online,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: status.dot, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: AppTextStyles.bodySmallMedium.copyWith(color: status.badgeText, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Badge de status de um pedido de serviço (contratado, em andamento, etc).
/// Porta fiel de `ServiceStatusBadge` em App.tsx (SVC_STATUS_CFG).
class ServiceStatusBadgeWidget extends StatelessWidget {
  final ServiceOrderStatus status;

  const ServiceStatusBadgeWidget({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: status.background, borderRadius: BorderRadius.circular(999)),
      child: Text(
        status.label,
        style: AppTextStyles.bodySmallMedium.copyWith(color: status.textColor),
      ),
    );
  }
}
