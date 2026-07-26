import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/user_profile_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/address_data.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/provider.dart' as models;
import '../../../data/repositories/repositories.dart';
import '../../../features/auth/widgets/auth_text_field.dart';
import '../../../shared/widgets/avatar.dart';
import '../widgets/date_selector.dart';
import '../widgets/mode_selector.dart';
import '../widgets/price_summary.dart';
import '../widgets/request_success_view.dart';
import '../widgets/time_selector.dart';

/// Tela "Solicitar Serviço" — porta fiel de `ServiceRequestScreen` em
/// App.tsx: card do prestador, modalidade, data, horário, descrição,
/// endereço do atendimento (Módulo 1), resumo com a taxa do app e
/// confirmação (com estado de sucesso).
///
/// Ao confirmar, cria uma `ServiceRequestTicket` de verdade via
/// `ServiceRequestRepository` (Módulo 1) — o prestador passa a
/// enxergá-la em `MyRequestsScreen` para Aceitar/Recusar/Negociar/
/// Cancelar.
class ServiceRequestScreen extends ConsumerStatefulWidget {
  final models.Provider provider;
  final VoidCallback onTrackInChat;

  const ServiceRequestScreen({super.key, required this.provider, required this.onTrackInChat});

  @override
  ConsumerState<ServiceRequestScreen> createState() => _ServiceRequestScreenState();
}

class _ServiceRequestScreenState extends ConsumerState<ServiceRequestScreen> {
  late String _selDate = DateSelector.days[1].split(' ')[0]; // "14/06" (igual ao original)
  String _selTime = '09:00';
  late AppMode _selMode = widget.provider.mode == ServiceMode.remoto ? AppMode.remoto : AppMode.presencial;
  final _descCtrl = TextEditingController();
  bool _done = false;

  // Módulo 1 — Endereço do atendimento.
  late final TextEditingController _cepCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _numberCtrl;
  late final TextEditingController _neighborhoodCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;

  @override
  void initState() {
    super.initState();
    // Pré-preenche com o endereço salvo no perfil (Fase 1), se houver —
    // o usuário pode ajustar antes de confirmar.
    final profile = ref.read(userProfileProvider);
    _cepCtrl = TextEditingController(text: profile.zipCode);
    _streetCtrl = TextEditingController();
    _numberCtrl = TextEditingController();
    _neighborhoodCtrl = TextEditingController();
    _cityCtrl = TextEditingController(text: profile.city);
    _stateCtrl = TextEditingController(text: profile.state);
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _cepCtrl.dispose();
    _streetCtrl.dispose();
    _numberCtrl.dispose();
    _neighborhoodCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    super.dispose();
  }

  void _confirm() {
    final address = AddressData(
      cep: _cepCtrl.text.trim(),
      street: _streetCtrl.text.trim(),
      number: _numberCtrl.text.trim(),
      complement: '',
      neighborhood: _neighborhoodCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
    );

    // Módulo 1: cria a solicitação de verdade — o prestador passa a
    // vê-la em "Novas Solicitações" (`MyRequestsScreen`) para decidir.
    ServiceRequestRepository.instance.create(
      provider: widget.provider,
      service: widget.provider.profession,
      description: _descCtrl.text.trim(),
      mode: _selMode,
      date: _selDate,
      time: _selTime,
      address: address,
    );

    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return RequestSuccessView(
        provider: widget.provider,
        date: _selDate,
        time: _selTime,
        mode: _selMode,
        onTrackInChat: widget.onTrackInChat,
      );
    }

    final p = widget.provider;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Cabeçalho ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(LucideIcons.arrowLeft, size: 22, color: Color(0xFF374151)),
                  ),
                  const SizedBox(width: 12),
                  Text('Solicitar Serviço', style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900)),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Prestador.
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 6, offset: Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        AvatarWidget(photoId: p.photo, size: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900),
                              ),
                              Text(
                                p.profession,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(p.price, style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text('Modalidade do Serviço', style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  RequestModeSelector(
                    providerMode: p.mode,
                    value: _selMode,
                    onChanged: (m) => setState(() => _selMode = m),
                  ),
                  const SizedBox(height: 20),

                  Text('Selecionar Data', style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  DateSelector(value: _selDate, onChanged: (d) => setState(() => _selDate = d)),
                  const SizedBox(height: 20),

                  Text('Selecionar Horário', style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  TimeSelector(value: _selTime, onChanged: (t) => setState(() => _selTime = t)),
                  const SizedBox(height: 20),

                  Text('Descreva o Serviço', style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descCtrl,
                    maxLines: 4,
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Descreva o que precisa ser feito com o máximo de detalhes...',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Módulo 1 — Endereço do Atendimento ──
                  Text('Endereço do Atendimento', style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: AuthTextField(label: 'CEP', controller: _cepCtrl, keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: AuthTextField(label: 'Rua', controller: _streetCtrl)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: AuthTextField(label: 'Número', controller: _numberCtrl)),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: AuthTextField(label: 'Bairro', controller: _neighborhoodCtrl)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(flex: 2, child: AuthTextField(label: 'Cidade', controller: _cityCtrl)),
                      const SizedBox(width: 12),
                      Expanded(child: AuthTextField(label: 'Estado', controller: _stateCtrl)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  PriceSummary(providerPriceText: p.price),
                ],
              ),
            ),

            // ── CTA fixo ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _confirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 2,
                    ),
                    child: Text('Confirmar Solicitação', style: AppTextStyles.button.copyWith(color: Colors.white)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
