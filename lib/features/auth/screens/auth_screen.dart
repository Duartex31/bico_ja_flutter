import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/login_form.dart';
import '../widgets/register_form.dart';

enum _AuthTab { login, register }

/// Tela de Autenticação — porta fiel de `AuthScreen` em App.tsx:
/// cabeçalho com gradiente azul, logo, título, e um seletor "Entrar"/
/// "Cadastrar" estilo pílula. O corpo troca entre `LoginForm` e
/// `RegisterForm` (que já contém a escolha Cliente/Profissional).
class AuthScreen extends StatefulWidget {
  final VoidCallback onDone;

  const AuthScreen({super.key, required this.onDone});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  _AuthTab _tab = _AuthTab.login;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Cabeçalho com gradiente ──
              Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-0.6, -1),
                    end: Alignment(0.6, 1),
                    colors: [Color(0xFF1652F0), Color(0xFF0F3F9E)],
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: Color(0x40000000), blurRadius: 30, offset: Offset(0, 12)),
                        ],
                      ),
                      child: const Icon(LucideIcons.zap, size: 28, color: AppColors.primary),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Bico Já',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(color: Colors.white, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Serviços rápidos, profissionais confiáveis',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.6)),
                    ),
                    const SizedBox(height: 20),

                    // Seletor Entrar / Cadastrar.
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: _TabButton(label: 'Entrar', selected: _tab == _AuthTab.login, onTap: () => setState(() => _tab = _AuthTab.login))),
                          Expanded(child: _TabButton(label: 'Cadastrar', selected: _tab == _AuthTab.register, onTap: () => setState(() => _tab = _AuthTab.register))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Corpo (formulário) ──
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _tab == _AuthTab.login
                      ? LoginForm(key: const ValueKey('login'), onSuccess: widget.onDone)
                      : RegisterForm(key: const ValueKey('register'), onSuccess: widget.onDone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMediumMedium.copyWith(
            color: selected ? AppColors.primary : Colors.white.withValues(alpha: 0.75),
          ),
        ),
      ),
    );
  }
}
