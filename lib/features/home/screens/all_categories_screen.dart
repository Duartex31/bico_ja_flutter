import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/mock/mock_categories.dart';
import '../../../data/models/service_category.dart';

/// Tela "Todas as Categorias" — grade completa das 12 categorias de
/// serviço, cada uma com identidade visual própria (ícone + cor),
/// exatamente as mesmas já usadas em `CategoryGrid` na Home
/// (`mockCategories`) — nenhum dado novo, só uma tela dedicada para
/// quando o usuário toca em "Ver todas".
class AllCategoriesScreen extends StatelessWidget {
  final ValueChanged<ServiceCategory> onOpenCategory;

  const AllCategoriesScreen({super.key, required this.onOpenCategory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Categorias')),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: allCategoriesCombined.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 20,
          crossAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemBuilder: (context, i) {
          final cat = allCategoriesCombined[i];
          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onOpenCategory(cat),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: cat.background,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Icon(cat.icon, size: 26, color: cat.foreground),
                ),
                const SizedBox(height: 8),
                Text(
                  cat.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmallMedium.copyWith(color: const Color(0xFF4B5563)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
