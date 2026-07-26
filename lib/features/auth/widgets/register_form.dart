import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';
import '../../../data/repositories/session_repository.dart';
import 'auth_text_field.dart';

/// Formulário de cadastro — porta fiel da aba "register" em `AuthScreen`
/// no App.tsx: toggle "Sou Cliente" / "Sou Prestador" no topo, campos
/// (nome, e-mail, WhatsApp, + profissão se for prestador, senha) e botão
/// final cuja cor muda conforme o papel escolhido (azul para cliente,
/// verde para prestador).
class RegisterForm extends ConsumerStatefulWidget {
  final VoidCallback onSuccess;

  const RegisterForm({super.key, required this.onSuccess});

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  UserRole _role = UserRole.cliente;
  bool _loading = false;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _professionCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool get _isProvider => _role == UserRole.prestador;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _whatsappCtrl.dispose();
    _professionCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final name = await SessionRepository.instance.register(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      role: _role,
    );
    if (!mounted) return;
    // Atualiza o nome de exibição imediatamente — mesma lógica do login.
    await ref.read(currentUserProvider.notifier).setName(name);
    if (!mounted) return;
    setState(() => _loading = false);
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final roleColor = _isProvider ? AppColors.secondary : AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Toggle "Sou Cliente" / "Sou Prestador".
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: UserRole.values.map((role) {
              final selected = role == _role;
              final color = role == UserRole.prestador ? AppColors.secondary : AppColors.primary;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _role = role),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: selected
                          ? const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 1))]
                          : null,
                    ),
                    child: Text(
                      role.label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMediumMedium.copyWith(
                        color: selected ? color : AppColors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        AuthTextField(label: 'Nome completo', controller: _nameCtrl),
        const SizedBox(height: 16),
        AuthTextField(label: 'E-mail', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        AuthTextField(label: 'WhatsApp', controller: _whatsappCtrl, keyboardType: TextInputType.phone),

        // Campo extra só para prestadores — com animação de entrada/saída.
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: _isProvider
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: AuthTextField(label: 'Profissão / Serviço', controller: _professionCtrl),
                )
              : const SizedBox.shrink(),
        ),

        const SizedBox(height: 16),
        AuthTextField(label: 'Senha', controller: _passwordCtrl, obscureText: true),
        const SizedBox(height: 20),

        SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: _loading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: roleColor,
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
                : Text('Criar Conta Grátis', style: AppTextStyles.button.copyWith(color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
