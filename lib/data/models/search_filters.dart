import 'enums.dart';

/// Critérios de filtro da busca (Sprint V4.1 — item 2). Reúne todos os
/// filtros pedidos: categoria, avaliação mínima, distância máxima,
/// faixa de preço, prestadores verificados, disponibilidade e
/// modalidade de atendimento (presencial/digital).
///
/// Imutável — cada alteração no painel de filtros gera uma nova
/// instância via `copyWith`, e a busca é refeita a partir dela.
class SearchFilters {
  /// Rótulo da categoria selecionada (ex.: "Elétrico"), ou `null` para
  /// "todas as categorias". Usa o mesmo rótulo das categorias unificadas
  /// (`mockCategories`).
  final String? category;

  /// Nota mínima (0 = qualquer). Ex.: 4.5 → só prestadores com nota ≥ 4,5.
  final double minRating;

  /// Distância máxima em km (0 = qualquer).
  final double maxDistanceKm;

  /// Faixa de preço (por hora/serviço) em R$. `maxPrice == 0` significa
  /// "sem teto".
  final double minPrice;
  final double maxPrice;

  /// Só prestadores com selo de verificado.
  final bool onlyVerified;

  /// Só prestadores disponíveis agora (`available == true`).
  final bool onlyAvailable;

  /// Atendimento presencial e/ou digital (remoto). Quando os dois são
  /// `true` (ou os dois `false`), não filtra por modalidade.
  final bool presencial;
  final bool digital;

  const SearchFilters({
    this.category,
    this.minRating = 0,
    this.maxDistanceKm = 0,
    this.minPrice = 0,
    this.maxPrice = 0,
    this.onlyVerified = false,
    this.onlyAvailable = false,
    this.presencial = false,
    this.digital = false,
  });

  static const empty = SearchFilters();

  /// Quantos filtros estão ativos — usado para o "badge" numérico ao
  /// lado do ícone de filtro.
  int get activeCount {
    var n = 0;
    if (category != null) n++;
    if (minRating > 0) n++;
    if (maxDistanceKm > 0) n++;
    if (minPrice > 0 || maxPrice > 0) n++;
    if (onlyVerified) n++;
    if (onlyAvailable) n++;
    if (presencial != digital) n++; // exatamente uma modalidade marcada
    return n;
  }

  bool get isEmpty => activeCount == 0;

  SearchFilters copyWith({
    String? category,
    bool clearCategory = false,
    double? minRating,
    double? maxDistanceKm,
    double? minPrice,
    double? maxPrice,
    bool? onlyVerified,
    bool? onlyAvailable,
    bool? presencial,
    bool? digital,
  }) {
    return SearchFilters(
      category: clearCategory ? null : (category ?? this.category),
      minRating: minRating ?? this.minRating,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      onlyVerified: onlyVerified ?? this.onlyVerified,
      onlyAvailable: onlyAvailable ?? this.onlyAvailable,
      presencial: presencial ?? this.presencial,
      digital: digital ?? this.digital,
    );
  }

  /// Converte a escolha de modalidade em `ServiceMode?` para a busca —
  /// `null` quando não deve filtrar por modo.
  ServiceMode? get modeFilter {
    if (presencial && !digital) return ServiceMode.presencial;
    if (digital && !presencial) return ServiceMode.remoto;
    return null;
  }
}
