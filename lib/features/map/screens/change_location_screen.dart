import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/location_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/address_data.dart';
import '../../../features/auth/widgets/auth_text_field.dart';

/// "Alteração manual da localização" (Sprint V3) — para quando o
/// usuário não quer usar o GPS ou quer simular estar em outro
/// endereço. Converte o texto digitado em coordenadas via
/// geocodificação direta (`geocoding`) e atualiza o `locationProvider`,
/// a mesma fonte de verdade usada pela Home e pelo `MapScreen`.
class ChangeLocationScreen extends ConsumerStatefulWidget {
  const ChangeLocationScreen({super.key});

  @override
  ConsumerState<ChangeLocationScreen> createState() => _ChangeLocationScreenState();
}

class _ChangeLocationScreenState extends ConsumerState<ChangeLocationScreen> {
  final _streetCtrl = TextEditingController();
  final _neighborhoodCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _streetCtrl.dispose();
    _neighborhoodCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_cityCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Informe ao menos a cidade');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    final query = [_streetCtrl.text, _neighborhoodCtrl.text, _cityCtrl.text, _stateCtrl.text]
        .where((s) => s.trim().isNotEmpty)
        .join(', ');

    try {
      final locations = await locationFromAddress(query);
      if (locations.isEmpty) {
        setState(() {
          _loading = false;
          _error = 'Não conseguimos localizar esse endereço. Tente com mais detalhes.';
        });
        return;
      }
      final loc = locations.first;
      final address = AddressData(
        cep: '',
        street: _streetCtrl.text.trim(),
        number: '',
        complement: '',
        neighborhood: _neighborhoodCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        state: _stateCtrl.text.trim(),
        latitude: loc.latitude,
        longitude: loc.longitude,
      );
      ref.read(locationProvider.notifier).setManualLocation(address);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      setState(() {
        _loading = false;
        _error = 'Não foi possível localizar esse endereço agora. Verifique sua conexão e tente novamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Alterar Localização')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Icon(LucideIcons.mapPin, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Informe o endereço que você quer usar como sua localização atual.',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AuthTextField(label: 'Rua', controller: _streetCtrl),
          const SizedBox(height: 16),
          AuthTextField(label: 'Bairro', controller: _neighborhoodCtrl),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(flex: 2, child: AuthTextField(label: 'Cidade', controller: _cityCtrl)),
              const SizedBox(width: 12),
              Expanded(child: AuthTextField(label: 'Estado', controller: _stateCtrl)),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.destructive)),
          ],
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _confirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Confirmar Localização'),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () async {
              await ref.read(locationProvider.notifier).requestAndFetch();
              if (mounted) Navigator.of(context).pop();
            },
            icon: const Icon(LucideIcons.locateFixed, size: 16),
            label: const Text('Usar minha localização atual (GPS)'),
          ),
        ],
      ),
    );
  }
}
