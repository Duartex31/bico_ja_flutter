import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';

/// Seção "Sobre" — bio com "ver mais/ver menos" e tags. Porta fiel do
/// bloco correspondente em `ProviderDetailScreen` no App.tsx.
class AboutSection extends StatefulWidget {
  final Provider provider;
  const AboutSection({super.key, required this.provider});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sobre', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(
            p.bio,
            maxLines: _expanded ? null : 3,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF4B5563), height: 1.5),
          ),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _expanded ? 'ver menos' : 'ver mais',
                style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: p.tags.map((t) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(999)),
                child: Text(t, style: AppTextStyles.bodySmallMedium.copyWith(color: const Color(0xFF4B5563), fontSize: 12)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
