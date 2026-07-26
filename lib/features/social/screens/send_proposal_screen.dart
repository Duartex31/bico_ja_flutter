import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/providers/user_profile_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/repositories/repositories.dart';
import '../../../features/auth/widgets/auth_text_field.dart';

/// Tela "Enviar Proposta" (Sprint V4) — o prestador informa valor,
/// prazo, mensagem, e pode anexar o portfólio já cadastrado no perfil
/// (`UserProfile.portfolioPaths`, sem duplicar upload).
class SendProposalScreen extends ConsumerStatefulWidget {
  final int opportunityId;
  final VoidCallback onSent;

  const SendProposalScreen({super.key, required this.opportunityId, required this.onSent});

  @override
  ConsumerState<SendProposalScreen> createState() => _SendProposalScreenState();
}

class _SendProposalScreenState extends ConsumerState<SendProposalScreen> {
  final _amountCtrl = TextEditingController();
  final _deadlineCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _attachPortfolio = false;
  bool _sending = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _deadlineCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  bool get _isValid => _amountCtrl.text.trim().isNotEmpty && _deadlineCtrl.text.trim().isNotEmpty && _messageCtrl.text.trim().isNotEmpty;

  Future<void> _send() async {
    if (!_isValid) return;
    setState(() => _sending = true);
    await Future.delayed(const Duration(milliseconds: 600));

    final userName = ref.read(currentUserProvider) ?? 'Você';
    final profile = ref.read(userProfileProvider);

    SocialRepository.instance.sendProposal(
      opportunityId: widget.opportunityId,
      providerName: userName,
      providerPhotoId: '1507003211169-0a1dd7228f2d',
      providerLevel: profile.level,
      amount: double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0,
      deadline: _deadlineCtrl.text.trim(),
      message: _messageCtrl.text.trim(),
      hasPortfolioAttached: _attachPortfolio && profile.portfolioPaths.isNotEmpty,
    );

    if (!mounted) return;
    setState(() => _sending = false);
    widget.onSent();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final hasPortfolio = profile.portfolioPaths.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Enviar Proposta')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AuthTextField(label: 'Valor proposto (R\$)', controller: _amountCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 16),
          AuthTextField(label: 'Prazo de entrega', controller: _deadlineCtrl),
          const SizedBox(height: 20),
          Text('MENSAGEM', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 6),
          TextField(
            controller: _messageCtrl,
            maxLines: 5,
            style: AppTextStyles.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Apresente sua experiência e como pretende executar o serviço...',
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(14)),
            child: SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              title: Text('Anexar portfólio', style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
              subtitle: Text(
                hasPortfolio ? '${profile.portfolioPaths.length} imagem(ns) do seu perfil.' : 'Você ainda não tem portfólio no perfil.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
              ),
              value: _attachPortfolio && hasPortfolio,
              activeThumbColor: AppColors.primary,
              onChanged: hasPortfolio ? (v) => setState(() => _attachPortfolio = v) : null,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isValid && !_sending ? _send : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: _sending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Enviar Proposta'),
            ),
          ),
        ],
      ),
    );
  }
}
