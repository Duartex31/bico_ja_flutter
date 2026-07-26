import '../../core/utils/distance_utils.dart';
import '../../core/utils/price_utils.dart';
import '../mock/mock_providers.dart';
import '../models/enums.dart';
import '../models/provider.dart';
import '../models/search_filters.dart';

/// Repositório central de prestadores — único ponto de acesso aos dados
/// de `Provider` usado por `HomeScreen`, `SearchScreen`,
/// `ProviderDetailScreen` e `ServiceRequestScreen`.
///
/// Fase atual: lê de `mockProviders` (em memória). Fase futura (API
/// real): trocar apenas o corpo dos métodos por chamadas HTTP/Firestore
/// — a assinatura pública não muda, então nenhuma tela precisa ser
/// alterada quando o backend chegar.
class ProviderRepository {
  ProviderRepository._();
  static final ProviderRepository instance = ProviderRepository._();

  /// Todos os prestadores (cópia imutável — protege o mock de edição
  /// acidental por quem consome a lista).
  List<Provider> getAll() => List.unmodifiable(mockProviders);

  Provider? getById(int id) {
    for (final p in mockProviders) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Prestadores compatíveis com o modo atual do app (Remoto/Presencial),
  /// incluindo sempre os que atendem nos dois (`ServiceMode.ambos`).
  ///
  /// Correção de fidelidade: a versão anterior comparava `ServiceMode`
  /// diretamente com `AppMode` (`p.mode == appMode`), dois enums
  /// diferentes — a comparação nunca era verdadeira, então a lista
  /// "Perto de Você" da Home praticamente não filtrava por modo. Este
  /// método mapeia `AppMode` → `ServiceMode` corretamente.
  List<Provider> getByAppMode(AppMode appMode) {
    final matchingMode = appMode == AppMode.remoto ? ServiceMode.remoto : ServiceMode.presencial;
    return getAll().where((p) => p.mode == matchingMode || p.mode == ServiceMode.ambos).toList();
  }

  /// Busca por texto (nome/profissão/tag) + filtro opcional de
  /// modalidade — usado por `SearchScreen`.
  List<Provider> search({String query = '', ServiceMode? modeFilter}) {
    final q = query.trim().toLowerCase();
    return getAll().where((p) {
      final matchQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.profession.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q));

      final matchMode = modeFilter == null || p.mode == modeFilter || p.mode == ServiceMode.ambos;

      return matchQuery && matchMode;
    }).toList();
  }

  /// Busca avançada com todos os filtros do painel (Sprint V4.1 —
  /// item 2): categoria, avaliação mínima, distância, faixa de preço,
  /// verificados, disponibilidade e modalidade presencial/digital.
  List<Provider> searchWithFilters({String query = '', required SearchFilters filters}) {
    final q = query.trim().toLowerCase();
    final modeFilter = filters.modeFilter;

    return getAll().where((p) {
      final matchQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.profession.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q));

      final matchMode = modeFilter == null || p.mode == modeFilter || p.mode == ServiceMode.ambos;

      final matchCategory = filters.category == null ||
          p.profession.toLowerCase().contains(filters.category!.toLowerCase()) ||
          p.tags.any((t) => t.toLowerCase().contains(filters.category!.toLowerCase()));

      final matchRating = filters.minRating == 0 || p.rating >= filters.minRating;

      final matchDistance = filters.maxDistanceKm == 0 || parseDistanceKm(p.distance) <= filters.maxDistanceKm;

      final base = parseBasePrice(p.price);
      final matchMinPrice = filters.minPrice == 0 || base >= filters.minPrice;
      final matchMaxPrice = filters.maxPrice == 0 || base <= filters.maxPrice;

      final matchVerified = !filters.onlyVerified || p.verified;
      final matchAvailable = !filters.onlyAvailable || p.available;

      return matchQuery &&
          matchMode &&
          matchCategory &&
          matchRating &&
          matchDistance &&
          matchMinPrice &&
          matchMaxPrice &&
          matchVerified &&
          matchAvailable;
    }).toList();
  }

  /// Prestadores presenciais dentro de um raio (km) — usado pelo banner
  /// "Profissionais no Mapa" da Home. Fase GPS real: substituir
  /// `parseDistanceKm` por distância calculada a partir da localização
  /// real do usuário.
  int countNearby({required double radiusKm}) {
    return getAll().where((p) => p.mode != ServiceMode.remoto && parseDistanceKm(p.distance) <= radiusKm).length;
  }
}
