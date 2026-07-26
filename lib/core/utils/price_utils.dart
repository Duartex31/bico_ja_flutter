/// Utilitários de preço para `ServiceRequestScreen`.
///
/// Nota de fidelidade: no protótipo original os valores da taxa e do
/// total no resumo são texto **fixo** (ex.: `~R$ 8,00`, `~R$ 88,00`),
/// independente do prestador. Aqui calculamos de verdade a partir do
/// preço-base de cada prestador, para que a taxa pedida seja sempre
/// exata — o rótulo "Taxa Bico Já (X%)" e o layout permanecem idênticos
/// ao original.
library;

/// Extrai o valor numérico de textos como "R$ 80/h", "R$ 150/dia",
/// "R$ 200/cômodo", "R$ 350/sessão". Retorna 0 se não conseguir parsear.
double parseBasePrice(String priceText) {
  final match = RegExp(r'[\d.,]+').firstMatch(priceText);
  if (match == null) return 0;
  final raw = match.group(0)!.replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(raw) ?? 0;
}

/// Taxa fixa do app — 10%, conforme especificado. Único ponto de
/// verdade: qualquer tela/resumo que precise da taxa deve importar esta
/// constante em vez de repetir o número.
const double kAppFeeRate = 0.10;

/// Rótulo pronto para exibição (ex.: "10%"), já formatado a partir de
/// `kAppFeeRate` — evita hardcode do percentual em textos de UI.
String get kAppFeeRateLabel => '${(kAppFeeRate * 100).toStringAsFixed(0)}%';

String formatBRL(double value) {
  final fixed = value.toStringAsFixed(2).replaceAll('.', ',');
  return 'R\$ $fixed';
}
