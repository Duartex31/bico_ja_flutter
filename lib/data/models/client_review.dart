import 'provider.dart';
import 'review.dart';

/// Avaliação que o cliente deu a um prestador (tela MyReviewsScreen — aba "dadas").
/// Equivalente a `interface ClientReview`.
class ClientReview {
  final int id;
  final Provider provider;
  final String date;
  final int overall;
  final String comment;
  final bool hasPhoto;
  final ReviewCriteria criteria;

  const ClientReview({
    required this.id,
    required this.provider,
    required this.date,
    required this.overall,
    required this.comment,
    required this.criteria,
    this.hasPhoto = false,
  });
}

/// Avaliação que o prestador recebeu de um cliente (tela MyReviewsScreen — aba "recebidas").
/// Equivalente a `interface ReceivedReview`.
class ReceivedReview {
  final int id;
  final String clientName;
  final String date;
  final int overall;
  final String comment;
  final ClientReviewCriteria criteria;

  const ReceivedReview({
    required this.id,
    required this.clientName,
    required this.date,
    required this.overall,
    required this.comment,
    required this.criteria,
  });
}
