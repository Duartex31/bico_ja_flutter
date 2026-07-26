import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Tela "Sem Internet" — estado de exibição para quando o app não
/// consegue se conectar. Reutilizável como rota cheia (ex.: um
/// interceptor de conectividade no futuro) ou embutida em qualquer
/// tela que precise mostrar esse estado, via `onRetry`.
class NoInternetScreen extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoInternetScreen({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(28)),
                  child: const Icon(LucideIcons.wifiOff, size: 42, color: AppColors.primary),
                ),
                const SizedBox(height: 24),
                Text('Sem conexão com a internet', textAlign: TextAlign.center, style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Text(
                  'Verifique sua conexão Wi-Fi ou dados móveis e tente novamente.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground, height: 1.5),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: onRetry ?? () => Navigator.of(context).maybePop(),
                    icon: const Icon(LucideIcons.refreshCw, size: 16),
                    label: const Text('Tentar novamente'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
