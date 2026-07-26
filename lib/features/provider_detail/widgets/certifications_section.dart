import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';

/// Seção "Certificações" — porta fiel do bloco correspondente em
/// `ProviderDetailScreen` no App.tsx.
class CertificationsSection extends StatelessWidget {
  final Provider provider;
  const CertificationsSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.certifications.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.award, size: 16, color: Color(0xFFCA8A04)),
              const SizedBox(width: 8),
              Text('Certificações', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 10),
          for (final cert in provider.certifications)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF3F4F6)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: const Color(0xFFFEF9C3), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(LucideIcons.award, size: 16, color: Color(0xFFCA8A04)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cert.name, style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w700)),
                        Text('${cert.issuer} · ${cert.year}',
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
