import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/price_utils.dart';

/// Resumo de valores — porta fiel do bloco "Summary" em
/// `ServiceRequestScreen` no App.tsx: estimativa, taxa Bico Já e total.
/// Calculado de verdade a partir do preço do prestador e da taxa única
/// `kAppFeeRate` (ver nota em `price_utils.dart`).
class PriceSummary extends StatelessWidget {
  final String providerPriceText;

  const PriceSummary({super.key, required this.providerPriceText});

  @override
  Widget build(BuildContext context) {
    final base = parseBasePrice(providerPriceText);
    final fee = base * kAppFeeRate;
    final total = base + fee;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _Row(label: 'Valor do serviço', value: providerPriceText, bold: true),
          const SizedBox(height: 6),
          _Row(label: 'Taxa da plataforma ($kAppFeeRateLabel)', value: '~${formatBRL(fee)}', muted: true),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Color(0xFFDBEAFE), height: 1),
          ),
          _Row(label: 'Total pago', value: '~${formatBRL(total)}', bold: true, big: true),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(LucideIcons.info, size: 13, color: Color(0xFF6B7280)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'A taxa da plataforma é paga pelo cliente. O prestador recebe o valor do serviço integralmente.',
                  style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF6B7280), fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool muted;
  final bool big;

  const _Row({required this.label, required this.value, this.bold = false, this.muted = false, this.big = false});

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTextStyles.bodySmall.copyWith(
      color: big ? AppColors.foreground : const Color(0xFF6B7280),
      fontWeight: big ? FontWeight.w900 : FontWeight.w400,
    );
    final valueStyle = AppTextStyles.bodySmall.copyWith(
      fontWeight: bold ? FontWeight.w900 : FontWeight.w400,
      color: muted ? const Color(0xFF6B7280) : (big ? AppColors.primary : AppColors.foreground),
      fontSize: big ? 15 : 13,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        Text(value, style: valueStyle),
      ],
    );
  }
}
