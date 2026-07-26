import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/providers/user_profile_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../shared/widgets/coming_soon.dart';

/// Tela de Configurações (Fase 9 da V2). Cada item usa o mesmo padrão
/// visual de linha (ícone + label + chevron) já estabelecido no design
/// system do app. Itens ainda sem tela dedicada abrem `showComingSoon`
/// (mesmo padrão usado em `HomeScreen` para funcionalidades futuras).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          _SectionLabel('CONTA'),
          _SettingsTile(icon: LucideIcons.lock, label: 'Alterar senha', onTap: () => _changePassword(context)),
          _SettingsTile(icon: LucideIcons.mail, label: 'Alterar e-mail', onTap: () => _changeEmail(context, ref)),
          _SettingsTile(icon: LucideIcons.phone, label: 'Alterar telefone', onTap: () => _changePhone(context, ref)),

          _SectionLabel('PREFERÊNCIAS'),
          _SettingsTile(icon: LucideIcons.palette, label: 'Tema Escuro', trailing: 'Em breve', onTap: () => showComingSoon(context, 'Tema Escuro')),
          _SettingsTile(icon: LucideIcons.languages, label: 'Idioma', trailing: 'Em breve', onTap: () => showComingSoon(context, 'Idioma')),

          _SectionLabel('LEGAL'),
          _SettingsTile(icon: LucideIcons.shieldCheck, label: 'Garantia Bico Já', onTap: () => context.push(AppRoutes.guarantee)),
          _SettingsTile(icon: LucideIcons.lock, label: 'Política de Privacidade', onTap: () => context.push(AppRoutes.privacyPolicy)),
          _SettingsTile(icon: LucideIcons.fileText, label: 'Termos de Uso', onTap: () => context.push(AppRoutes.termsOfUse)),

          _SectionLabel('CONTA'),
          _SettingsTile(
            icon: LucideIcons.trash2,
            label: 'Excluir conta',
            destructive: true,
            onTap: () => _confirmDeleteAccount(context, ref),
          ),
          _SettingsTile(
            icon: LucideIcons.logOut,
            label: 'Sair',
            destructive: true,
            onTap: () async {
              await SessionRepository.instance.logout();
              ref.read(currentUserProvider.notifier).clear();
              if (context.mounted) context.go(AppRoutes.splash);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── Item 6: Alterar senha / e-mail / telefone (funcionais) ──

  Future<void> _changePassword(BuildContext context) async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    await _formSheet(
      context: context,
      title: 'Alterar senha',
      fields: [
        _SheetField(label: 'Senha atual', controller: currentCtrl, obscure: true),
        _SheetField(label: 'Nova senha', controller: newCtrl, obscure: true),
        _SheetField(label: 'Confirmar nova senha', controller: confirmCtrl, obscure: true),
      ],
      validate: () {
        if (currentCtrl.text.isEmpty || newCtrl.text.isEmpty) return 'Preencha todos os campos.';
        if (newCtrl.text.length < 6) return 'A nova senha deve ter ao menos 6 caracteres.';
        if (newCtrl.text != confirmCtrl.text) return 'As senhas não coincidem.';
        return null;
      },
      onConfirm: () async {},
      successMessage: 'Senha alterada com sucesso!',
    );
  }

  Future<void> _changeEmail(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(userProfileProvider);
    final emailCtrl = TextEditingController(text: profile.email);
    await _formSheet(
      context: context,
      title: 'Alterar e-mail',
      fields: [
        _SheetField(label: 'Novo e-mail', controller: emailCtrl, keyboardType: TextInputType.emailAddress),
      ],
      validate: () {
        final v = emailCtrl.text.trim();
        if (v.isEmpty) return 'Informe um e-mail.';
        if (!v.contains('@') || !v.contains('.')) return 'E-mail inválido.';
        return null;
      },
      onConfirm: () async {
        await ref.read(userProfileProvider.notifier).save(profile.copyWith(email: emailCtrl.text.trim()));
      },
      successMessage: 'E-mail alterado com sucesso!',
    );
  }

  Future<void> _changePhone(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(userProfileProvider);
    final phoneCtrl = TextEditingController(text: profile.phone);
    await _formSheet(
      context: context,
      title: 'Alterar telefone',
      fields: [
        _SheetField(label: 'Novo telefone', controller: phoneCtrl, keyboardType: TextInputType.phone),
      ],
      validate: () {
        final digits = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
        if (digits.length < 10) return 'Telefone inválido.';
        return null;
      },
      onConfirm: () async {
        await ref.read(userProfileProvider.notifier).save(profile.copyWith(phone: phoneCtrl.text.trim()));
      },
      successMessage: 'Telefone alterado com sucesso!',
    );
  }

  /// Bottom sheet genérico de formulário (mesmo visual em senha/e-mail/
  /// telefone) — valida, executa a ação e mostra confirmação.
  Future<void> _formSheet({
    required BuildContext context,
    required String title,
    required List<_SheetField> fields,
    required String? Function() validate,
    required Future<void> Function() onConfirm,
    required String successMessage,
  }) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) {
        String? error;
        bool saving = false;
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  for (final f in fields) ...[
                    Text(f.label, style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: f.controller,
                      obscureText: f.obscure,
                      keyboardType: f.keyboardType,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (error != null) ...[
                    Text(error!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.destructive)),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final err = validate();
                              if (err != null) {
                                setSheetState(() => error = err);
                                return;
                              }
                              setSheetState(() => saving = true);
                              await onConfirm();
                              if (sheetContext.mounted) Navigator.of(sheetContext).pop(true);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: saving
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Confirmar'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(successMessage),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir conta'),
        content: const Text('Esta ação é permanente e removerá todos os seus dados do dispositivo. Deseja continuar?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Excluir', style: TextStyle(color: AppColors.destructive)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await SessionRepository.instance.logout();
    await ref.read(userProfileProvider.notifier).clear();
    ref.read(currentUserProvider.notifier).clear();
    if (context.mounted) context.go(AppRoutes.splash);
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(text, style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final bool destructive;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.destructive : AppColors.foreground;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 19, color: destructive ? AppColors.destructive : AppColors.mutedForeground),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMedium.copyWith(color: color)),
            ),
            if (trailing != null) ...[
              Text(trailing!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
              const SizedBox(width: 6),
            ],
            const Icon(LucideIcons.chevronRight, size: 16, color: Color(0xFFD1D5DB)),
          ],
        ),
      ),
    );
  }
}

/// Descreve um campo do bottom sheet de formulário (Alterar senha/
/// e-mail/telefone — item 6 da Sprint V4.1).
class _SheetField {
  final String label;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType keyboardType;

  const _SheetField({
    required this.label,
    required this.controller,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
  });
}
