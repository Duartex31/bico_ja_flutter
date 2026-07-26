import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';

/// Modo do app: prestador atua remoto ou presencialmente.
/// Equivalente a `type AppMode = "remoto" | "presencial"`.
enum AppMode {
  remoto,
  presencial;

  String get label => this == AppMode.remoto ? 'Remoto' : 'Presencial';
}

/// Modalidade do serviço oferecido pelo prestador.
/// Equivalente a `type ServiceMode = "presencial" | "remoto" | "ambos"`.
enum ServiceMode {
  presencial,
  remoto,
  ambos;

  String get label {
    switch (this) {
      case ServiceMode.presencial:
        return 'Presencial';
      case ServiceMode.remoto:
        return 'Remoto';
      case ServiceMode.ambos:
        return 'Remoto e Presencial';
    }
  }

  Color get background {
    switch (this) {
      case ServiceMode.presencial:
        return AppColors.modePresencialBg;
      case ServiceMode.remoto:
        return AppColors.modeRemotoBg;
      case ServiceMode.ambos:
        return AppColors.modeAmbosBg;
    }
  }

  Color get foreground {
    switch (this) {
      case ServiceMode.presencial:
        return AppColors.modePresencialFg;
      case ServiceMode.remoto:
        return AppColors.modeRemotoFg;
      case ServiceMode.ambos:
        return AppColors.modeAmbosFg;
    }
  }

  Color get border {
    switch (this) {
      case ServiceMode.presencial:
        return AppColors.modePresencialBorder;
      case ServiceMode.remoto:
        return AppColors.modeRemotoBorder;
      case ServiceMode.ambos:
        return AppColors.modeAmbosBorder;
    }
  }
}

/// Status de disponibilidade do prestador.
/// Equivalente a `type ProviderStatus = "online" | "ausente" | "offline"`.
enum ProviderStatus {
  online,
  ausente,
  offline;

  /// Rótulo curto — usado em contextos compactos (ex.: filtros).
  String get shortLabel {
    switch (this) {
      case ProviderStatus.online:
        return 'Online';
      case ProviderStatus.ausente:
        return 'Ausente';
      case ProviderStatus.offline:
        return 'Offline';
    }
  }

  /// Rótulo completo, igual ao `STATUS_CFG[status].label` em App.tsx —
  /// usado dentro do `ProviderStatusBadgeWidget` (pílula).
  String get label {
    switch (this) {
      case ProviderStatus.online:
        return 'Online agora';
      case ProviderStatus.ausente:
        return 'Ausente';
      case ProviderStatus.offline:
        return 'Offline';
    }
  }

  /// Cor do pontinho (`StatusDot` / `StatusBadge` dot).
  Color get dot {
    switch (this) {
      case ProviderStatus.online:
        return AppColors.statusOnlineDot;
      case ProviderStatus.ausente:
        return AppColors.statusAusenteDot;
      case ProviderStatus.offline:
        return AppColors.statusOfflineDot;
    }
  }

  /// Cor de fundo da pílula (`StatusBadge`).
  Color get badgeBackground {
    switch (this) {
      case ProviderStatus.online:
        return AppColors.statusOnlineBg;
      case ProviderStatus.ausente:
        return AppColors.statusAusenteBg;
      case ProviderStatus.offline:
        return AppColors.statusOfflineBg;
    }
  }

  /// Cor do texto da pílula (`StatusBadge`).
  Color get badgeText {
    switch (this) {
      case ProviderStatus.online:
        return AppColors.statusOnlineText;
      case ProviderStatus.ausente:
        return AppColors.statusAusenteText;
      case ProviderStatus.offline:
        return AppColors.statusOfflineText;
    }
  }
}

/// Status de um pedido de serviço.
/// Equivalente a `type ServiceOrderStatus = "contratado" | "em_andamento" | "concluido" | "cancelado"`.
enum ServiceOrderStatus {
  contratado,
  emAndamento,
  concluido,
  cancelado;

