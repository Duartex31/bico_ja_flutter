import 'enums.dart';
import 'review.dart';
import 'certification.dart';

/// Prestador de serviço — entidade central do app.
/// Equivalente a `interface Provider` em App.tsx.
class Provider {
  final int id;
  final String name;
  final String profession;
  final double rating;
  final int reviews;
  final String price;
  final String location;
  final String distance;

  /// Coordenadas reais do prestador (Sprint V3 — Módulo de
  /// Localização), usadas pelos marcadores no `MapScreen`. Opcional e
  /// nula por padrão — quando ausente, `LocationRepository` sintetiza
  /// uma coordenada de demonstração perto do usuário, determinística
  /// por `id`, para o mapa nunca ficar vazio nos dados mockados já
  /// existentes (que não tinham coordenadas antes desta sprint).
  final double? latitude;
  final double? longitude;
  final bool verified;
  final bool available;

  /// ID da foto no Unsplash (ex.: "1472099645785-5658abf4ff4e").
  /// Fase 1: mantém a mesma fonte de imagens do protótipo original.
  final String photo;

  final String bio;
  final int completedJobs;
  final String responseTime;
  final List<String> tags;
  final List<Review> reviewsList;
  final ServiceMode mode;
  final RatingBreakdown ratingBreakdown;
  final String coverPhotoId;
  final List<String> portfolioIds;
  final List<Certification> certifications;
  final List<String> serviceArea;
  final ProviderStatus status;

  /// Nível de reputação do prestador (Bronze/Prata/Ouro/Diamante/Rubi)
  /// — Sprint V4.1, item 5. Exibido via `LevelBadge` no perfil, cards,
  /// chat, propostas e histórico. Padrão `bronze` para não quebrar
  /// nenhum prestador mockado já existente que não informe o nível.
  final ProfessionalLevel level;

  /// Telefone de contato — usado apenas pelo botão "Ligar" (abre o
  /// discador nativo via `url_launcher`). Campo novo, não existe no
  /// protótipo original (que é uma demo web sem acesso a telefone).
  final String phone;

  const Provider({
    required this.id,
    required this.name,
    required this.profession,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.location,
    required this.distance,
    this.latitude,
    this.longitude,
    required this.verified,
    required this.available,
    required this.photo,
    required this.bio,
    required this.completedJobs,
    required this.responseTime,
    required this.tags,
    required this.mode,
    required this.ratingBreakdown,
    required this.status,
    required this.coverPhotoId,
    required this.portfolioIds,
    required this.certifications,
    required this.serviceArea,
    required this.phone,
    this.level = ProfessionalLevel.bronze,
    this.reviewsList = const [],
  });

  /// URL Unsplash equivalente ao helper `Ava`/imagens inline do TSX.
  /// `size` é o lado do quadrado em px (será multiplicado por 2 para retina).
  String avatarUrl({int size = 48}) =>
      'https://images.unsplash.com/photo-$photo?w=${size * 2}&h=${size * 2}&fit=crop&auto=format';

  String coverPhotoUrl({int width = 780, int height = 536}) =>
      'https://images.unsplash.com/photo-$coverPhotoId?w=$width&h=$height&fit=crop&auto=format';

  String portfolioUrl(String photoId, {int size = 220}) =>
      'https://images.unsplash.com/photo-$photoId?w=$size&h=$size&fit=crop&auto=format';

  /// Identificador amigável para a URL pública do perfil (slug) —
  /// derivado do nome. Ex.: "Ana Santos" → "ana-santos".
  String get profileSlug {
    final base = name.toLowerCase().trim();
    final map = {'á': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'ê': 'e', 'í': 'i', 'ó': 'o', 'ô': 'o', 'ú': 'u', 'ç': 'c'};
    var s = base.split('').map((c) => map[c] ?? c).join();
    s = s.replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    return '$s-$id';
  }

  /// URL pública do perfil (Sprint V4.2 — item 3). Estrutura preparada
  /// para a futura URL real do perfil na web; por ora aponta para o
  /// domínio institucional com o slug do prestador.
  String get publicProfileUrl => 'https://bicoja.app/p/$profileSlug';
}
