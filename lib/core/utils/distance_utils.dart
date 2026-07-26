/// Utilitário para interpretar o campo `distance` (texto, ex.: "1,2 km")
/// dos prestadores mockados.
///
/// Fase 1/2: os dados não têm coordenadas reais, então usamos o texto já
/// presente no mock. Fase 3 (GPS real): substituir por cálculo de
/// distância real via `geolocator` a partir da localização do usuário.
double parseDistanceKm(String distance) {
  final normalized = distance.replaceAll('km', '').trim().replaceAll(',', '.');
  return double.tryParse(normalized) ?? 99;
}
