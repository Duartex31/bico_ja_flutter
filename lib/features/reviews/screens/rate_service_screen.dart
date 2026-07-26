import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/provider.dart';
import '../../../data/models/service_order.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/avatar.dart';

/// Tela de Avaliação do serviço (Sprint V4.1 — item 4). Aberta após um
/// serviço ser finalizado, permite ao Cliente avaliar o prestador com:
/// - uma nota geral em estrelas (★★★★★);
/// - notas por critério: Qualidade, Comunicação, Pontualidade e
///   Custo-benefício;
/// - "Recomendaria novamente" (sim/não);
/// - um comentário opcional.
///
/// Ao enviar, registra a avaliação (`ReviewRepository`) e marca o
/// pedido como avaliado (`ServiceOrderRepository.markReviewed`), para
/// não avaliar o mesmo serviço duas vezes.
class RateServiceScreen extends StatefulWidget {
  /// Pedido sendo avaliado. Opcional: quando a avaliação é aberta pelo
  /// Perfil do Profissional (item 2), não há um pedido específico — nesse
  /// caso passa-se `provider` diretamente.
  final ServiceOrder? order;
  final Provider? provider;
  final VoidCallback onSubmitted;

  const RateServiceScreen({super.key, this.order, this.provider, required this.onSubmitted})
      : assert(order != null || provider != null, 'Informe um order ou um provider');

  /// Prestador sendo avaliado (do pedido ou avulso).
  Provider get target => order?.provider ?? provider!;

  @override
  State<RateServiceScreen> createState() => _RateServiceScreenState();
}

class _RateServiceScreenState extends State<RateServiceScreen> {
  int _overall = 0;
  int _quality = 0;
  int _communication = 0;
  int _punctuality = 0;
  int _costBenefit = 0;
  bool _recommend = true;
  final _commentCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit => _overall > 0 && _quality > 0 && _communication > 0 && _punctuality > 0 && _costBenefit > 0;

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() => _saving = true);
    final order = widget.order;
    if (order != null) {
      ReviewRepository.instance.submitReview(
        order: order,
        overall: _overall,
        quality: _quality.toDouble(),
        communication: _communication.toDouble(),
        punctuality: _punctuality.toDouble(),
        costBenefit: _costBenefit.toDouble(),
        recommendsAgain: _recommend,
        comment: _commentCtrl.text.trim(),
      );
      ServiceOrderRepository.instance.markReviewed(order.id);
    } else {
      ReviewRepository.instance.submitReviewForProvider(
        provider: widget.provider!,
        overall: _overall,
        quality: _quality.toDouble(),
        communication: _communication.toDouble(),
        punctuality: _punctuality.toDouble(),
        costBenefit: _costBenefit.toDouble(),
        recommendsAgain: _recommend,
        comment: _commentCtrl.text.trim(),
      );
    }
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Avaliação enviada. Obrigado!'),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    widget.onSubmitted();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.target;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Avaliar serviço')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Cabeçalho com prestador + serviço.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
            child: Row(
              children: [
                AvatarWidget(photoId: p.photo, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
                      Text(widget.order?.service ?? p.profession, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Nota geral.
          Center(child: Text('Como foi o serviço?', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900))),
          const SizedBox(height: 12),
          _StarRow(value: _overall, size: 40, onChanged: (v) => setState(() => _overall = v)),
          const SizedBox(height: 28),

          Text('Avalie por critério', style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          _CriteriaRow(label: 'Qualidade', value: _quality, onChanged: (v) => setState(() => _quality = v)),
          _CriteriaRow(label: 'Comunicação', value: _communication, onChanged: (v) => setState(() => _communication = v)),
          _CriteriaRow(label: 'Pontualidade', value: _punctuality, onChanged: (v) => setState(() => _punctuality = v)),
          _CriteriaRow(label: 'Custo-benefício', value: _costBenefit, onChanged: (v) => setState(() => _costBenefit = v)),
          const SizedBox(height: 20),

          // Recomendaria novamente.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3F4F6))),
            child: Row(
              children: [
                Icon(LucideIcons.thumbsUp, size: 18, color: _recommend ? AppColors.secondary : AppColors.mutedForeground),
                const SizedBox(width: 12),
                Expanded(child: Text('Recomendaria novamente', style: AppTextStyles.bodyMedium)),
                Switch(
                  value: _recommend,
                  activeColor: AppColors.secondary,
                  onChanged: (v) => setState(() => _recommend = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text('Comentário (opcional)', style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          TextField(
            controller: _commentCtrl,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Conte como foi a experiência...',
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: (_canSubmit && !_saving) ? _submit : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFD1D5DB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Enviar avaliação'),
            ),
          ),
          if (!_canSubmit) ...[
            const SizedBox(height: 8),
            Center(child: Text('Dê a nota geral e todos os critérios para enviar.', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground))),
          ],
        ],
      ),
    );
  }
}

class _CriteriaRow extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  const _CriteriaRow({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          _StarRow(value: value, size: 22, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  final int value;
  final double size;
  final ValueChanged<int> onChanged;
  const _StarRow({required this.value, required this.size, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final filled = i < value;
        return GestureDetector(
          onTap: () => onChanged(i + 1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              filled ? LucideIcons.star : LucideIcons.star,
              size: size,
              color: filled ? const Color(0xFFFBBF24) : const Color(0xFFD1D5DB),
            ),
          ),
        );
      }),
    );
  }
}
