import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/models/address_data.dart';

/// Estado de carregamento da localização — usado pela Home/`MapScreen`
/// para mostrar o estado certo (carregando, negada, erro, ou já tem
/// coordenadas).
enum LocationStatus { loading, granted, denied, deniedForever, serviceDisabled, error }

/// Estado completo de localização (Sprint V3 — Módulo de Localização).
class LocationState {
  final LocationStatus status;
  final double? latitude;
  final double? longitude;

  /// Endereço legível (bairro/cidade), preenchido via geocodificação
  /// reversa depois de obter as coordenadas — usado no "pill" de
  /// localização atual da Home.
  final String? displayAddress;

  const LocationState({required this.status, this.latitude, this.longitude, this.displayAddress});

  const LocationState.initial() : this(status: LocationStatus.loading);

  bool get hasCoordinates => latitude != null && longitude != null;

  LocationState copyWith({LocationStatus? status, double? latitude, double? longitude, String? displayAddress}) {
    return LocationState(
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      displayAddress: displayAddress ?? this.displayAddress,
    );
  }
}

/// Controla permissão + captura da localização atual do usuário.
/// Chamado automaticamente ao entrar na Home (Sprint V3 — "Exibição da
/// localização atual na Home").
///
/// Fase futura (rastreamento em tempo real): `Geolocator.
/// getPositionStream()` já existe na própria biblioteca `geolocator` —
/// quando o rastreamento contínuo do prestador durante um atendimento
/// for implementado, ele se conecta aqui, sem trocar essa base.
class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(const LocationState.initial()) {
    // Dispara automaticamente assim que a Home lê este provider pela
    // primeira vez — mesmo padrão de `UserModeNotifier`/
    // `ThemeModeNotifier` (nenhuma tela precisa de `initState` só para
    // isso).
    requestAndFetch();
  }

  /// Solicita permissão (se necessário) e captura a posição atual.
  /// Retorna sem lançar exceção em qualquer cenário de negação/erro —
  /// o estado (`LocationStatus`) é quem carrega o resultado, para a UI
  /// decidir o que mostrar (nunca trava o app).
  Future<void> requestAndFetch() async {
    state = state.copyWith(status: LocationStatus.loading);

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      state = state.copyWith(status: LocationStatus.serviceDisabled);
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      state = state.copyWith(status: LocationStatus.denied);
      return;
    }
    if (permission == LocationPermission.deniedForever) {
      state = state.copyWith(status: LocationStatus.deniedForever);
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      state = LocationState(status: LocationStatus.granted, latitude: position.latitude, longitude: position.longitude);
      await _reverseGeocode(position.latitude, position.longitude);
    } catch (_) {
      state = state.copyWith(status: LocationStatus.error);
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return;
      final p = placemarks.first;
      final label = [p.subLocality, p.locality].where((s) => s != null && s.isNotEmpty).join(', ');
      state = state.copyWith(displayAddress: label.isNotEmpty ? label : p.locality);
    } catch (_) {
      // Geocodificação reversa é só cosmética (nome legível) — se
      // falhar, a Home continua funcionando normalmente com as
      // coordenadas já obtidas, só sem o texto do bairro/cidade.
    }
  }

  /// "Alteração manual da localização" — sobrescreve a posição sem
  /// depender do GPS (ex.: usuário escolheu um endereço na busca).
  void setManualLocation(AddressData address) {
    if (address.latitude == null || address.longitude == null) return;
    state = LocationState(
      status: LocationStatus.granted,
      latitude: address.latitude,
      longitude: address.longitude,
      displayAddress: [address.neighborhood, address.city].where((s) => s.isNotEmpty).join(', '),
    );
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) => LocationNotifier());
