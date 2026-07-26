import 'enums.dart';

/// Oportunidade publicada no módulo Social (Sprint V4) — um cliente
/// publica um serviço (Social Presencial) ou um projeto (Social
/// Digital); prestadores enviam propostas. Nunca mistura os dois:
/// `mode` determina em qual feed a oportunidade aparece.
class SocialOpportunity {
  final int id;
  final String clientName;
  final String clientPhotoId;
  final String title;
  final String description;
  final String category;
  final double budgetMin;
  final double budgetMax;
  final String deadline;
  final List<String> imagePaths;
  final bool urgent;

  /// Só preenchido quando `mode == AppMode.presencial`.
  final String? location;

  final AppMode mode;
  final int proposalsCount;
  final String postedAt;
  final String timeRemainingLabel;

  const SocialOpportunity({
    required this.id,
    required this.clientName,
    required this.clientPhotoId,
    required this.title,
    required this.description,
    required this.category,
    required this.budgetMin,
    required this.budgetMax,
    required this.deadline,
    required this.mode,
    required this.postedAt,
    required this.timeRemainingLabel,
    this.imagePaths = const [],
    this.urgent = false,
    this.location,
    this.proposalsCount = 0,
  });

  String get budgetLabel {
    String fmt(double v) => 'R\$ ${v.toStringAsFixed(0)}';
    if (budgetMin == budgetMax) return fmt(budgetMin);
    return '${fmt(budgetMin)} - ${fmt(budgetMax)}';
  }

  SocialOpportunity copyWith({int? proposalsCount}) {
    return SocialOpportunity(
      id: id,
      clientName: clientName,
      clientPhotoId: clientPhotoId,
      title: title,
      description: description,
      category: category,
      budgetMin: budgetMin,
      budgetMax: budgetMax,
      deadline: deadline,
      mode: mode,
      postedAt: postedAt,
      timeRemainingLabel: timeRemainingLabel,
      imagePaths: imagePaths,
      urgent: urgent,
      location: location,
      proposalsCount: proposalsCount ?? this.proposalsCount,
    );
  }
}
