import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/session_repository.dart';
import 'auth_text_field.dart';

/// Formulário de login — porta fiel da aba "login" em `AuthScreen`
/// no App.tsx: campos de e-mail/telefone e senha, "Esqueceu a senha?",
/// botão principal com gradiente azul, divisor "ou continue com" e
/// botões sociais (Google/Apple).
class LoginForm extends ConsumerStatefulWidget {
  final VoidCallback onSuccess;

  const LoginForm({super.key, required this.onSuccess});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _identifierCtrl = TextEditingController(text: 'joao.silva@email.com');
  final _passwordCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final name = await SessionRepository.instance.login(
      identifier: _identifierCtrl.text,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;
    // Atualiza o nome de exibição imediatamente — a Home (e qualquer
    // outra tela que dependa dele) reflete a mudança na hora, sem
    // precisar recarregar.
    await ref.read(currentUserProvider.notifier).setName(name);
    if (!mounted) return;
    setState(() => _loading = false);
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(label: 'E-mail ou telefone', controller: _identifierCtrl, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        AuthTextField(label: 'Senha', controller: _passwordCtrl, obscureText: true),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: Text('Esqueceu a senha?', style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.primary)),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: _loading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  )
                : Text('Entrar', style: AppTextStyles.button.copyWith(color: Colors.white)),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('ou continue com', style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF9CA3AF))),
            ),
            const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _SocialButton(label: 'Google', onTap: () {})),
            const SizedBox(width: 12),
            Expanded(child: _SocialButton(label: 'Apple', onTap: () {})),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SocialButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF374151),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label, style: AppTextStyles.bodyMediumMedium.copyWith(color: const Color(0xFF374151))),
    );
  }
}