  String get label {
    switch (this) {
      case ServiceOrderStatus.contratado:
        return 'Aguardando Atendimento';
      case ServiceOrderStatus.emAndamento:
        return 'Em Andamento';
      case ServiceOrderStatus.concluido:
        return 'Finalizado';
      case ServiceOrderStatus.cancelado:
        return 'Cancelado';
    }
  }

  Color get background {
    switch (this) {
      case ServiceOrderStatus.contratado:
        return AppColors.svcContratadoBg;
      case ServiceOrderStatus.emAndamento:
        return AppColors.svcEmAndamentoBg;
      case ServiceOrderStatus.concluido:
        return AppColors.svcConcluidoBg;
      case ServiceOrderStatus.cancelado:
        return AppColors.svcCanceladoBg;
    }
  }

  Color get textColor {
    switch (this) {
      case ServiceOrderStatus.contratado:
        return AppColors.svcContratadoText;
      case ServiceOrderStatus.emAndamento:
        return AppColors.svcEmAndamentoText;
      case ServiceOrderStatus.concluido:
        return AppColors.svcConcluidoText;
      case ServiceOrderStatus.cancelado:
        return AppColors.svcCanceladoText;
    }
  }

  Color get dot {
    switch (this) {
      case ServiceOrderStatus.contratado:
        return AppColors.svcContratadoDot;
      case ServiceOrderStatus.emAndamento:
        return AppColors.svcEmAndamentoDot;
      case ServiceOrderStatus.concluido:
        return AppColors.svcConcluidoDot;
      case ServiceOrderStatus.cancelado:
        return AppColors.svcCanceladoDot;
    }
  }
}

/// Decisão do prestador sobre uma solicitação de serviço recebida
/// (Módulo 1 — Sistema completo de solicitação de serviços).
///
/// Fase anterior à `ServiceOrderStatus`: enquanto uma solicitação está
/// `pendente`/`negociando`, ela ainda não é um `ServiceOrder`. Ao ser
/// `aceita`, um `ServiceOrder` é criado (status inicial `contratado`,
/// rótulo "Aguardando Atendimento") — ver `ServiceRequestRepository`.
///
/// Reaproveita cores já definidas em `AppColors` (nenhum token novo de
/// Design System foi criado).
enum RequestDecisionStatus {
  pendente,
  aceita,
  recusada,
  negociando,
  cancelada;

  String get label {
    switch (this) {
      case RequestDecisionStatus.pendente:
        return 'Aguardando resposta';
      case RequestDecisionStatus.aceita:
        return 'Aceita';
      case RequestDecisionStatus.recusada:
        return 'Recusada';
      case RequestDecisionStatus.negociando:
        return 'Em negociação';
      case RequestDecisionStatus.cancelada:
        return 'Cancelada';
    }
  }

  Color get background {
    switch (this) {
      case RequestDecisionStatus.pendente:
        return AppColors.svcEmAndamentoBg;
      case RequestDecisionStatus.aceita:
        return AppColors.svcConcluidoBg;
      case RequestDecisionStatus.recusada:
        return AppColors.statusOfflineBg;
      case RequestDecisionStatus.negociando:
        return AppColors.modeAmbosBg;
      case RequestDecisionStatus.cancelada:
        return AppColors.svcCanceladoBg;
    }
  }

  Color get textColor {
    switch (this) {
      case RequestDecisionStatus.pendente:
        return AppColors.svcEmAndamentoText;
      case RequestDecisionStatus.aceita:
        return AppColors.svcConcluidoText;
      case RequestDecisionStatus.recusada:
        return AppColors.statusOfflineText;
      case RequestDecisionStatus.negociando:
        return AppColors.modeAmbosFg;
      case RequestDecisionStatus.cancelada:
        return AppColors.svcCanceladoText;
    }
  }
}

/// Remetente de uma mensagem de chat.
/// Equivalente a `from: "provider" | "me"`.
enum MsgSender { provider, me }

