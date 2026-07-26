import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart' as models;
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';

/// Tela completa de mapa (Sprint V3 — Módulo de Localização):
/// localização atual do cliente, marcadores dos prestadores próximos
/// (com distância), e um círculo mostrando o raio de busca. Usa o
/// `GoogleMap` nativo (`google_maps_flutter`) — precisa de uma chave de
/// API válida configurada em `AndroidManifest.xml`/`AppDelegate.swift`
/// para os tiles do mapa carregarem de verdade num dispositivo.
class MapScreen extends ConsumerStatefulWidget {
  final void Function(models.Provider provider) onOpenProvider;

  const MapScreen({super.key, required this.onOpenProvider});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;
  models.Provider? _selected;
  double _selectedDistanceKm = 0;

  static const _radiusKm = 5.0;
  // São Paulo (Pinheiros) — mesmo centro de referência já usado nos
  // dados mockados de distância do restante do app.
  static const _fallbackLat = -23.5629;
  static const _fallbackLng = -46.6946;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _selectProvider(models.Provider p, double distanceKm) {
    setState(() {
      _selected = p;
      _selectedDistanceKm = distanceKm;
    });
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationProvider);
    final centerLat = location.latitude ?? _fallbackLat;
    final centerLng = location.longitude ?? _fallbackLng;

    final locationRepo = LocationRepository.instance;
    final providers = ProviderRepository.instance.getAll();

    final markers = <Marker>{};
    for (final p in providers) {
      final (lat, lng) = locationRepo.coordinatesFor(p, centerLat: centerLat, centerLng: centerLng);
      final distanceKm = locationRepo.distanceKm(centerLat, centerLng, lat, lng);
      markers.add(
        Marker(
          markerId: MarkerId('provider_${p.id}'),
          position: LatLng(lat, lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(title: p.name, snippet: p.profession),
          onTap: () => _selectProvider(p, distanceKm),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Mapa de Profissionais')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: LatLng(centerLat, centerLng), zoom: 13.5),
            onMapCreated: (controller) => _mapController = controller,
            markers: markers,
            circles: {
              Circle(
                circleId: const CircleId('radius'),
                center: LatLng(centerLat, centerLng),
                radius: _radiusKm * 1000,
                fillColor: AppColors.primary.withValues(alpha: 0.08),
                strokeColor: AppColors.primary.withValues(alpha: 0.4),
                strokeWidth: 1,
              ),
            },
            myLocationEnabled: location.hasCoordinates,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),

          // Indicador de carregamento/permissão negada sobre o mapa.
          if (location.status == LocationStatus.loading)
            const Positioned(top: 16, left: 0, right: 0, child: Center(child: _StatusPill(icon: LucideIcons.locateFixed, label: 'Obtendo sua localização...'))),
          if (location.status == LocationStatus.denied || location.status == LocationStatus.deniedForever)
            const Positioned(
              top: 16,
              left: 20,
              right: 20,
              child: _StatusPill(
                icon: LucideIcons.mapPinOff,
                label: 'Permissão de localização negada — mostrando uma região de referência.',
              ),
            ),

          // Botão "minha localização".
          Positioned(
            right: 16,
            bottom: _selected != null ? 190 : 24,
            child: FloatingActionButton(
              heroTag: 'my_location',
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () async {
                await ref.read(locationProvider.notifier).requestAndFetch();
                final s = ref.read(locationProvider);
                if (s.hasCoordinates) {
                  _mapController?.animateCamera(CameraUpdate.newLatLng(LatLng(s.latitude!, s.longitude!)));
                }
              },
              child: const Icon(LucideIcons.locateFixed, color: AppColors.primary),
            ),
          ),

          // Card do prestador selecionado.
          if (_selected != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: _SelectedProviderCard(
                provider: _selected!,
                distanceKm: _selectedDistanceKm,
                onTap: () => widget.onOpenProvider(_selected!),
                onClose: () => setState(() => _selected = null),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatusPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 8),
          Flexible(child: Text(label, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _SelectedProviderCard extends StatelessWidget {
  final models.Provider provider;
  final double distanceKm;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _SelectedProviderCard({required this.provider, required this.distanceKm, required this.onTap, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final eta = LocationRepository.instance.estimateEta(distanceKm: distanceKm);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 12, offset: Offset(0, 4))],
          ),
          child: Row(
            children: [
              AvatarWidget(photoId: provider.photo, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(provider.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
                    Text(provider.profession, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(LucideIcons.mapPin, size: 12, color: AppColors.mutedForeground),
                        const SizedBox(width: 3),
                        Text('${distanceKm.toStringAsFixed(1)} km', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
                        const SizedBox(width: 10),
                        Icon(LucideIcons.clock, size: 12, color: AppColors.mutedForeground),
                        const SizedBox(width: 3),
                        Text('~${eta.inMinutes} min', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: const Padding(padding: EdgeInsets.all(4), child: Icon(LucideIcons.x, size: 16, color: Color(0xFFD1D5DB))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
