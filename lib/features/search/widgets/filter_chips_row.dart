import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Chips de filtro com scroll horizontal — porta fiel da linha
/// "Disponível / Verificado / Top Avaliados / Mais Próximo" em
/// `SearchScreen` no App.tsx.
///
/// Nota de fidelidade: no protótipo original esses chips só marcam a
/// seleção visualmente (não filtram de fato a lista de resultados) —
/// mantive o mesmo comportamento aqui para não alterar o design/lógica
/// original.
class FilterChipsRow extends StatelessWidget {
  static const filters = ['Todos', 'Disponível', 'Verificado', 'Top Avaliados', 'Mais Próximo'];

  final String active;
  final ValueChanged<String> onChanged;

  const FilterChipsRow({super.key, required this.active, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final on = f == active;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(f),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: on ? AppColors.primary : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  f,
                  style: AppTextStyles.bodySmallMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: on ? Colors.white : const Color(0xFF4B5563),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