/// Status de uma taxa da plataforma pendente de pagamento pelo
/// prestador (serviço pago "por fora", fora do app). Ver
/// `ProviderFeeRepository`.
enum FeeStatus {
  pendente,
  atrasada,
  bloqueada,
  paga;

  String get label {
    switch (this) {
      case FeeStatus.pendente:
        return 'Pendente';
      case FeeStatus.atrasada:
        return 'Atrasada';
      case FeeStatus.bloqueada:
        return 'Conta Bloqueada';
      case FeeStatus.paga:
        return 'Paga';
    }
  }

  Color get background {
    switch (this) {
      case FeeStatus.pendente:
        return AppColors.svcEmAndamentoBg;
      case FeeStatus.atrasada:
        return AppColors.statusOfflineBg;
      case FeeStatus.bloqueada:
        return AppColors.statusOfflineBg;
      case FeeStatus.paga:
        return AppColors.svcConcluidoBg;
    }
  }

  Color get textColor {
    switch (this) {
      case FeeStatus.pendente:
        return AppColors.svcEmAndamentoText;
      case FeeStatus.atrasada:
        return AppColors.statusOfflineText;
      case FeeStatus.bloqueada:
        return AppColors.destructive;
      case FeeStatus.paga:
        return AppColors.svcConcluidoText;
    }
  }
}

/// Nível profissional do prestador (Sprint V4 — Social/Reputação).
/// Evolui automaticamente conforme o desempenho na plataforma — ver
/// `UserProfile.level` para a lógica de cálculo.
enum ProfessionalLevel {
  bronze,
  prata,
  ouro,
  diamante,
  rubi;

  String get label {
    switch (this) {
      case ProfessionalLevel.bronze:
        return 'Bronze';
      case ProfessionalLevel.prata:
        return 'Prata';
      case ProfessionalLevel.ouro:
        return 'Ouro';
      case ProfessionalLevel.diamante:
        return 'Diamante';
      case ProfessionalLevel.rubi:
        return 'Rubi';
    }
  }

  /// Cor de identidade de cada nível — reaproveita tons já usados no
  /// Design System (ouro/amarelo já existe em `catEletricoFg`,
  /// diamante/azul já existe como `primary`, etc.), sem introduzir
  /// paletas novas fora dos casos de bronze/prata/rubi (metais/gema
  /// que não têm equivalente próximo já definido).
  Color get color {
    switch (this) {
      case ProfessionalLevel.bronze:
        return const Color(0xFFB45309);
      case ProfessionalLevel.prata:
        return const Color(0xFF64748B);
      case ProfessionalLevel.ouro:
        return const Color(0xFFCA8A04);
      case ProfessionalLevel.diamante:
        return AppColors.primary;
      case ProfessionalLevel.rubi:
        return const Color(0xFFBE123C);
    }
  }

  Color get background {
    switch (this) {
      case ProfessionalLevel.bronze:
        return const Color(0xFFFEF3E2);
      case ProfessionalLevel.prata:
        return const Color(0xFFF1F5F9);
      case ProfessionalLevel.ouro:
        return const Color(0xFFFEF9C3);
      case ProfessionalLevel.diamante:
        return AppColors.accent;
      case ProfessionalLevel.rubi:
        return const Color(0xFFFFE4E6);
    }
  }

  IconData get icon {
    switch (this) {
      case ProfessionalLevel.bronze:
        return LucideIcons.medal;
      case ProfessionalLevel.prata:
        return LucideIcons.award;
      case ProfessionalLevel.ouro:
        return LucideIcons.trophy;
      case ProfessionalLevel.diamante:
        return LucideIcons.gem;
      case ProfessionalLevel.rubi:
        return LucideIcons.crown;
    }
  }

