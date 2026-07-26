/// Extrai o primeiro nome de um nome completo — usado na saudação da
/// Home (e em qualquer outro lugar que precise só do primeiro nome).
/// Retorna `null` se `fullName` for nulo ou vazio.
String? firstNameOf(String? fullName) {
  if (fullName == null) return null;
  final trimmed = fullName.trim();
  if (trimmed.isEmpty) return null;
  return trimmed.split(RegExp(r'\s+')).first;
}
