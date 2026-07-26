import '../mock/mock_services.dart';
import '../models/enums.dart';
import '../models/service_order.dart';

/// Repositório central de pedidos de serviço — usado pelo banner
/// "Serviços em Andamento" da Home e, futuramente, pela `MyServicesScreen`.
class ServiceOrderRepository {
  ServiceOrderRepository._();
  static final ServiceOrderRepository instance = ServiceOrderRepository._();

  List<ServiceOrder> getAll() => List.unmodifiable(mockServices);

  int countByStatus(ServiceOrderStatus status) => getAll().where((s) => s.status == status).length;

  /// Cria um novo pedido — chamado quando o prestador aceita uma
  /// `ServiceRequestTicket` (Módulo 1). Status inicial sempre
  /// `contratado` ("Aguardando Atendimento").
  void addOrder(ServiceOrder order) => mockServices.add(order);

  /// Avança/altera o status de um pedido já existente — usado pelo
  /// prestador para "Iniciar Atendimento" (contratado → emAndamento),
  /// "Finalizar" (emAndamento → concluido) ou "Cancelar" (→ cancelado)
  /// em `MyRequestsScreen` (Módulo 1).
  void updateStatus(int id, ServiceOrderStatus status) {
    final index = mockServices.indexWhere((o) => o.id == id);
    if (index == -1) return;
    mockServices[index] = mockServices[index].copyWith(status: status);
  }

  /// Marca um pedido como pago **pelo aplicativo** ("Pagar Prestador"
  /// — Carteira / Serviços em Andamento / Histórico). Isso quita
  /// o pagamento pelo app (a taxa da plataforma é paga pelo cliente).
  void markPaidViaApp(int id) {
    final index = mockServices.indexWhere((o) => o.id == id);
    if (index == -1) return;
    mockServices[index] = mockServices[index].copyWith(paidViaApp: true);
  }

  /// Marca um pedido como já avaliado pelo cliente (item 4 — sistema
  /// de avaliação). Impede avaliar o mesmo serviço duas vezes.
  void markReviewed(int id) {
    final index = mockServices.indexWhere((o) => o.id == id);
    if (index == -1) return;
    mockServices[index] = mockServices[index].copyWith(reviewed: true);
  }

  /// Próximo ID livre — evita colisão com os pedidos mockados
  /// existentes ao criar um novo pedido a partir de uma solicitação
  /// aceita.
  int nextId() {
    if (mockServices.isEmpty) return 1;
    return mockServices.map((o) => o.id).reduce((a, b) => a > b ? a : b) + 1;
  }
}
