class Pergunta {
  final String enunciado;

  final List<String> alternativas;

  final String correta;

  const Pergunta({
    required this.enunciado,
    required this.alternativas,
    required this.correta,
  });

  /// Índice (0-3) da alternativa correta dentro de [alternativas].
  int get indiceCorreto => correta.trim().toUpperCase().codeUnitAt(0) - 65;

  /// Texto da alternativa correta.
  String get textoCorreto => alternativas[indiceCorreto];
}
