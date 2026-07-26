import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Tela "em construção" reutilizável para as abas da bottom nav que ainda
/// não foram implementadas nesta etapa (Buscar, Conversas, Carteira).
/// Mantém a identidade visual (cores, tipografia) mesmo estando vazia.
class TabPlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;

  const TabPlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(24)),
                child: Icon(icon, size: 32, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              Text(title, style: AppTextStyles.h2, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
