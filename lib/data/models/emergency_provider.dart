import 'enums.dart';

/// Prestador listado na tela de Emergências (EMG_PROVIDERS).
/// Equivalente a `interface EmergencyProv`.
class EmergencyProvider {
  final int id;
  final String name;
  final String category; // id da categoria: "eletricista", "encanador", etc.
  final double rating;
  final int reviews;
  final double distKm;
  final int etaMin;
  final String priceCall;
  final String photo;
  final bool online;
  final int jobs;
  final ProviderStatus status;

  /// Telefone de contato — usado pelo botão "Chamar Agora" (Módulo 3),
  /// que abre o discador nativo via `url_launcher`. Mesmo padrão já
  /// usado em `Provider.phone`.
  final String phone;

  const EmergencyProvider({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.reviews,
    required this.distKm,
    required this.etaMin,
    required this.priceCall,
    required this.photo,
    required this.online,
    required this.jobs,
    required this.status,
    required this.phone,
  });

  String avatarUrl({int size = 100}) =>
      'https://images.unsplash.com/photo-$photo?w=${size * 2}&h=${size * 2}&fit=crop&auto=format';
}
