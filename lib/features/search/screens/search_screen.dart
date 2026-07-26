import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';
import '../../../data/models/search_filters.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/search_provider_card.dart';
import '../widgets/filter_chips_row.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/search_mode_filter.dart';

/// Aba "Buscar" — porta fiel de `SearchScreen` em App.tsx: campo de
/// busca por nome/profissão/tag, toggle de modalidade, chips de filtro
/// e a lista de resultados usando `SearchProviderCard`.
///
/// A busca em si é delegada ao `ProviderRepository` (mesma lógica de
/// filtro usada em outras telas fica num só lugar).
class SearchScreen extends StatefulWidget {
  final void Function(Provider provider) onOpenProvider;

  const SearchScreen({super.key, required this.onOpenProvider});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryCtrl = TextEditingController();
  String _query = '';
  String _activeFilter = 'Todos';
  SearchModeFilter _modeFilter = SearchModeFilter.todos;
  SearchFilters _filters = SearchFilters.empty;

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final result = await showFilterSheet(context, _filters);
    if (result != null) setState(() => _filters = result);
  }

  List<Provider> get _results {
    // Combina a modalidade do toggle (Todos/Presencial/Remoto) com o
    // painel de filtros avançados. Se o painel definir uma modalidade,
    // ela tem prioridade; senão, usa o toggle.
    SearchFilters effective = _filters;
    if (_filters.modeFilter == null) {
      switch (_modeFilter) {
        case SearchModeFilter.todos:
          break;
        case SearchModeFilter.presencial:
          effective = effective.copyWith(presencial: true);
        case SearchModeFilter.remoto:
          effective = effective.copyWith(digital: true);
      }
    }
    return ProviderRepository.instance.searchWithFilters(query: _query, filters: effective);
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Cabeçalho de busca ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Color(0x08000000), blurRadius: 6, offset: Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Buscar Serviços', style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.search, size: 16, color: Color(0xFF9CA3AF)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _queryCtrl,
                            onChanged: (v) => setState(() => _query = v),
                            style: AppTextStyles.bodyMedium,
                            decoration: const InputDecoration(
                              hintText: 'Serviço ou profissional...',
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_query.isNotEmpty)
                          GestureDetector(
                            onTap: () => setState(() {
                              _queryCtrl.clear();
                              _query = '';
                            }),
                            child: const Icon(LucideIcons.x, size: 15, color: Color(0xFF9CA3AF)),
                          ),
                        const SizedBox(width: 8),
                        // Ícone de filtro (item 2) — abre o painel completo
                        // de filtros. Mostra um badge com a quantidade de
                        // filtros ativos.
                        GestureDetector(
                          onTap: _openFilters,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: _filters.isEmpty ? AppColors.primary : AppColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(LucideIcons.slidersHorizontal, size: 16, color: Colors.white),
                              ),
                              if (!_filters.isEmpty)
                                Positioned(
                                  top: -4,
                                  right: -4,
                                  child: Container(
                                    width: 16,
                                    height: 16,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(color: Color(0xFFEF4444), shape: BoxShape.circle),
                                    child: Text('${_filters.activeCount}', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SearchModeFilterRow(value: _modeFilter, onChanged: (m) => setState(() => _modeFilter = m)),
                  const SizedBox(height: 12),
                  FilterChipsRow(active: _activeFilter, onChanged: (f) => setState(() => _activeFilter = f)),
                ],
              ),
            ),

            // ── Resultados ──
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  Text(
                    '${results.length} PROFISSIONAIS ENCONTRADOS',
                    style: AppTextStyles.overline,
                  ),
                  const SizedBox(height: 12),
                  for (final p in results) ...[
                    SearchProviderCard(provider: p, onTap: () => widget.onOpenProvider(p)),
                    const SizedBox(height: 12),
                  ],
                  if (results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Column(
                        children: [
                          const Icon(LucideIcons.searchX, size: 40, color: Color(0xFFD1D5DB)),
                          const SizedBox(height: 12),
                          Text('Nenhum profissional encontrado',
                              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
