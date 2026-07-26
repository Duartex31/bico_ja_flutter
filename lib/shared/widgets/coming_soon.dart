import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Feedback padrão para toques em funcionalidades que ainda não foram
/// implementadas nesta etapa da conversão (ex.: EmergenciesScreen,
/// ProviderDetailScreen, NearbyMapScreen — chegam nas próximas etapas).
///
/// Evita links quebrados/crashes enquanto o app é construído tela a tela.
void showComingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('$feature chega em breve 🚧'),
        backgroundColor: AppColors.foreground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
}
