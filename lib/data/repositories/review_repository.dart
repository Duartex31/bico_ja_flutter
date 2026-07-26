import '../mock/mock_reviews.dart';
import '../models/client_review.dart';
import '../models/provider.dart';
import '../models/review.dart';
import '../models/service_order.dart';

/// Repositório central de avaliações — usado por `MyReviewsScreen`, pela
/// `RateServiceScreen` e pelo perfil do profissional.
///
/// Sprint V4.2 (item 2): além de registrar a avaliação, mantém em
/// memória as notas novas por prestador (`_newRatingsByProvider`), para
/// que a nota exibida no perfil e nos cards seja atualizada
/// IMEDIATAMENTE após o envio.
class ReviewRepository {
  ReviewRepository._();
  static final ReviewRepository instance = ReviewRepository._();

  /// Notas novas recebidas por prestador (chave = nome), nesta sessão.
  final Map<String, List<int>> _newRatingsByProvider = {};

  List<ClientReview> getGiven() => List.unmodifiable(mockReviewsGiven);
  List<ReceivedReview> getReceived() => List.unmodifiable(mockReviewsReceived);

  int _nextGivenId() => mockReviewsGiven.isEmpty ? 1 : mockReviewsGiven.map((r) => r.id).reduce((a, b) => a > b ? a : b) + 1;
  int _nextReceivedId() => mockReviewsReceived.isEmpty ? 1 : mockReviewsReceived.map((r) => r.id).reduce((a, b) => a > b ? a : b) + 1;

  /// Nota "ao vivo" do prestador: média ponderada entre a nota mockada
  /// original (com sua quantidade) e as novas notas desta sessão.
  double liveRatingFor(Provider provider) {
    final novas = _newRatingsByProvider[provider.name] ?? const [];
    if (novas.isEmpty) return provider.rating;
    final baseCount = provider.reviews;
    final baseSum = provider.rating * baseCount;
    final novasSum = novas.fold<int>(0, (a, b) => a + b);
    final total = baseCount + novas.length;
    if (total == 0) return provider.rating;
    return (baseSum + novasSum) / total;
  }

  /// Quantidade "ao vivo" de avaliações (original + novas).
  int liveCountFor(Provider provider) {
    final novas = _newRatingsByProvider[provider.name] ?? const [];
    return provider.reviews + novas.length;
  }

  /// Registra a avaliação feita pelo Cliente após um serviço finalizado.
  /// Atualiza a nota ao vivo do prestador (item 2 da Sprint V4.2).
  void submitReview({
    required ServiceOrder order,
    required int overall,
    required double quality,
    required double communication,
    required double punctuality,
    required double costBenefit,
    required bool recommendsAgain,
    String comment = '',
  }) {
    _newRatingsByProvider.putIfAbsent(order.provider.name, () => []).add(overall);

    mockReviewsGiven.insert(
      0,
      ClientReview(
        id: _nextGivenId(),
        provider: order.provider,
        date: 'agora',
        overall: overall,
        comment: comment,
        criteria: ReviewCriteria(
          qualidade: quality,
          pontualidade: punctuality,
          comunicacao: communication,
          profissionalismo: quality, // sem campo próprio no formulário; espelha qualidade
          custoBeneficio: costBenefit,
          recommendsAgain: recommendsAgain,
        ),
      ),
    );

    mockReviewsReceived.insert(
      0,
      ReceivedReview(
        id: _nextReceivedId(),
        clientName: 'Você',
        date: 'agora',
        overall: overall,
        comment: comment,
        criteria: ClientReviewCriteria(
          comunicacao: communication,
          clareza: quality,
          pontualidade: punctuality,
        ),
      ),
    );
  }

  /// Versão da avaliação a partir do Perfil do Profissional (item 2 da
  /// Sprint V4.2), sem um `ServiceOrder` específico. Atualiza a nota ao
  /// vivo e registra a avaliação recebida.
  void submitReviewForProvider({
    required Provider provider,
    required int overall,
    required double quality,
    required double communication,
    required double punctuality,
    required double costBenefit,
    required bool recommendsAgain,
    String comment = '',
  }) {
    _newRatingsByProvider.putIfAbsent(provider.name, () => []).add(overall);

    mockReviewsReceived.insert(
      0,
      ReceivedReview(
        id: _nextReceivedId(),
        clientName: 'Você',
        date: 'agora',
        overall: overall,
        comment: comment,
        criteria: ClientReviewCriteria(
          comunicacao: communication,
          clareza: quality,
          pontualidade: punctuality,
        ),
      ),
    );
  }

  /// Média geral das avaliações recebidas.
  double get receivedAverage {
    final all = getReceived();
    if (all.isEmpty) return 0;
    return all.map((r) => r.overall).reduce((a, b) => a + b) / all.length;
  }

  int get receivedCount => getReceived().length;
}
