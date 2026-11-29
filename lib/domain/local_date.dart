/// Dia local (aaaa-mm-dd) de um instante já convertido para o fuso do aparelho.
String localDateOf(DateTime local) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}';
}
