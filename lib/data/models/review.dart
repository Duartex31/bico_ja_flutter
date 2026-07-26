/// Nota detalhada por critério, usada no perfil do prestador.
/// Equivalente a `interface RatingBreakdown`.
class RatingBreakdown {
  final double qualidade;
  final double pontualidade;
  final double comunicacao;
  final double profissionalismo;
  final double custoBeneficio;

  const RatingBreakdown({
    required this.qualidade,
    required this.pontualidade,
    required this.comunicacao,
    required this.profissionalismo,
    required this.custoBeneficio,
  });
}

/// Avaliação exibida no perfil do prestador (lista simples).
/// Equivalente a `interface Review`.
class Review {
  final String name;
  final int rating;
  final String text;
  final String date;
  final bool hasPhoto;

  const Review({
    required this.name,
    required this.rating,
    required this.text,
    required this.date,
    this.hasPhoto = false,
  });
}

/// Critérios usados nas avaliações completas (cliente → prestador).
class ReviewCriteria {
  final double qualidade;
  final double pontualidade;
  final double comunicacao;
  final double profissionalismo;
  final double custoBeneficio;

  /// "Recomendaria novamente" (Sprint V4 — Sistema de Avaliação).
  final bool recommendsAgain;

  const ReviewCriteria({
    required this.qualidade,
    required this.pontualidade,
    required this.comunicacao,
    required this.profissionalismo,
    required this.custoBeneficio,
    this.recommendsAgain = true,
  });
}

/// Critérios usados nas avaliações do prestador sobre o cliente.
class ClientReviewCriteria {
  final double comunicacao;
  final double clareza;
  final double pontualidade;

  const ClientReviewCriteria({
    required this.comunicacao,
    required this.clareza,
    required this.pontualidade,
  });
}
