import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/mock/mock_categories.dart';
import '../../../data/models/search_filters.dart';

/// Painel completo de filtros da busca (Sprint V4.1 — item 2). Abre a
/// partir do ícone de filtro ao lado da barra de pesquisa e permite
/// filtrar por: categoria, avaliação, distância, faixa de preço,
/// prestadores verificados, disponibilidade e atendimento
/// presencial/digital. Segue o mesmo padrão visual (chips arredondados,
/// bottom sheet branco com topo arredondado) já usado no app.
///
/// Retorna o `SearchFilters` aplicado (ou `null` se o usuário fechar
/// sem aplicar).
Future<SearchFilters?> showFilterSheet(BuildContext context, SearchFilters current) {
  return showModalBottomSheet<SearchFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (sheetContext) => _FilterSheet(initial: current),
  );
}

class _FilterSheet extends StatefulWidget {
  final SearchFilters initial;
  const _FilterSheet({required this.initial});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late SearchFilters _f = widget.initial;

  static const _distanceOptions = [2.0, 5.0, 10.0, 20.0];
  static const _ratingOptions = [4.5, 4.0, 3.0];
  static const _priceRanges = [
    (label: 'Até R\$ 100', min: 0.0, max: 100.0),
    (label: 'R\$ 100–200', min: 100.0, max: 200.0),
    (label: 'R\$ 200–400', min: 200.0, max: 400.0),
    (label: 'R\$ 400+', min: 400.0, max: 0.0),
  ];

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(999))),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                children: [
                  Text('Filtros', style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
                  const Spacer(),
                  if (!_f.isEmpty)
                    TextButton(
                      onPressed: () => setState(() => _f = SearchFilters.empty),
                      child: Text('Limpar', style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.destructive, fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  _SectionTitle('Categoria', LucideIcons.layoutGrid),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Chip(
                        label: 'Todas',
                        selected: _f.category == null,
                        onTap: () => setState(() => _f = _f.copyWith(clearCategory: true)),
                      ),
                      for (final cat in mockCategories)
                        _Chip(
                          label: cat.label,
                          selected: _f.category == cat.label,
                          onTap: () => setState(() => _f = _f.copyWith(category: cat.label)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _SectionTitle('Avaliação', LucideIcons.star),
                  Wrap(
                    spacing: 8,
                    children: [
                      _Chip(label: 'Qualquer', selected: _f.minRating == 0, onTap: () => setState(() => _f = _f.copyWith(minRating: 0))),
                      for (final r in _ratingOptions)
                        _Chip(
                          label: '${r.toStringAsFixed(1)}+ ★',
                          selected: _f.minRating == r,
                          onTap: () => setState(() => _f = _f.copyWith(minRating: r)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _SectionTitle('Distância', LucideIcons.mapPin),
                  Wrap(
                    spacing: 8,
                    children: [
                      _Chip(label: 'Qualquer', selected: _f.maxDistanceKm == 0, onTap: () => setState(() => _f = _f.copyWith(maxDistanceKm: 0))),
                      for (final d in _distanceOptions)
                        _Chip(
                          label: 'Até ${d.toStringAsFixed(0)} km',
                          selected: _f.maxDistanceKm == d,
                          onTap: () => setState(() => _f = _f.copyWith(maxDistanceKm: d)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _SectionTitle('Faixa de preço', LucideIcons.wallet),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Chip(
                        label: 'Qualquer',
                        selected: _f.minPrice == 0 && _f.maxPrice == 0,
                        onTap: () => setState(() => _f = _f.copyWith(minPrice: 0, maxPrice: 0)),
                      ),
                      for (final range in _priceRanges)
                        _Chip(
                          label: range.label,
                          selected: _f.minPrice == range.min && _f.maxPrice == range.max && !(range.min == 0 && range.max == 0),
                          onTap: () => setState(() => _f = _f.copyWith(minPrice: range.min, maxPrice: range.max)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  _SectionTitle('Atendimento', LucideIcons.handshake),
                  Row(
                    children: [
                      Expanded(
                        child: _Toggle(
                          label: 'Presencial',
                          icon: LucideIcons.mapPinned,
                          value: _f.presencial,
                          onChanged: (v) => setState(() => _f = _f.copyWith(presencial: v)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Toggle(
                          label: 'Digital',
                          icon: LucideIcons.wifi,
                          value: _f.digital,
                          onChanged: (v) => setState(() => _f = _f.copyWith(digital: v)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _SwitchRow(
                    label: 'Apenas prestadores verificados',
                    icon: LucideIcons.badgeCheck,
                    value: _f.onlyVerified,
                    onChanged: (v) => setState(() => _f = _f.copyWith(onlyVerified: v)),
                  ),
                  _SwitchRow(
                    label: 'Apenas disponíveis agora',
                    icon: LucideIcons.circleCheck,
                    value: _f.onlyAvailable,
                    onChanged: (v) => setState(() => _f = _f.copyWith(onlyAvailable: v)),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(_f),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: Text(_f.isEmpty ? 'Aplicar' : 'Aplicar ${_f.activeCount} filtro(s)'),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final IconData icon;
  const _SectionTitle(this.text, this.icon);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(text, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? AppColors.primary : const Color(0xFFE5E7EB)),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodySmallMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _Toggle({required this.label, required this.icon, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: value ? AppColors.primary.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: value ? AppColors.primary : const Color(0xFFE5E7EB), width: value ? 1.5 : 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: value ? AppColors.primary : const Color(0xFF6B7280)),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.bodySmallMedium.copyWith(
                fontWeight: FontWeight.w800,
                color: value ? AppColors.primary : const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchRow({required this.label, required this.icon, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.mutedForeground),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
          Switch(
            value: value,
            activeColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
