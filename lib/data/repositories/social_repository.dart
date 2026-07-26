import '../mock/mock_categories.dart';
import '../mock/mock_social_categories.dart';
import '../models/enums.dart';
import '../models/service_category.dart';
import '../models/social_opportunity.dart';
import '../models/social_proposal.dart';

/// Repositório do módulo Social (Sprint V4) — Marketplace de
/// Oportunidades. Mantém os dois módulos (Presencial/Digital)
/// **totalmente separados**: todo método de listagem exige `AppMode` e
/// nunca mistura oportunidades de um modo no feed do outro.
class SocialRepository {
  SocialRepository._() {
    _seed();
  }
  static final SocialRepository instance = SocialRepository._();

  final List<SocialOpportunity> _opportunities = [];
  final List<SocialProposal> _proposals = [];

  void _seed() {
    _opportunities.addAll([
      const SocialOpportunity(
        id: 1,
        clientName: 'Marina Costa',
        clientPhotoId: '1494790108377-be9c29b29330',
        title: 'Pintura completa de apartamento 2 quartos',
        description: 'Preciso pintar sala, cozinha e 2 quartos. Material por conta do cliente. Apartamento vazio, fácil acesso.',
        category: 'Pintor',
        budgetMin: 800,
        budgetMax: 1400,
        deadline: 'Até 15 dias',
        mode: AppMode.presencial,
        postedAt: 'há 2 horas',
        timeRemainingLabel: 'expira em 4 dias',
        location: 'Pinheiros, São Paulo - SP',
        proposalsCount: 5,
      ),
      const SocialOpportunity(
        id: 2,
        clientName: 'Roberto Alves',
        clientPhotoId: '1560250097-0b93528c311a',
        title: 'Instalação de chuveiro elétrico e 3 tomadas',
        description: 'Troca de chuveiro elétrico + instalação de 3 tomadas novas na cozinha. Urgente.',
        category: 'Eletricista',
        budgetMin: 150,
        budgetMax: 300,
        deadline: 'Hoje ou amanhã',
        mode: AppMode.presencial,
        postedAt: 'há 40 min',
        timeRemainingLabel: 'expira em 6 horas',
        location: 'Vila Madalena, São Paulo - SP',
        urgent: true,
        proposalsCount: 8,
      ),
      const SocialOpportunity(
        id: 3,
        clientName: 'Fernanda Dias',
        clientPhotoId: '1517841905240-472988babdf9',
        title: 'Reforma de banheiro pequeno',
        description: 'Troca de metais, box e piso de um banheiro social de 3m². Já tenho os materiais comprados.',
        category: 'Pedreiro',
        budgetMin: 1200,
        budgetMax: 2200,
        deadline: 'Até 20 dias',
        mode: AppMode.presencial,
        postedAt: 'há 1 dia',
        timeRemainingLabel: 'expira em 6 dias',
        location: 'Moema, São Paulo - SP',
        proposalsCount: 3,
      ),
      const SocialOpportunity(
        id: 4,
        clientName: 'Carlos Nunes',
        clientPhotoId: '1500648767791-00dcc994a43e',
        title: 'Landing page para lançamento de produto',
        description: 'Preciso de uma landing page moderna, responsiva, com seção de captura de e-mail e integração com Mailchimp.',
        category: 'Designer',
        budgetMin: 600,
        budgetMax: 1200,
        deadline: '7 dias',
        mode: AppMode.remoto,
        postedAt: 'há 3 horas',
        timeRemainingLabel: 'expira em 5 dias',
        proposalsCount: 12,
      ),
      const SocialOpportunity(
        id: 5,
        clientName: 'Beatriz Lima',
        clientPhotoId: '1544005313-94ddf0286df2',
        title: 'App mobile em Flutter — MVP',
        description: 'Preciso de um desenvolvedor Flutter para construir o MVP de um app de delivery, 4 telas principais.',
        category: 'Programador',
        budgetMin: 3000,
        budgetMax: 6000,
        deadline: '30 dias',
        mode: AppMode.remoto,
        postedAt: 'há 5 horas',
        timeRemainingLabel: 'expira em 10 dias',
        proposalsCount: 6,
      ),
      const SocialOpportunity(
        id: 6,
        clientName: 'Diego Martins',
        clientPhotoId: '1519085360753-af0119f7cbe7',
        title: 'Edição de vídeo para YouTube (semanal)',
        description: 'Preciso de alguém para editar 2 vídeos por semana, estilo dinâmico, cortes rápidos, legendas.',
        category: 'Editor de Vídeo',
        budgetMin: 400,
        budgetMax: 800,
        deadline: 'Recorrente',
        mode: AppMode.remoto,
        postedAt: 'há 1 dia',
        timeRemainingLabel: 'expira em 3 dias',
        urgent: true,
        proposalsCount: 15,
      ),
    ]);

    _proposals.addAll([
      SocialProposal(
        id: 1,
        opportunityId: 1,
        providerName: 'Roberto Silva',
        providerPhotoId: '1507003211169-0a1dd7228f2d',
        providerLevel: ProfessionalLevel.ouro,
        amount: 1100,
        deadline: '10 dias',
        message: 'Bom dia! Tenho disponibilidade essa semana, trabalho com tinta acrílica premium. Posso enviar referências do meu portfólio.',
        submittedAt: 'há 1 hora',
        hasPortfolioAttached: true,
      ),
      SocialProposal(
        id: 2,
        opportunityId: 4,
        providerName: 'Fernanda Lima',
        providerPhotoId: '1544005313-94ddf0286df2',
        providerLevel: ProfessionalLevel.diamante,
        amount: 950,
        deadline: '6 dias',
        message: 'Olá! Já fiz landing pages parecidas, posso mandar o link de 3 projetos recentes. Entrego com testes A/B configurados.',
        submittedAt: 'há 2 horas',
        hasPortfolioAttached: true,
      ),
    ]);
  }

