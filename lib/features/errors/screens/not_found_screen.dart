import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Tela "Serviço não encontrado" — estado de erro genérico para
/// buscas/links sem resultado ou rotas inválidas. Além de reutilizável
/// manualmente, é registrada como `errorBuilder` do `GoRouter`
/// (`app_router.dart`), então qualquer rota desconhecida ou navegação
/// com dado inválido (ex.: `state.extra` nulo) cai aqui em vez de uma
/// tela de erro genérica do Flutter.
class NotFoundScreen extends StatelessWidget {
  final String? message;

  const NotFoundScreen({super.key, this.message});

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
                  child: const Icon(LucideIcons.fileQuestionMark, size: 42, color: AppColors.primary),
                ),
                const SizedBox(height: 24),
                Text('Serviço não encontrado', textAlign: TextAlign.center, style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Text(
                  message ?? 'O serviço ou profissional que você procura não está mais disponível.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.mutedForeground, height: 1.5),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(LucideIcons.arrowLeft, size: 16),
                    label: const Text('Voltar'),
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
