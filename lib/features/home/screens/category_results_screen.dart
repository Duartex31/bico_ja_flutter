import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';
import '../../../data/models/service_category.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/search_provider_card.dart';

/// Tela exclusiva de uma categoria — aberta ao tocar num ícone de
/// categoria (na Home ou em `AllCategoriesScreen`). O cabeçalho usa a
/// **mesma cor de identidade da categoria** (`category.background`/
/// `foreground`, já existentes em `mockCategories`), e a lista reaproveita
/// `ProviderRepository.search` e o `SearchProviderCard` já usados na
/// Busca — sem duplicar lógica de filtro nem o visual do card.
class CategoryResultsScreen extends StatelessWidget {
  final ServiceCategory category;
  final void Function(Provider provider) onOpenProvider;

  const CategoryResultsScreen({super.key, required this.category, required this.onOpenProvider});

  @override
  Widget build(BuildContext context) {
    final results = ProviderRepository.instance.search(query: category.label);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(color: category.background),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Icon(LucideIcons.arrowLeft, size: 22, color: category.foreground),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                        child: Icon(category.icon, size: 20, color: category.foreground),
                      ),
                      const SizedBox(width: 12),
                      Text(category.label, style: AppTextStyles.h2.copyWith(color: category.foreground, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${results.length} profissional(is) encontrado(s)',
                    style: AppTextStyles.bodySmall.copyWith(color: category.foreground.withValues(alpha: 0.8)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text(
                        'Nenhum profissional nessa categoria ainda',
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final p = results[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SearchProviderCard(provider: p, onTap: () => onOpenProvider(p)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
