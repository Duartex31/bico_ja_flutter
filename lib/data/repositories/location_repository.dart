import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import '../models/provider.dart';

/// Repositório de localização (Sprint V3 — Módulo de Localização).
///
/// Centraliza cálculo de distância e a atribuição de coordenadas aos
/// prestadores mockados (que não tinham `latitude`/`longitude` antes
/// desta sprint) — assim o `MapScreen` sempre tem marcadores para
/// mostrar, sem depender de editar cada mock manualmente.
class LocationRepository {
  LocationRepository._();
  static final LocationRepository instance = LocationRepository._();

  /// Distância em quilômetros entre duas coordenadas — via
  /// `Geolocator.distanceBetween`, mesma fórmula usada por apps de
  /// mapa nativos.
  double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2) / 1000;
  }

  /// Coordenadas de um prestador para exibir no mapa. Se o `Provider`
  /// já tiver `latitude`/`longitude` reais, usa-as; senão, sintetiza um
  /// ponto próximo ao centro de referência (`centerLat`/`centerLng` —
  /// normalmente a localização atual do usuário), determinístico por
  /// `provider.id` (nada de `Random()`), então o mesmo prestador
  /// sempre aparece no mesmo lugar do mapa entre uma tela e outra.
  (double, double) coordinatesFor(Provider provider, {required double centerLat, required double centerLng}) {
    if (provider.latitude != null && provider.longitude != null) {
      return (provider.latitude!, provider.longitude!);
    }
    final angle = ((provider.id * 47) % 360) * (math.pi / 180);
    final radiusKm = 0.5 + (provider.id % 5) * 0.5; // 0.5km a 2.5km
    const kmPerDegreeLat = 110.574;
    final kmPerDegreeLng = 111.320 * math.cos(centerLat * math.pi / 180);
    final dLat = (radiusKm * math.cos(angle)) / kmPerDegreeLat;
    final dLng = (radiusKm * math.sin(angle)) / kmPerDegreeLng;
    return (centerLat + dLat, centerLng + dLng);
  }

  // ── Preparado para fases futuras (Sprint V3 — estrutura, sem
  // implementação real ainda) ──

  /// Cálculo de rota entre dois pontos. Fase futura: integrar com a
  /// Directions API do Google (`google_maps_flutter` só desenha o
  /// mapa/marcadores; o cálculo de rota real é um serviço HTTP à
  /// parte, que exige uma segunda chave de API habilitada no Google
  /// Cloud Console). Por ora, retorna `null` — o `MapScreen` desenha só
  /// uma linha reta (`Polyline`) entre os dois pontos como aproximação
  /// visual.
  Future<List<(double, double)>?> calculateRoute({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    return null;
  }

  /// Tempo estimado de chegada (ETA). Fase futura: também depende da
  /// Directions API (duração real considerando trânsito). Por ora,
  /// estima de forma simples a partir da distância em linha reta e uma
  /// velocidade média urbana (30 km/h), só para a UI ter algo a
  /// mostrar — não é uma previsão de trânsito real.
  Duration estimateEta({required double distanceKm, double avgSpeedKmh = 30}) {
    final hours = distanceKm / avgSpeedKmh;
    final minutes = (hours * 60).round().clamp(1, 999);
    return Duration(minutes: minutes);
  }
}
