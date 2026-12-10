/// Resumo consolidado das movimentações registradas.
class ResumoFinanceiro {
  const ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.gastosPorCategoria,
    required this.quantidadeMovimentacoes,
    required this.quantidadeReceitas,
    required this.quantidadeDespesas,
  });

  /// Soma de todas as receitas.
  final double totalReceitas;

  /// Soma de todas as despesas.
  final double totalDespesas;

  /// Somatório das despesas agrupado por categoria.
  final Map<String, double> gastosPorCategoria;

  final int quantidadeMovimentacoes;
  final int quantidadeReceitas;
  final int quantidadeDespesas;

  /// Saldo disponível (`receitas - despesas`). Pode ser negativo.
  double get saldo => totalReceitas - totalDespesas;

  bool get saldoNegativo => saldo < 0;

  /// Categorias com o maior gasto primeiro.
  List<MapEntry<String, double>> get gastosOrdenados {
    final entradas = gastosPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entradas;
  }
}
