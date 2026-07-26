import 'address_data.dart';
import 'enums.dart';
import 'provider.dart';

/// Solicitação de serviço enviada pelo cliente, aguardando decisão do
/// prestador (Módulo 1 — Sistema completo de solicitação de serviços).
///
/// Fluxo: cliente cria (`ServiceRequestScreen`) → prestador decide
/// (Aceitar/Recusar/Negociar/Cancelar em `MyRequestsScreen`) → se
/// aceita, vira um `ServiceOrder` (ver `ServiceRequestRepository.accept`).
class ServiceRequestTicket {
  final int id;
  final Provider provider;
  final String service;
  final String description;
  final AppMode mode;
  final String date;
  final String time;
  final AddressData address;
  final RequestDecisionStatus decisionStatus;

  /// Contraproposta do prestador, preenchida ao negociar.
  final String? negotiationNote;

  const ServiceRequestTicket({
    required this.id,
    required this.provider,
    required this.service,
    required this.description,
    required this.mode,
    required this.date,
    required this.time,
    required this.address,
    required this.decisionStatus,
    this.negotiationNote,
  });

  ServiceRequestTicket copyWith({
    RequestDecisionStatus? decisionStatus,
    String? negotiationNote,
  }) {
    return ServiceRequestTicket(
      id: id,
      provider: provider,
      service: service,
      description: description,
      mode: mode,
      date: date,
      time: time,
      address: address,
      decisionStatus: decisionStatus ?? this.decisionStatus,
      negotiationNote: negotiationNote ?? this.negotiationNote,
    );
  }
}
