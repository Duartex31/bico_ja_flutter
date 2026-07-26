import 'enums.dart';

/// Proposta enviada por um prestador a uma oportunidade do Social
/// (Sprint V4).
class SocialProposal {
  final int id;
  final int opportunityId;
  final String providerName;
  final String providerPhotoId;
  final ProfessionalLevel providerLevel;
  final double amount;
  final String deadline;
  final String message;
  final bool hasPortfolioAttached;
  final String submittedAt;

  const SocialProposal({
    required this.id,
    required this.opportunityId,
    required this.providerName,
    required this.providerPhotoId,
    required this.providerLevel,
    required this.amount,
    required this.deadline,
    required this.message,
    required this.submittedAt,
    this.hasPortfolioAttached = false,
  });
}
