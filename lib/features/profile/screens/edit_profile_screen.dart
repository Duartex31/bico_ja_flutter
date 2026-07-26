import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/user_profile_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/mock/mock_categories.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/certification.dart';
import '../../../data/models/user_profile.dart';
import '../../../features/auth/widgets/auth_text_field.dart';
import '../../../shared/widgets/category_icon_selector.dart';
import '../../../shared/widgets/chip_multi_select.dart';
import '../../../shared/widgets/verified_badge.dart';

/// Tela completa de edição de perfil.
///
/// Cobre a Fase 1 (dados pessoais/profissionais), a Fase 2 (cadastro
/// completo do prestador) e a Fase 10 (verificação de identidade) da V2
/// — todas na mesma tela de edição, em vez de 3 telas separadas, para
/// não fragmentar um fluxo que edita o mesmo `UserProfile`.
///
/// Reaproveita `AuthTextField` (já usado em Login/Cadastro) e o
/// `ChipMultiSelect` (Fase 1) para os campos de múltipla escolha. Salva
/// via `userProfileProvider`, que persiste em `UserProfileRepository`.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static const _dayOptions = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  static const _specialtyOptions = [
    'Instalação', 'Manutenção', 'Emergência', 'Residencial', 'Comercial',
    'Reformas', 'Consultoria', 'Acabamento',
  ];

  // Fase 1.
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _zipCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _servicesCtrl;
  late final TextEditingController _serviceAreaCtrl;
  late final TextEditingController _neighborhoodsCtrl;
  late final TextEditingController _experienceCtrl;

  String? _photoPath;
  List<String> _specialties = [];
  List<String> _categories = [];
  List<String> _availableDays = [];
  String _startTime = '08:00';
  String _endTime = '18:00';

  // Fase 2 — Cadastro completo do prestador.
  late final TextEditingController _hourlyRateCtrl;
  late final TextEditingController _minimumRateCtrl;
  late final TextEditingController _customRateCtrl;
  List<Certification> _certifications = [];
  ProviderPersonType _personType = ProviderPersonType.pessoaFisica;
  ProviderAttendanceMode _attendanceMode = ProviderAttendanceMode.presencial;
  bool _useCustomRate = false;
  double _maxDistanceKm = 10;
  List<String> _portfolioPaths = [];
  List<String> _weeklyAvailability = [];
  bool _availableForEmergencies = false;

  // Fase 10 — Verificação de identidade.
  String? _documentPhotoPath;
  String? _selfiePhotoPath;
  VerificationStatus _verificationStatus = VerificationStatus.pendente;

  // Dados bancários (obrigatórios para virar prestador).
  late final TextEditingController _bankNameCtrl;
  late final TextEditingController _bankAgencyCtrl;
  late final TextEditingController _bankAccountCtrl;
  late final TextEditingController _pixKeyCtrl;
  bool _hasAppliedAsProvider = false;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(userProfileProvider);
    _firstNameCtrl = TextEditingController(text: p.firstName);
    _lastNameCtrl = TextEditingController(text: p.lastName);
    _phoneCtrl = TextEditingController(text: p.phone);
    _emailCtrl = TextEditingController(text: p.email);
    _cityCtrl = TextEditingController(text: p.city);
    _stateCtrl = TextEditingController(text: p.state);
    _zipCtrl = TextEditingController(text: p.zipCode);
    _bioCtrl = TextEditingController(text: p.bio);
    _servicesCtrl = TextEditingController(text: p.servicesOffered.join(', '));
    _serviceAreaCtrl = TextEditingController(text: p.serviceArea);
    _neighborhoodsCtrl = TextEditingController(text: p.serviceNeighborhoods.join(', '));
    _experienceCtrl = TextEditingController(text: p.experience);
    _photoPath = p.photoPath;
    _specialties = List.from(p.specialties);
    _categories = List.from(p.categories);
    _availableDays = List.from(p.availableDays);
    _startTime = p.workStartTime;
    _endTime = p.workEndTime;

    _hourlyRateCtrl = TextEditingController(text: p.hourlyRate > 0 ? p.hourlyRate.toStringAsFixed(2) : '');
    _minimumRateCtrl = TextEditingController(text: p.minimumRate > 0 ? p.minimumRate.toStringAsFixed(2) : '');
    _customRateCtrl = TextEditingController(text: p.customRate > 0 ? p.customRate.toStringAsFixed(2) : '');
    _certifications = List.from(p.certifications);
    _personType = p.personType;
    _attendanceMode = p.attendanceMode;
    _useCustomRate = p.useCustomRate;
    _maxDistanceKm = p.maxDistanceKm;
    _portfolioPaths = List.from(p.portfolioPaths);
    _weeklyAvailability = List.from(p.weeklyAvailability);
    _availableForEmergencies = p.availableForEmergencies;

    _documentPhotoPath = p.documentPhotoPath;
    _selfiePhotoPath = p.selfiePhotoPath;
    _verificationStatus = p.verificationStatus;

    _bankNameCtrl = TextEditingController(text: p.bankName);
    _bankAgencyCtrl = TextEditingController(text: p.bankAgency);
    _bankAccountCtrl = TextEditingController(text: p.bankAccount);
    _pixKeyCtrl = TextEditingController(text: p.pixKey);
    _hasAppliedAsProvider = p.hasAppliedAsProvider;
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _zipCtrl.dispose();
    _bioCtrl.dispose();
    _servicesCtrl.dispose();
    _serviceAreaCtrl.dispose();
    _neighborhoodsCtrl.dispose();
    _experienceCtrl.dispose();
    _hourlyRateCtrl.dispose();
    _minimumRateCtrl.dispose();
    _customRateCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankAgencyCtrl.dispose();
    _bankAccountCtrl.dispose();
    _pixKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required void Function(String path) onPicked}) async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) setState(() => onPicked(picked.path));
    } catch (_) {
      // Sem permissão/seletor indisponível no ambiente — mantém o valor atual.
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = _parseTime(isStart ? _startTime : _endTime);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (isStart) {
        _startTime = formatted;
      } else {
        _endTime = formatted;
      }
    });
  }

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');
    return TimeOfDay(hour: int.tryParse(parts[0]) ?? 8, minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0);
  }

  double _parseRate(String text) => double.tryParse(text.replaceAll(',', '.')) ?? 0;

  /// Envia o cadastro profissional para análise e, como ainda não há
  /// backend real nesta versão, simula a aprovação após um pequeno
  /// atraso (mesmo padrão de "latência de rede" mockada já usado em
  /// Login/Cadastro) — permite testar o fluxo completo de virar
  /// Prestador e alternar de modo sem depender de um painel de análise
  /// externo.
  Future<void> _submitForAnalysis() async {
    // Item 7 (Sprint V4.1): ao concluir o cadastro, o usuário JÁ passa
    // imediatamente a poder usar o Modo Prestador — a identidade fica
    // "em análise" e corre em segundo plano, sem bloquear nada.
    setState(() {
      _verificationStatus = VerificationStatus.emAnalise;
      _hasAppliedAsProvider = true;
    });
    await ref.read(userProfileProvider.notifier).save(_buildProfile());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Cadastro concluído! Você já pode usar o Modo Prestador. Sua identidade está em análise.'),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));

    // Aprovação simulada em segundo plano (sem backend real nesta
    // versão) — ao concluir, o usuário ganha o selo de Verificado, mas
    // NÃO depende disso para usar o app como Prestador.
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _verificationStatus = VerificationStatus.aprovado);
    await ref.read(userProfileProvider.notifier).save(_buildProfile());
  }

  /// Abre um diálogo para adicionar um certificado (nome, emissor, ano)
  /// — mesmo formato exibido no perfil público do prestador.
  Future<void> _addCertification() async {
    final nameCtrl = TextEditingController();
    final issuerCtrl = TextEditingController();
    final yearCtrl = TextEditingController(text: '${DateTime.now().year}');

    final cert = await showDialog<Certification>(
      context: context,
      builder: (dialogContext) {
        String? error;
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Adicionar certificado'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nome do certificado', hintText: 'Ex.: NR-10'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: issuerCtrl,
                  decoration: const InputDecoration(labelText: 'Emissor', hintText: 'Ex.: SENAI'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: yearCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Ano'),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: const TextStyle(color: AppColors.destructive, fontSize: 12)),
                ],
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cancelar')),
              TextButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final issuer = issuerCtrl.text.trim();
                  final year = int.tryParse(yearCtrl.text.trim());
                  if (name.isEmpty || issuer.isEmpty || year == null) {
                    setDialogState(() => error = 'Preencha nome, emissor e um ano válido.');
                    return;
                  }
                  Navigator.of(dialogContext).pop(Certification(name: name, issuer: issuer, year: year));
                },
                child: const Text('Adicionar'),
              ),
            ],
          ),
        );
      },
    );

    if (cert != null) setState(() => _certifications.add(cert));
  }

  UserProfile _buildProfile() {
    return UserProfile(
      photoPath: _photoPath,
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      zipCode: _zipCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      specialties: _specialties,
      categories: _categories,
      servicesOffered: _servicesCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      workStartTime: _startTime,
      workEndTime: _endTime,
      availableDays: _availableDays,
      serviceArea: _serviceAreaCtrl.text.trim(),
      serviceNeighborhoods: _neighborhoodsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      experience: _experienceCtrl.text.trim(),
      personType: _personType,
      hourlyRate: _parseRate(_hourlyRateCtrl.text),
      minimumRate: _parseRate(_minimumRateCtrl.text),
      useCustomRate: _useCustomRate,
      customRate: _parseRate(_customRateCtrl.text),
      attendanceMode: _attendanceMode,
      maxDistanceKm: _maxDistanceKm,
      portfolioPaths: _portfolioPaths,
      certifications: _certifications,
      weeklyAvailability: _weeklyAvailability,
      availableForEmergencies: _availableForEmergencies,
      documentPhotoPath: _documentPhotoPath,
      selfiePhotoPath: _selfiePhotoPath,
      verificationStatus: _verificationStatus,
      bankName: _bankNameCtrl.text.trim(),
      bankAgency: _bankAgencyCtrl.text.trim(),
      bankAccount: _bankAccountCtrl.text.trim(),
      pixKey: _pixKeyCtrl.text.trim(),
      hasAppliedAsProvider: _hasAppliedAsProvider,
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref.read(userProfileProvider.notifier).save(_buildProfile());
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text('Salvar', style: AppTextStyles.bodyMediumMedium.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Foto de perfil + alterar foto ──
          Center(
            child: Stack(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _photoPath != null
                      ? Image.file(File(_photoPath!), width: 96, height: 96, fit: BoxFit.cover)
                      : const Center(child: Icon(LucideIcons.user, size: 40, color: AppColors.primary)),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () => _pickImage(onPicked: (path) => _photoPath = path),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(LucideIcons.camera, size: 15, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () => _pickImage(onPicked: (path) => _photoPath = path),
              child: Text('Alterar foto', style: AppTextStyles.bodySmallMedium.copyWith(color: AppColors.primary)),
            ),
          ),
          const SizedBox(height: 8),

          _SectionTitle('Dados pessoais'),
          Row(
            children: [
              Expanded(child: AuthTextField(label: 'Nome', controller: _firstNameCtrl)),
              const SizedBox(width: 12),
              Expanded(child: AuthTextField(label: 'Sobrenome', controller: _lastNameCtrl)),
            ],
          ),
          const SizedBox(height: 16),
          AuthTextField(label: 'Telefone', controller: _phoneCtrl, keyboardType: TextInputType.phone),
          const SizedBox(height: 16),
          AuthTextField(label: 'E-mail', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          AuthTextField(label: 'Cidade', controller: _cityCtrl),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: AuthTextField(label: 'Estado', controller: _stateCtrl)),
              const SizedBox(width: 12),
              Expanded(child: AuthTextField(label: 'CEP', controller: _zipCtrl, keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 16),
          Text('BIOGRAFIA', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 6),
          _MultilineField(controller: _bioCtrl, hint: 'Conte um pouco sobre você e sua experiência...'),
          const SizedBox(height: 20),

          ChipMultiSelect(label: 'Especialidades', options: _specialtyOptions, selected: _specialties, onChanged: (v) => setState(() => _specialties = v)),
          const SizedBox(height: 20),
          CategoryIconSelector(label: 'Categorias', categories: allCategoriesCombined, selected: _categories, onChanged: (v) => setState(() => _categories = v)),
          const SizedBox(height: 20),

          AuthTextField(label: 'Serviços prestados (separados por vírgula)', controller: _servicesCtrl),
          const SizedBox(height: 20),

          Text('HORÁRIO DE ATENDIMENTO', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _TimeButton(label: 'Início', value: _startTime, onTap: () => _pickTime(isStart: true))),
              const SizedBox(width: 12),
              Expanded(child: _TimeButton(label: 'Fim', value: _endTime, onTap: () => _pickTime(isStart: false))),
            ],
          ),
          const SizedBox(height: 20),

          ChipMultiSelect(label: 'Dias disponíveis', options: _dayOptions, selected: _availableDays, onChanged: (v) => setState(() => _availableDays = v)),
          const SizedBox(height: 20),

          AuthTextField(label: 'Área de atendimento', controller: _serviceAreaCtrl),
          const SizedBox(height: 16),
          AuthTextField(label: 'Bairros atendidos (separados por vírgula)', controller: _neighborhoodsCtrl),
          const SizedBox(height: 16),
          AuthTextField(label: 'Experiência profissional', controller: _experienceCtrl),

          // ── Fase 2 — Cadastro completo do prestador ──
          _SectionTitle('Cadastro de prestador'),
          Text('TIPO DE PESSOA', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 8),
          _SegmentedSelector<ProviderPersonType>(
            options: ProviderPersonType.values,
            value: _personType,
            labelOf: (v) => v.label,
            onChanged: (v) => setState(() => _personType = v),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(child: AuthTextField(label: 'Valor por hora (R\$)', controller: _hourlyRateCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
              const SizedBox(width: 12),
              Expanded(child: AuthTextField(label: 'Valor mínimo (R\$)', controller: _minimumRateCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true))),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text('Usar valor personalizado', style: AppTextStyles.bodyMediumMedium),
            value: _useCustomRate,
            activeThumbColor: AppColors.primary,
            onChanged: (v) => setState(() => _useCustomRate = v),
          ),
          if (_useCustomRate) ...[
            const SizedBox(height: 4),
            AuthTextField(label: 'Valor personalizado (R\$)', controller: _customRateCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          ],
          const SizedBox(height: 20),

          Text('ATENDIMENTO', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 8),
          _SegmentedSelector<ProviderAttendanceMode>(
            options: ProviderAttendanceMode.values,
            value: _attendanceMode,
            labelOf: (v) => v.label,
            onChanged: (v) => setState(() => _attendanceMode = v),
          ),
          const SizedBox(height: 20),

          Text('RAIO DE ATENDIMENTO: ${_maxDistanceKm.toStringAsFixed(0)} km', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          Slider(
            value: _maxDistanceKm,
            min: 1,
            max: 50,
            divisions: 49,
            activeColor: AppColors.primary,
            label: '${_maxDistanceKm.toStringAsFixed(0)} km',
            onChanged: (v) => setState(() => _maxDistanceKm = v),
          ),
          const SizedBox(height: 12),

          _CertificationsEditor(
            certifications: _certifications,
            onAdd: _addCertification,
            onRemove: (i) => setState(() => _certifications.removeAt(i)),
          ),
          const SizedBox(height: 20),

          Text('DADOS BANCÁRIOS', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 8),
          AuthTextField(label: 'Banco', controller: _bankNameCtrl),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: AuthTextField(label: 'Agência', controller: _bankAgencyCtrl, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: AuthTextField(label: 'Conta', controller: _bankAccountCtrl, keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 16),
          AuthTextField(label: 'Chave Pix', controller: _pixKeyCtrl),
          const SizedBox(height: 20),

          ChipMultiSelect(
            label: 'Disponibilidade semanal',
            options: _dayOptions,
            selected: _weeklyAvailability,
            onChanged: (v) => setState(() => _weeklyAvailability = v),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(14)),
            child: SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              title: Text('Disponível para urgências', style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w800)),
              subtitle: Text(
                'Aparece nas Emergências 24h — atendimentos rápidos, geralmente com prioridade.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground),
              ),
              value: _availableForEmergencies,
              activeThumbColor: const Color(0xFFCA8A04),
              onChanged: (v) => setState(() => _availableForEmergencies = v),
            ),
          ),
          const SizedBox(height: 20),

          Text('PORTFÓLIO', style: AppTextStyles.overline.copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 8),
          _PortfolioGrid(
            paths: _portfolioPaths,
            onAdd: () => _pickImage(onPicked: (path) => setState(() => _portfolioPaths = [..._portfolioPaths, path])),
            onRemove: (i) => setState(() => _portfolioPaths = List.from(_portfolioPaths)..removeAt(i)),
          ),

          // ── Módulo 2 — Verificação de identidade ──
          _SectionTitle('Verificação de identidade'),
          VerificationStatusChip(status: _verificationStatus),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _UploadTile(
                  label: 'Documento',
                  path: _documentPhotoPath,
                  onTap: () => _pickImage(onPicked: (path) {
                    _documentPhotoPath = path;
                    if (_verificationStatus == VerificationStatus.reprovado) _verificationStatus = VerificationStatus.pendente;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _UploadTile(
                  label: 'Selfie',
                  path: _selfiePhotoPath,
                  onTap: () => _pickImage(onPicked: (path) {
                    _selfiePhotoPath = path;
                    if (_verificationStatus == VerificationStatus.reprovado) _verificationStatus = VerificationStatus.pendente;
                  }),
                ),
              ),
            ],
          ),
          if (_documentPhotoPath != null && _selfiePhotoPath != null && _verificationStatus == VerificationStatus.pendente) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: (_bankNameCtrl.text.trim().isEmpty || _pixKeyCtrl.text.trim().isEmpty) ? null : _submitForAnalysis,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Enviar para análise'),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 14),
      child: Row(
        children: [
          Expanded(child: Text(text, style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w900))),
        ],
      ),
    );
  }
}

