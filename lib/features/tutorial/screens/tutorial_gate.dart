import 'package:flutter/material.dart';
import '../../../data/repositories/repositories.dart';
import 'app_tutorial_overlay.dart';

/// Envolve a primeira tela do app (Home) e exibe o tutorial geral por
/// cima dela apenas na PRIMEIRA vez que o usuário entra no aplicativo
/// (controlado por `SessionRepository.hasSeenTutorial`). Depois disso,
/// simplesmente mostra o filho normalmente.
class TutorialGate extends StatefulWidget {
  final Widget child;
  const TutorialGate({super.key, required this.child});

  @override
  State<TutorialGate> createState() => _TutorialGateState();
}

class _TutorialGateState extends State<TutorialGate> {
  bool _checked = false;
  bool _showTutorial = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final seen = await SessionRepository.instance.hasSeenTutorial();
    if (!mounted) return;
    setState(() {
      _checked = true;
      _showTutorial = !seen;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_checked && _showTutorial)
          Positioned.fill(
            child: AppTutorialOverlay(
              onFinished: () => setState(() => _showTutorial = false),
            ),
          ),
      ],
    );
  }
}
