/// Tipo de uma movimentação: dinheiro que entra ou que sai.
enum TipoMovimentacao {
  receita('Receita', '+'),
  despesa('Despesa', '-');

  const TipoMovimentacao(this.rotulo, this.simbolo);

  /// Nome exibido no terminal.
  final String rotulo;

  /// Símbolo usado em resumos curtos.
  final String simbolo;

  bool get ehReceita => this == TipoMovimentacao.receita;

  /// Interpreta o que o usuário digitou: `r`/`receita`/`1` ou `d`/`despesa`/`2`.
  ///
  /// Devolve `null` quando o texto não corresponde a nenhum tipo.
  static TipoMovimentacao? interpretar(String texto) {
    final normalizado = texto.trim().toLowerCase();
    if (normalizado.isEmpty) return null;
    if (normalizado.startsWith('r') || normalizado == '1') {
      return TipoMovimentacao.receita;
    }
    if (normalizado.startsWith('d') || normalizado == '2') {
      return TipoMovimentacao.despesa;
    }
    return null;
  }
}

/// Uma receita ou despesa registrada no gerenciador.
class Movimentacao {
  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    DateTime? data,
  }) : data = data ?? DateTime.now(),
       assert(id > 0, 'O identificador deve ser positivo.'),
       assert(valor > 0, 'O valor deve ser positivo.');

  /// Identificador único, gerado pelo gerenciador.
  final int id;

  /// Descrição livre informada pelo usuário.
  final String descricao;

  /// Valor em reais, sempre positivo (o tipo define o sinal).
  final double valor;

  /// Se é receita ou despesa.
  final TipoMovimentacao tipo;

  /// Categoria usada para agrupar as despesas.
  final String categoria;

  /// Momento em que a movimentação foi registrada.
  final DateTime data;

  /// Valor com sinal: positivo para receitas, negativo para despesas.
  double get valorComSinal => tipo.ehReceita ? valor : -valor;

  @override
  String toString() =>
      'Movimentacao(id: $id, descricao: $descricao, valor: $valor, '
      'tipo: ${tipo.name}, categoria: $categoria)';
}
