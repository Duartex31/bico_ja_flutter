import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';

/// Seção "Portfólio" — grade 3 colunas, com "+N" sobreposto na última
/// miniatura quando há mais fotos do que o limite exibido. Porta fiel
/// do bloco correspondente em `ProviderDetailScreen` no App.tsx.
class PortfolioSection extends StatefulWidget {
  final Provider provider;
  const PortfolioSection({super.key, required this.provider});

  @override
  State<PortfolioSection> createState() => _PortfolioSectionState();
}

class _PortfolioSectionState extends State<PortfolioSection> {
  static const _maxCollapsed = 5;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ids = widget.provider.portfolioIds;
    if (ids.isEmpty) return const SizedBox.shrink();

    final extraCount = ids.length - _maxCollapsed;
    final display = _expanded || extraCount <= 0 ? ids : ids.take(_maxCollapsed).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Portfólio', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: display.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, i) {
              final isLastCollapsed = !_expanded && extraCount > 0 && i == display.length - 1;
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: widget.provider.portfolioUrl(display[i]),
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppColors.accent),
                      errorWidget: (_, __, ___) => Container(color: AppColors.accent),
                    ),
                    if (isLastCollapsed)
                      GestureDetector(
                        onTap: () => setState(() => _expanded = true),
                        child: Container(
                          color: Colors.black.withValues(alpha: 0.55),
                          alignment: Alignment.center,
                          child: Text(
                            '+$extraCount',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
