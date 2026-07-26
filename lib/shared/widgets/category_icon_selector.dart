import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/service_category.dart';

/// Seletor de categoria por ícone — usado no cadastro do prestador
/// (`EditProfileScreen`, seção "Cadastro de prestador"): em vez de
/// escolher a categoria por um chip de texto, o prestador toca
/// diretamente no ícone da categoria, cada uma com sua identidade
/// visual própria (mesmos ícones/cores de `mockCategories`, já usados
/// na Home/`AllCategoriesScreen` — nenhuma cor nova).
class CategoryIconSelector extends StatelessWidget {
  final String label;
  final List<ServiceCategory> categories;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  const CategoryIconSelector({
    super.key,
    required this.label,
    required this.categories,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 16,
            crossAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemBuilder: (context, i) {
            final cat = categories[i];
            final on = selected.contains(cat.label);
            return GestureDetector(
              onTap: () {
                final next = List<String>.from(selected);
                if (on) {
                  next.remove(cat.label);
                } else {
                  next.add(cat.label);
                }
                onChanged(next);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: cat.background,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: on ? cat.foreground : Colors.transparent, width: 2),
                    ),
                    child: Icon(cat.icon, size: 22, color: cat.foreground),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cat.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmallMedium.copyWith(
                      color: on ? cat.foreground : const Color(0xFF4B5563),
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