  /// Tons do gradiente metálico/gema de cada selo premium (Sprint V4.2
  /// — item 7). `gradientLight` é o realce (topo/brilho) e
  /// `gradientDark` a sombra (base), dando o acabamento premium ao
  /// emblema com a letra "B".
  Color get gradientLight {
    switch (this) {
      case ProfessionalLevel.bronze:
        return const Color(0xFFF0A868);
      case ProfessionalLevel.prata:
        return const Color(0xFFE2E8F0);
      case ProfessionalLevel.ouro:
        return const Color(0xFFFCD34D);
      case ProfessionalLevel.diamante:
        return const Color(0xFF7DD3FC);
      case ProfessionalLevel.rubi:
        return const Color(0xFFFB7185);
    }
  }

  Color get gradientDark {
    switch (this) {
      case ProfessionalLevel.bronze:
        return const Color(0xFF92400E);
      case ProfessionalLevel.prata:
        return const Color(0xFF64748B);
      case ProfessionalLevel.ouro:
        return const Color(0xFFB45309);
      case ProfessionalLevel.diamante:
        return const Color(0xFF0369A1);
      case ProfessionalLevel.rubi:
        return const Color(0xFF9F1239);
    }
  }

  /// Ordem numérica do nível (Bronze = 0 … Rubi = 4) — útil para
  /// telas de progressão e comparações.
  int get rank => index;

  /// Serviços concluídos mínimos para alcançar o nível (Sprint V4.1,
  /// mantido na V4.2 — usado na tela explicativa do Ranking).
  int get minJobs {
    switch (this) {
      case ProfessionalLevel.bronze:
        return 0;
      case ProfessionalLevel.prata:
        return 10;
      case ProfessionalLevel.ouro:
        return 30;
      case ProfessionalLevel.diamante:
        return 80;
      case ProfessionalLevel.rubi:
        return 150;
    }
  }
}

/// Modo de uso do app dentro da MESMA conta — Cliente ou Prestador
/// (Sprint de reorganização de arquitetura). Distinto de `AppMode`
/// (Remoto/Presencial, que é sobre a modalidade do serviço buscado).
/// Todo usuário começa em `cliente`; só pode alternar para `prestador`
/// depois de ter o cadastro profissional aprovado (ver
/// `UserProfile.isApprovedProvider`).
enum UserMode {
  cliente,
  prestador;

  String get label => this == UserMode.cliente ? 'Cliente' : 'Prestador';
}

/// Papel escolhido pelo usuário no cadastro: Cliente ou Profissional.
/// Usado na tela de Autenticação (aba Cadastrar) — equivalente ao estado
/// `isProvider` em `AuthScreen` no App.tsx original.
enum UserRole {
  cliente,
  prestador;

  String get label => this == UserRole.cliente ? 'Sou Cliente' : 'Sou Prestador';
}

/// Tipo de pessoa do prestador (Fase 2 da V2 — cadastro completo).
enum ProviderPersonType {
  pessoaFisica,
  mei,
  empresa;

  String get label {
    switch (this) {
      case ProviderPersonType.pessoaFisica:
        return 'Pessoa Física';
      case ProviderPersonType.mei:
        return 'MEI';
      case ProviderPersonType.empresa:
        return 'Empresa';
    }
  }
}

/// Modalidade de atendimento escolhida pelo prestador no cadastro
/// (Fase 2 da V2). Distinto de `ServiceMode` (usado nos prestadores de
/// exemplo mockados).
enum ProviderAttendanceMode {
  presencial,
  remoto,
  hibrido;

  String get label {
    switch (this) {
      case ProviderAttendanceMode.presencial:
        return 'Presencial';
      case ProviderAttendanceMode.remoto:
        return 'Remoto';
      case ProviderAttendanceMode.hibrido:
        return 'Híbrido';
    }
  }
}

/// Status da verificação de identidade (Fase 10 da V2).
enum VerificationStatus {
  pendente,
  emAnalise,
  aprovado,
  reprovado;

  String get label {
    switch (this) {
      case VerificationStatus.pendente:
        return 'Pendente';
      case VerificationStatus.emAnalise:
        return 'Em análise';
      case VerificationStatus.aprovado:
        return 'Aprovado';
      case VerificationStatus.reprovado:
        return 'Reprovado';
    }
  }
}
