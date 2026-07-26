/// Tipo de lançamento no extrato da carteira.
enum WalletTransactionType { entrada, saida }

/// Lançamento do extrato (Fase 7 da V2) — derivado dos pedidos de
/// serviço concluídos (`ServiceOrder`), não uma lista mockada à parte,
/// para não duplicar dados que já existem no app.
class WalletTransaction {
  final String title;
  final String date;
  final double amount;
  final WalletTransactionType type;

  const WalletTransaction({
    required this.title,
    required this.date,
    required this.amount,
    required this.type,
  });
}
