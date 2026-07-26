import '../../core/utils/price_utils.dart';
import '../models/enums.dart';
import '../models/service_order.dart';
import '../models/wallet_transaction.dart';
import 'service_order_repository.dart';

/// Repositório da Carteira do Prestador.
///
/// Deriva saldo/ganhos/extrato a partir dos `ServiceOrder` já existentes
/// em `ServiceOrderRepository` — não introduz uma fonte de dados nova
/// nem duplicada.
///
/// **Regra financeira correta (corrigida nesta sprint):** a taxa da
/// plataforma (`kAppFeeRate`, 10%) é paga pelo **Cliente**, somada ao
/// valor do serviço no momento da contratação (ver `PriceSummary` em
/// `ServiceRequestScreen` — "Você paga: serviço + taxa"). O Prestador
/// recebe o valor do serviço **integralmente**, sem nenhum desconto.
/// Antes desta correção, a taxa também era subtraída aqui do saldo do
/// prestador — um duplo desconto incorreto, já removido.
///
/// A única exceção continua sendo o pagamento "por fora" (fora do
/// app): nesse caso o prestador não recebe nada pelo app, e ele mesmo
/// fica responsável por repassar a taxa devida à plataforma —
/// controlado à parte por `ProviderFeeRepository` (regra do Termo de
/// Uso, item 6), e não afeta o cálculo de saldo normal abaixo.
///
/// Fase futura (gateway de pagamento real): os métodos abaixo passam a
/// consultar a API do gateway em vez de derivar dos pedidos locais — a
/// assinatura pública não muda, então `WalletScreen` não precisa ser
/// alterada quando isso acontecer. Nenhum pagamento/saque real é
/// processado nesta versão.
class WalletRepository {
  WalletRepository._();
  static final WalletRepository instance = WalletRepository._();

  /// Saques realizados nesta sessão (mock — sem gateway real ainda).
  final List<WalletTransaction> _withdrawals = [];

  List<WalletTransaction> getExtract() {
    final orders = ServiceOrderRepository.instance.getAll();
    final entradas = orders
        .where((o) => o.status == ServiceOrderStatus.concluido)
        .map((o) => WalletTransaction(
              title: o.service,
              date: o.date,
              amount: parseBasePrice(o.price),
              type: WalletTransactionType.entrada,
            ));
    // Mais recentes primeiro: saques no topo, seguidos dos ganhos.
    return [..._withdrawals.reversed, ...entradas];
  }

  /// Total ganho com serviços concluídos — valor **integral** do
  /// serviço, sem desconto de taxa (a taxa é paga pelo cliente, à
  /// parte).
  double get totalEarnings =>
      getExtract().where((t) => t.type == WalletTransactionType.entrada).fold(0, (sum, t) => sum + t.amount);

  /// Apenas informativo — quanto o cliente pagou de taxa da plataforma
  /// somado a todos os serviços do prestador (não é descontado do
  /// saldo; exibido só para transparência de quanto a plataforma
  /// arrecadou com os serviços dele).
  double get platformFeeChargedToClients => totalEarnings * kAppFeeRate;

  double get totalWithdrawn => _withdrawals.fold(0, (sum, t) => sum + t.amount);

  /// Saldo disponível — ganhos integrais menos os saques já feitos.
  /// Sem desconto de taxa: ela é paga pelo cliente, não pelo prestador.
  double get balance => totalEarnings - totalWithdrawn;

  double get totalIn => totalEarnings;
  double get totalOut => totalWithdrawn;

  /// Botão "Sacar" — registra o saque no extrato, se houver saldo
  /// suficiente. Retorna `true` se o saque foi realizado.
  bool withdraw(double amount) {
    if (amount <= 0 || amount > balance) return false;
    _withdrawals.add(WalletTransaction(title: 'Saque', date: 'Hoje', amount: amount, type: WalletTransactionType.saida));
    return true;
  }

  /// Serviços concluídos que o cliente ainda não pagou **pelo app**
  /// (botão "Pagar Prestador") — mesma lista de base que
  /// `ProviderFeeRepository` usa para calcular as taxas pendentes,
  /// só que vista pelo lado do cliente.
  List<ServiceOrder> getPendingProviderPayments() =>
      ServiceOrderRepository.instance.getAll().where((o) => o.status == ServiceOrderStatus.concluido && !o.paidViaApp).toList();

  /// Cliente paga o serviço + a taxa da plataforma pelo app — quita a
  /// pendência (e, de quebra, qualquer taxa da plataforma associada
  /// que ficaria a cargo do prestador se o pagamento fosse por fora).
  void payProvider(int orderId) => ServiceOrderRepository.instance.markPaidViaApp(orderId);
}
