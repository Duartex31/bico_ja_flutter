import '../mock/mock_providers.dart';
import '../models/address_data.dart';
import '../models/enums.dart';
import '../models/provider.dart';
import '../models/service_order.dart';
import '../models/service_request_ticket.dart';
import 'service_order_repository.dart';

/// Repositório central do fluxo de solicitação de serviços (Módulo 1).
///
/// Mantém a lista de `ServiceRequestTicket` (solicitações aguardando
/// decisão do prestador) em memória — mesmo padrão dos demais
/// repositórios do app (mock em memória, sem backend ainda). Ao aceitar
/// uma solicitação, delega a criação do `ServiceOrder` para
/// `ServiceOrderRepository`, reaproveitando o repositório e o modelo já
/// existentes em vez de duplicar a lógica de pedidos.
class ServiceRequestRepository {
  ServiceRequestRepository._() {
    // Seed com uma solicitação de exemplo pendente, para a tela do
    // prestador (`MyRequestsScreen`) não abrir vazia — mesmo padrão dos
    // demais mocks do app (ex.: `mockServices`, `mockChats`).
    _tickets.add(
      ServiceRequestTicket(
        id: 1,
        provider: mockProviders[4], // Roberto Silva (Pintor)
        service: 'Pintura de Quarto',
        description: 'Preciso pintar um quarto de 3x4m, cor branca fosca. Material por conta do cliente.',
        mode: AppMode.presencial,
        date: '20/06',
        time: '09:00',
        address: const AddressData(
          cep: '05422-001',
          street: 'Rua dos Pinheiros',
          number: '234',
          complement: 'Apto 12',
          neighborhood: 'Pinheiros',
          city: 'São Paulo',
          state: 'SP',
        ),
        decisionStatus: RequestDecisionStatus.pendente,
      ),
    );
  }

  static final ServiceRequestRepository instance = ServiceRequestRepository._();

  final List<ServiceRequestTicket> _tickets = [];

  List<ServiceRequestTicket> getAll() => List.unmodifiable(_tickets);

  /// Solicitações que ainda precisam de uma decisão do prestador —
  /// exibidas em "Novas Solicitações" na `MyRequestsScreen`.
  List<ServiceRequestTicket> getPending() =>
      getAll().where((t) => t.decisionStatus == RequestDecisionStatus.pendente || t.decisionStatus == RequestDecisionStatus.negociando).toList();

  int _nextId() {
    if (_tickets.isEmpty) return 1;
    return _tickets.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
  }

  /// Cria uma nova solicitação — chamado por `ServiceRequestScreen` ao
  /// confirmar (Módulo 1, primeiro passo do fluxo).
  ServiceRequestTicket create({
    required Provider provider,
    required String service,
    required String description,
    required AppMode mode,
    required String date,
    required String time,
    required AddressData address,
  }) {
    final ticket = ServiceRequestTicket(
      id: _nextId(),
      provider: provider,
      service: service,
      description: description,
      mode: mode,
      date: date,
      time: time,
      address: address,
      decisionStatus: RequestDecisionStatus.pendente,
    );
    _tickets.add(ticket);
    return ticket;
  }

  void _updateTicket(int id, ServiceRequestTicket Function(ServiceRequestTicket) update) {
    final index = _tickets.indexWhere((t) => t.id == id);
    if (index == -1) return;
    _tickets[index] = update(_tickets[index]);
  }

  /// Prestador aceita — cria o `ServiceOrder` correspondente (status
  /// inicial "Aguardando Atendimento") em `ServiceOrderRepository`, sem
  /// duplicar a lógica de pedidos já existente.
  void accept(int id) {
    final ticket = _tickets.firstWhere((t) => t.id == id, orElse: () => throw StateError('Ticket $id não encontrado'));
    _updateTicket(id, (t) => t.copyWith(decisionStatus: RequestDecisionStatus.aceita));

    ServiceOrderRepository.instance.addOrder(
      ServiceOrder(
        id: ServiceOrderRepository.instance.nextId(),
        provider: ticket.provider,
        service: ticket.service,
        date: ticket.date,
        time: ticket.time,
        status: ServiceOrderStatus.contratado,
        price: ticket.provider.price,
        address: '${ticket.address.street}, ${ticket.address.number} · ${ticket.address.neighborhood}',
        description: ticket.description,
      ),
    );
  }

  void decline(int id) => _updateTicket(id, (t) => t.copyWith(decisionStatus: RequestDecisionStatus.recusada));

  void cancel(int id) => _updateTicket(id, (t) => t.copyWith(decisionStatus: RequestDecisionStatus.cancelada));

  /// Prestador propõe uma contraproposta (ex.: outro horário/valor) —
  /// o cliente veria essa nota em uma próxima etapa (fora do escopo
  /// desta implementação: acompanhamento pelo lado do cliente já existe
  /// via `RequestSuccessView`/aba Conversas).
  void negotiate(int id, String note) =>
      _updateTicket(id, (t) => t.copyWith(decisionStatus: RequestDecisionStatus.negociando, negotiationNote: note));
}