  /// **Nunca** mistura os dois módulos — sempre filtra por `mode`.
  List<SocialOpportunity> getOpportunities(AppMode mode) => _opportunities.where((o) => o.mode == mode).toList();

  SocialOpportunity? getById(int id) {
    for (final o in _opportunities) {
      if (o.id == id) return o;
    }
    return null;
  }

  List<SocialProposal> getProposalsFor(int opportunityId) => _proposals.where((p) => p.opportunityId == opportunityId).toList();

  /// Item 1 (Sprint V4.2): cada aba do Social mostra APENAS as suas
  /// categorias exclusivas (Presencial → `mockSocialPresencialCategories`,
  /// Digital → `mockSocialDigitalCategories`), exatamente como no
  /// original. As categorias principais NÃO são adicionadas aqui — elas
  /// permanecem apenas onde já existiam. A ampliação (principais +
  /// exclusivas) acontece somente em "Todas as Categorias" e no
  /// "Cadastro de Serviço".
  List<ServiceCategory> categoriesFor(AppMode mode) =>
      mode == AppMode.presencial ? mockSocialPresencialCategories : mockSocialDigitalCategories;

  int _nextOpportunityId() => _opportunities.isEmpty ? 1 : _opportunities.map((o) => o.id).reduce((a, b) => a > b ? a : b) + 1;
  int _nextProposalId() => _proposals.isEmpty ? 1 : _proposals.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1;

  /// Publicar uma oportunidade — usado por `PostOpportunityScreen`.
  SocialOpportunity publish({
    required String clientName,
    required String clientPhotoId,
    required String title,
    required String description,
    required String category,
    required double budgetMin,
    required double budgetMax,
    required String deadline,
    required AppMode mode,
    List<String> imagePaths = const [],
    bool urgent = false,
    String? location,
  }) {
    final opportunity = SocialOpportunity(
      id: _nextOpportunityId(),
      clientName: clientName,
      clientPhotoId: clientPhotoId,
      title: title,
      description: description,
      category: category,
      budgetMin: budgetMin,
      budgetMax: budgetMax,
      deadline: deadline,
      mode: mode,
      postedAt: 'agora',
      timeRemainingLabel: 'recém-publicado',
      imagePaths: imagePaths,
      urgent: urgent,
      location: location,
    );
    _opportunities.insert(0, opportunity);
    return opportunity;
  }

  /// Enviar proposta — usado por `SendProposalScreen`.
  SocialProposal sendProposal({
    required int opportunityId,
    required String providerName,
    required String providerPhotoId,
    required ProfessionalLevel providerLevel,
    required double amount,
    required String deadline,
    required String message,
    bool hasPortfolioAttached = false,
  }) {
    final proposal = SocialProposal(
      id: _nextProposalId(),
      opportunityId: opportunityId,
      providerName: providerName,
      providerPhotoId: providerPhotoId,
      providerLevel: providerLevel,
      amount: amount,
      deadline: deadline,
      message: message,
      submittedAt: 'agora',
      hasPortfolioAttached: hasPortfolioAttached,
    );
    _proposals.add(proposal);

    final index = _opportunities.indexWhere((o) => o.id == opportunityId);
    if (index != -1) {
      _opportunities[index] = _opportunities[index].copyWith(proposalsCount: _opportunities[index].proposalsCount + 1);
    }
    return proposal;
  }
}
