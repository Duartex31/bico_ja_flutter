import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/app_mode_provider.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/social_opportunity.dart';
import '../../../data/repositories/repositories.dart';
import '../../../features/auth/widgets/auth_text_field.dart';

/// Tela "Publicar" do módulo Social (Sprint V4) — formulário único
/// reaproveitado para os dois módulos: em Presencial pede também
/// localização; em Digital, esse campo simplesmente não aparece.
/// Campos: título, descrição, categoria, orçamento, prazo, imagens
/// (opcional), urgência, localização (só presencial).
class PostOpportunityScreen extends ConsumerStatefulWidget {
  final void Function(SocialOpportunity opportunity) onPublished;

  const PostOpportunityScreen({super.key, required this.onPublished});

  @override
  ConsumerState<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends ConsumerState<PostOpportunityScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _budgetMinCtrl = TextEditingController();
  final _budgetMaxCtrl = TextEditingController();
  final _deadlineCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  String? _category;
  bool _urgent = false;
  bool _publishing = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _budgetMinCtrl.dispose();
    _budgetMaxCtrl.dispose();
    _deadlineCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  double _parseMoney(String text) => double.tryParse(text.replaceAll(',', '.')) ?? 0;

  bool get _isValid =>
      _titleCtrl.text.trim().isNotEmpty &&
      _descCtrl.text.trim().isNotEmpty &&
      _category != null &&
      _budgetMinCtrl.text.trim().isNotEmpty &&
      _deadlineCtrl.text.trim().isNotEmpty;

  Future<void> _publish() async {
    if (!_isValid) return;
    setState(() => _publishing = true);
    await Future.delayed(const Duration(milliseconds: 600));
    final appMode = ref.read(appModeProvider);
    final userName = ref.read(currentUserProvider) ?? 'Você';

    final min = _parseMoney(_budgetMinCtrl.text);
    final maxRaw = _parseMoney(_budgetMaxCtrl.text);
    final max = maxRaw > 0 ? maxRaw : min;

    final opportunity = SocialRepository.instance.publish(
      clientName: userName,
      clientPhotoId: '1472099645785-5658abf4ff4e',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category!,
      budgetMin: min,
      budgetMax: max,
      deadline: _deadlineCtrl.text.trim(),
      mode: appMode,
      urgent: _urgent,
      location: appMode == AppMode.presencial ? _locationCtrl.text.trim() : null,
    );

    if (!mounted) return;
    setState(() => _publishing = false);
    widget.onPublished(opportunity);
  }

  @override
  Widget build(BuildContext context) {
    final appMode = ref.watch(appModeProvider);
    final isPresencial = appMode == AppMode.presencial;
    final categories = SocialRepository.instance.categoriesFor(appMode);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(isPresencial ? 'Publicar Serviço' : 'Publicar Projeto')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AuthTextField(label: 'Título', controller: _titleCtrl),
          const SizedBox(height: 16),
          Text('DESCRIÇÃO', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 6),
          TextField(
            controller: _descCtrl,
            maxLines: 4,
            style: AppTextStyles.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Descreva o que você precisa, com o máximo de detalhes...',
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            ),
          ),
          const SizedBox(height: 20),

          Text('CATEGORIA', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              final on = _category == cat.label;
              return GestureDetector(
                onTap: () => setState(() => _category = cat.label),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: on ? cat.foreground : cat.background,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cat.icon, size: 13, color: on ? Colors.white : cat.foreground),
                      const SizedBox(width: 6),
                      Text(cat.label, style: AppTextStyles.bodySmallMedium.copyWith(color: on ? Colors.white : cat.foreground, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(child: AuthTextField(label: 'Orçamento mín. (R\$)', controller: _budgetMinCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
              const SizedBox(width: 12),
              Expanded(child: AuthTextField(label: 'Orçamento máx. (R\$)', controller: _budgetMaxCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
            ],
          ),
          const SizedBox(height: 16),
          AuthTextField(label: 'Prazo (ex.: 7 dias, até 15/08)', controller: _deadlineCtrl),
          const SizedBox(height: 16),
          if (isPresencial) ...[
            AuthTextField(label: 'Localização', controller: _locationCtrl),
            const SizedBox(height: 16),
          ],

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(14)),
            child: SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              title: Text('Urgente', style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
              subtitle: Text('Aparece com destaque no feed para os profissionais.', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
              value: _urgent,
              activeThumbColor: AppColors.destructive,
              onChanged: (v) => setState(() => _urgent = v),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(LucideIcons.image, size: 14, color: AppColors.mutedForeground),
              const SizedBox(width: 6),
              Expanded(
                child: Text('Imagens (opcional) — em breve você poderá anexar fotos aqui.', style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
              ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isValid && !_publishing ? _publish : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isPresencial ? AppColors.secondary : AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: _publishing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(isPresencial ? 'Publicar Serviço' : 'Publicar Projeto'),
            ),
          ),
        ],
      ),
    );
  }
}
