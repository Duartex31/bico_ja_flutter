import '../models/models.dart';
import 'mock_providers.dart';

/// Avaliações dadas pelo cliente — porta fiel de `const REVIEWS_GIVEN`.
final List<ClientReview> mockReviewsGiven = [
  ClientReview(
    id: 1,
    provider: mockProviders[0],
    date: '14 Jun 2025',
    overall: 5,
    comment: 'Carlos foi extremamente profissional e pontual. Resolveu o problema '
        'elétrico em menos de 1 hora. Recomendo a todos!',
    hasPhoto: true,
    criteria: const ReviewCriteria(
      qualidade: 5,
      pontualidade: 5,
      comunicacao: 5,
      profissionalismo: 5,
      custoBeneficio: 4,
    ),
  ),
  ClientReview(
    id: 2,
    provider: mockProviders[1],
    date: '10 Jun 2025',
    overall: 5,
    comment: 'Casa ficou impecável! Ana trabalha com muito capricho e usa produtos '
        'de ótima qualidade.',
    criteria: const ReviewCriteria(
      qualidade: 5,
      pontualidade: 4,
      comunicacao: 5,
      profissionalismo: 5,
      custoBeneficio: 5,
    ),
  ),
  ClientReview(
    id: 3,
    provider: mockProviders[3],
    date: '5 Jun 2025',
    overall: 5,
    comment: 'Juliana é uma professora incrível. Meu filho melhorou muito em '
        'Matemática em poucas aulas.',
    hasPhoto: false,
    criteria: const ReviewCriteria(
      qualidade: 5,
      pontualidade: 5,
      comunicacao: 5,
      profissionalismo: 5,
      custoBeneficio: 5,
    ),
  ),
];

/// Avaliações recebidas pelo prestador — porta fiel de `const REVIEWS_RECEIVED`.
final List<ReceivedReview> mockReviewsReceived = [
  const ReceivedReview(
    id: 1,
    clientName: 'Carlos Oliveira',
    date: '14 Jun 2025',
    overall: 5,
    comment: 'Excelente cliente! Muito educado, deixou tudo bem explicado e o '
        'ambiente estava organizado para o trabalho.',
    criteria: ClientReviewCriteria(comunicacao: 5, clareza: 5, pontualidade: 5),
  ),
  const ReceivedReview(
    id: 2,
    clientName: 'Ana Santos',
    date: '10 Jun 2025',
    overall: 4,
    comment: 'Cliente atenciosa e o local estava bem preparado. Solicitação foi '
        'clara e objetiva.',
    criteria: ClientReviewCriteria(comunicacao: 4, clareza: 5, pontualidade: 4),
  ),
];
