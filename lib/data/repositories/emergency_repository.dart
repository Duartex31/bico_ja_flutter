import '../mock/mock_categories.dart';
import '../mock/mock_emergencies.dart';
import '../models/emergency_provider.dart';
import '../models/enums.dart';
import '../models/provider.dart' as models;
import '../models/review.dart';
import '../models/service_order.dart';
import 'service_order_repository.dart';

/// Repositório central de prestadores de emergência — usado pelo banner
/// "Emergências 24h" da Home e pela `EmergenciesScreen`.
class EmergencyRepository {
  EmergencyRepository._();
  static final EmergencyRepository instance = EmergencyRepository._();

  List<EmergencyProvider> getAll() => List.unmodifiable(mockEmergencyProviders);

  int get onlineCount => getAll().where((p) => p.online).length;

  String _categoryLabel(String categoryId) {
    final match = mockEmergencyCategories.where((c) => c.id == categoryId);
    return match.isNotEmpty ? match.first.label : 'Emergência';
  }

  /// Botão "Contratar Agora" (Módulo 3) — contratação instantânea: cria
  /// o pedido já como `ServiceOrderStatus.contratado` ("Aguardando
  /// Atendimento"), agendado automaticamente para agora, sem nenhuma
  /// etapa de escolha de data/horário. Aparece imediatamente em
  /// "Serviços em Andamento".
  ///
  /// `ServiceOrder.provider` exige um `Provider` completo — como
  /// `EmergencyProvider` é um modelo mais enxuto (specific de
  /// emergências), sintetizo aqui um `Provider` equivalente a partir
  /// dos mesmos dados, sem alterar o contrato de `ServiceOrder` (que é
  /// usado por todo o app) nem duplicar a estrutura de dados.
  ServiceOrder hireInstantly(EmergencyProvider emergency) {
    final now = DateTime.now();
    final provider = models.Provider(
      id: emergency.id,
      name: emergency.name,
      profession: _categoryLabel(emergency.category),
      rating: emergency.rating,
      reviews: emergency.reviews,
      price: emergency.priceCall,
      location: 'Próximo a você',
      distance: '${emergency.distKm.toStringAsFixed(1)} km',
      verified: true,
      available: emergency.online,
      photo: emergency.photo,
      bio: 'Profissional de emergência disponível 24h.',
      completedJobs: emergency.jobs,
      responseTime: '${emergency.etaMin} min',
      tags: [_categoryLabel(emergency.category)],
      mode: ServiceMode.presencial,
      ratingBreakdown: RatingBreakdown(
        qualidade: emergency.rating,
        pontualidade: emergency.rating,
        comunicacao: emergency.rating,
        profissionalismo: emergency.rating,
        custoBeneficio: emergency.rating,
      ),
      status: emergency.status,
      coverPhotoId: emergency.photo,
      portfolioIds: const [],
      certifications: const [],
      serviceArea: const [],
      phone: emergency.phone,
    );

    final order = ServiceOrder(
      id: ServiceOrderRepository.instance.nextId(),
      provider: provider,
      service: _categoryLabel(emergency.category),
      date: 'Hoje',
      time: '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      status: ServiceOrderStatus.contratado,
      price: emergency.priceCall,
      address: 'Endereço a confirmar com o profissional',
      description: 'Contratação instantânea via Emergências 24h.',
    );
    ServiceOrderRepository.instance.addOrder(order);
    return order;
  }
}
