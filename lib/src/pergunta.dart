/// Representa uma pergunta do quiz com quatro alternativas (A, B, C, D).
class Pergunta {
  final String enunciado;
  final List<String> alternativas; // sempre 4 itens
  final int indiceCorreto; // 0 = A, 1 = B, 2 = C, 3 = D

  const Pergunta(this.enunciado, this.alternativas, this.indiceCorreto);

  String get letraCorreta => String.fromCharCode(65 + indiceCorreto);
}