class _MultilineField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _MultilineField({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 4,
      style: AppTextStyles.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimeButton({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                Text(value, style: AppTextStyles.bodyMediumMedium),
              ],
            ),
            const Icon(LucideIcons.clock, size: 16, color: AppColors.mutedForeground),
          ],
        ),
      ),
    );
  }
}

/// Seletor segmentado genérico — reaproveitado para Tipo de Pessoa e
/// Modalidade de Atendimento (Fase 2), no mesmo estilo visual dos
/// toggles já usados em `RegisterForm`/`ModeSelectScreen`.
class _SegmentedSelector<T> extends StatelessWidget {
  final List<T> options;
  final T value;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  const _SegmentedSelector({required this.options, required this.value, required this.labelOf, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: options.map((opt) {
          final selected = opt == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected ? const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 1))] : null,
                ),
                child: Text(
                  labelOf(opt),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmallMedium.copyWith(
                    color: selected ? AppColors.primary : AppColors.mutedForeground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Grade de fotos do portfólio (Fase 2) — mesmo padrão visual (grade 3
/// colunas, cantos arredondados) da `PortfolioSection` já usada em
/// `ProviderDetailScreen`.
class _PortfolioGrid extends StatelessWidget {
  final List<String> paths;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  const _PortfolioGrid({required this.paths, required this.onAdd, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: paths.length + 1,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, i) {
        if (i == paths.length) {
          return GestureDetector(
            onTap: onAdd,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: const Icon(LucideIcons.plus, color: AppColors.mutedForeground),
            ),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(File(paths[i]), fit: BoxFit.cover),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => onRemove(i),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(color: Color(0xB3000000), shape: BoxShape.circle),
                    child: const Icon(LucideIcons.x, size: 12, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bloco de upload de documento/selfie (Fase 10).
class _UploadTile extends StatelessWidget {
  final String label;
  final String? path;
  final VoidCallback onTap;

  const _UploadTile({required this.label, required this.path, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        clipBehavior: Clip.antiAlias,
        child: path != null
            ? Image.file(File(path!), fit: BoxFit.cover, width: double.infinity)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.upload, size: 22, color: AppColors.mutedForeground),
                  const SizedBox(height: 6),
                  Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                ],
              ),
      ),
    );
  }
}

/// Editor de certificações do prestador (nome/emissor/ano) — item 1 da
/// lista de ajustes. Lista os certificados já adicionados (com opção de
/// remover) e um botão para adicionar novos, no mesmo estilo visual do
/// perfil público (`CertificationsSection`).
class _CertificationsEditor extends StatelessWidget {
  final List<Certification> certifications;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  const _CertificationsEditor({required this.certifications, required this.onAdd, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.award, size: 16, color: Color(0xFFCA8A04)),
            const SizedBox(width: 8),
            Text('Certificações', style: AppTextStyles.bodyMediumMedium.copyWith(fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < certifications.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF3F4F6)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: const Color(0xFFFEF9C3), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(LucideIcons.award, size: 16, color: Color(0xFFCA8A04)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(certifications[i].name, style: AppTextStyles.bodySmallMedium.copyWith(fontWeight: FontWeight.w700)),
                      Text('${certifications[i].issuer} · ${certifications[i].year}',
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.mutedForeground)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => onRemove(i),
                  child: const Icon(LucideIcons.trash2, size: 16, color: AppColors.destructive),
                ),
              ],
            ),
          ),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(LucideIcons.plus, size: 16),
          label: const Text('Adicionar certificado'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}
