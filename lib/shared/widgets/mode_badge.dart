import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/enums.dart';

/// Badge indicando a modalidade do serviço (Presencial / Remoto / Ambos).
/// Porta fiel do componente `ModeBadge` em App.tsx: pílula com borda,
/// ícone + label, cores por modalidade (laranja/azul/roxo).
class ModeBadgeWidget extends StatelessWidget {
  final ServiceMode mode;

  /// `sm` (padrão) ou `md` — equivalente à prop `size` do original.
  final bool medium;

  const ModeBadgeWidget({super.key, required this.mode, this.medium = false});

  IconData get _icon {
    switch (mode) {
      case ServiceMode.presencial:
        return LucideIcons.mapPinned;
      case ServiceMode.remoto:
        return LucideIcons.wifi;
      case ServiceMode.ambos:
        return LucideIcons.layers;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = medium ? 13.0 : 11.0;
    final textStyle = (medium ? AppTextStyles.bodySmallMedium : AppTextStyles.bodySmallMedium).copyWith(
      fontSize: medium ? 12 : 10,
      color: mode.foreground,
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: medium ? 12 : 10, vertical: medium ? 6 : 4),
      decoration: BoxDecoration(
        color: mode.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: mode.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: iconSize, color: mode.foreground),
          const SizedBox(width: 4),
          Text(mode.label, style: textStyle),
        ],
      ),
    );
  }
}
