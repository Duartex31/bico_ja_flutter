import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/app_mode_provider.dart';
import '../../../data/models/enums.dart';

/// Tela de escolha do modo do app: Remoto ou Presencial.
///
/// Porta fiel de `ModeSelectScreen` em App.tsx: fundo quase-preto, dois
/// cartões grandes (Remoto em azul com padrão de grade, Presencial em
/// verde com padrão de pontos), com efeito de destaque/encolhimento no
/// cartão não selecionado ao tocar.
class ModeSelectScreen extends ConsumerStatefulWidget {
  final void Function(AppMode mode) onSelect;

  const ModeSelectScreen({super.key, required this.onSelect});

  @override
  ConsumerState<ModeSelectScreen> createState() => _ModeSelectScreenState();
}

class _ModeSelectScreenState extends ConsumerState<ModeSelectScreen> {
  AppMode? _tapped;

  static const _remotoCats = ['Aulas', 'Programação', 'Design', 'Consultoria', 'Fotografia'];
  static const _presencialCats = ['Limpeza', 'Elétrico', 'Encanador', 'Pintura', 'Reformas'];

  Future<void> _pick(AppMode mode) async {
    setState(() => _tapped = mode);
    await Future.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;
    // Persiste a escolha no provider global (usado depois pela HomeScreen).
    await ref.read(appModeProvider.notifier).set(mode);
    widget.onSelect(mode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06090F),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Color(0x661652F0), blurRadius: 14, offset: Offset(0, 4)),
                        ],
                      ),
                      child: const Icon(LucideIcons.zap, size: 16, color: Color(0xFF1652F0)),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Bico Já',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -0.5),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'COMO QUER CONTRATAR HOJE?',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  children: [
                    Expanded(
                      child: _ModeCard(
                        mode: AppMode.remoto,
                        tapped: _tapped,
                        title: 'REMOTO',
                        subtitle: 'Serviços digitais · Online',
                        icon: LucideIcons.wifi,
                        categories: _remotoCats,
                        gradientDefault: const [Color(0xFF0A1628), Color(0xFF1652F0)],
                        gradientDimmed: const [Color(0xFF060A12), Color(0xFF0D2A7A)],
                        glowColor: const Color(0xFF1652F0),
                        onTap: () => _pick(AppMode.remoto),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: Container(height: 1, color: Colors.white.withValues(alpha: 0.08))),
                        Container(
                          width: 40,
                          height: 40,
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                          ),
                          child: Center(
                            child: Text('OU',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontWeight: FontWeight.w900, fontSize: 11)),
                          ),
                        ),
                        Expanded(child: Container(height: 1, color: Colors.white.withValues(alpha: 0.08))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _ModeCard(
                        mode: AppMode.presencial,
                        tapped: _tapped,
                        title: 'PRESENCIAL',
                        subtitle: 'Na sua cidade · Ao vivo',
                        icon: LucideIcons.mapPinned,
                        categories: _presencialCats,
                        gradientDefault: const [Color(0xFF041A0E), Color(0xFF00924A)],
                        gradientDimmed: const [Color(0xFF030E07), Color(0xFF065A2A)],
                        glowColor: const Color(0xFF00C850),
                        onTap: () => _pick(AppMode.presencial),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final AppMode mode;
  final AppMode? tapped;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> categories;
  final List<Color> gradientDefault;
  final List<Color> gradientDimmed;
  final Color glowColor;
  final VoidCallback onTap;

  const _ModeCard({
    required this.mode,
    required this.tapped,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.categories,
    required this.gradientDefault,
    required this.gradientDimmed,
    required this.glowColor,
    required this.onTap,
  });

  bool get _isSelected => tapped == mode;
  bool get _isOtherSelected => tapped != null && tapped != mode;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: _isOtherSelected ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _isOtherSelected ? 0.5 : 1.0,
          duration: const Duration(milliseconds: 250),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isOtherSelected ? gradientDimmed : gradientDefault,
              ),
              boxShadow: _isSelected
                  ? [
                      const BoxShadow(color: Colors.white, blurRadius: 0, spreadRadius: 3),
                      BoxShadow(color: glowColor.withValues(alpha: 0.6), blurRadius: 60, spreadRadius: 4),
                    ]
                  : [BoxShadow(color: glowColor.withValues(alpha: 0.35), blurRadius: 32, offset: const Offset(0, 8))],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glow central.
                Container(
                  width: 224,
                  height: 224,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [glowColor.withValues(alpha: 0.45), glowColor.withValues(alpha: 0.0)],
                    ),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                      ),
                      child: Icon(icon, size: 34, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 34,
                        letterSpacing: -1,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: categories.map((c) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                          ),
                          child: Text(c, style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11, fontWeight: FontWeight.w600)),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                Positioned(
                  bottom: 14,
                  right: 18,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Entrar', style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11, fontWeight: FontWeight.w700)),
                      Icon(LucideIcons.chevronRight, size: 13, color: Colors.white.withValues(alpha: 0.4)),
                    ],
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
