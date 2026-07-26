import 'enums.dart';
import 'provider.dart';

/// Pedido de serviço contratado pelo cliente.
/// Equivalente a `interface ServiceOrder`.
class ServiceOrder {
  final int id;
  final Provider provider;
  final String service;
  final String date;
  final String time;
  final ServiceOrderStatus status;
  final String price;
  final String address;
  final String description;

  /// `true` quando o cliente pagou o serviço **pelo aplicativo** (botão
  /// "Pagar Prestador" — Carteira / Serviços em Andamento / Histórico),
  /// já incluindo a taxa da plataforma paga pelo cliente. Padrão `false`
  /// para não alterar o comportamento de nenhum pedido já existente.
  final bool paidViaApp;

  /// `true` quando o cliente já avaliou este serviço (item 4 da Sprint
  /// V4.1). Evita avaliar o mesmo serviço duas vezes. Padrão `false`.
  final bool reviewed;

  const ServiceOrder({
    required this.id,
    required this.provider,
    required this.service,
    required this.date,
    required this.time,
    required this.status,
    required this.price,
    required this.address,
    required this.description,
    this.paidViaApp = false,
    this.reviewed = false,
  });

  /// Adição pontual para o Módulo 1 (sistema de solicitação de
  /// serviços) — permite ao prestador avançar o status de um
  /// atendimento já aceito (Aguardando Atendimento → Em Andamento →
  /// Finalizado, ou → Cancelado), e ao cliente marcar o pagamento pelo
  /// app ("Pagar Prestador") — sem alterar nenhum outro campo.
  ServiceOrder copyWith({ServiceOrderStatus? status, bool? paidViaApp, bool? reviewed}) {
    return ServiceOrder(
      id: id,
      provider: provider,
      service: service,
      date: date,
      time: time,
      status: status ?? this.status,
      price: price,
      address: address,
      description: description,
      paidViaApp: paidViaApp ?? this.paidViaApp,
      reviewed: reviewed ?? this.reviewed,
    );
  }
}
