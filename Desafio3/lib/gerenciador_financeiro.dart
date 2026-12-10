import 'dart:async';

import 'movimentacao.dart';
import 'resumo_financeiro.dart';

/// Serviço com as regras financeiras do gerenciador.
///
/// As movimentações ficam em memória, em uma [List], e as despesas são
/// agrupadas por categoria em um [Map] no momento do resumo.
class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  /// Quantidade de movimentações registradas.
  int get quantidade => _movimentacoes.length;

  /// `true` quando ainda não há nenhuma movimentação.
  bool get vazio => _movimentacoes.isEmpty;

  /// Lista somente leitura das movimentações, na ordem de cadastro.
  List<Movimentacao> listar() => List.unmodifiable(_movimentacoes);

  /// Busca uma movimentação pelo identificador.
  Movimentacao? buscarPorId(int id) {
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.id == id) return movimentacao;
    }
    return null;
  }

  /// Cadastra uma movimentação e devolve o registro criado.
  ///
  /// Lança [ArgumentError] para descrição/categoria vazias ou valores
  /// que não sejam numéricos, positivos e finitos.
  Movimentacao adicionar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
    DateTime? data,
  }) {
    final descricaoLimpa = descricao.trim();
    final categoriaLimpa = categoria.trim();

    if (descricaoLimpa.isEmpty) {
      throw ArgumentError('A descrição não pode ficar vazia.');
    }
    if (categoriaLimpa.isEmpty) {
      throw ArgumentError('A categoria não pode ficar vazia.');
    }
    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('O valor deve ser numérico, positivo e finito.');
    }

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricaoLimpa,
      valor: valor,
      tipo: tipo,
      categoria: categoriaLimpa,
      data: data,
    );
    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  /// Movimentações de um tipo (receita ou despesa).
  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) => _movimentacoes
      .where((movimentacao) => movimentacao.tipo == tipo)
      .toList();

  /// Movimentações de uma categoria, sem diferenciar maiúsculas de minúsculas.
  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final chave = categoria.trim().toLowerCase();
    if (chave.isEmpty) return [];
    return _movimentacoes
        .where((movimentacao) => movimentacao.categoria.toLowerCase() == chave)
        .toList();
  }

  /// Categorias já usadas, sem repetição e em ordem alfabética.
  List<String> get categorias {
    final unicas = <String>{};
    for (final movimentacao in _movimentacoes) {
      unicas.add(movimentacao.categoria);
    }
    final lista = unicas.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return lista;
  }

  /// Remove uma movimentação pelo identificador.
  ///
  /// Devolve `true` se algo foi removido e `false` se o ID não existia.
  bool remover(int id) {
    final indice = _movimentacoes.indexWhere(
      (movimentacao) => movimentacao.id == id,
    );
    if (indice < 0) return false;
    _movimentacoes.removeAt(indice);
    return true;
  }

  /// Calcula o resumo financeiro: receitas, despesas, saldo e gastos por
  /// categoria.
  ResumoFinanceiro calcularResumo() {
    var totalReceitas = 0.0;
    var totalDespesas = 0.0;
    var quantidadeReceitas = 0;
    var quantidadeDespesas = 0;
    final gastosPorCategoria = <String, double>{};

    for (final movimentacao in _movimentacoes) {
      if (movimentacao.tipo == TipoMovimentacao.receita) {
        totalReceitas += movimentacao.valor;
        quantidadeReceitas++;
      } else {
        totalDespesas += movimentacao.valor;
        quantidadeDespesas++;
        gastosPorCategoria.update(
          movimentacao.categoria,
          (total) => total + movimentacao.valor,
          ifAbsent: () => movimentacao.valor,
        );
      }
    }

    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      gastosPorCategoria: Map<String, double>.unmodifiable(gastosPorCategoria),
      quantidadeMovimentacoes: _movimentacoes.length,
      quantidadeReceitas: quantidadeReceitas,
      quantidadeDespesas: quantidadeDespesas,
    );
  }

  /// Versão assíncrona do resumo, simulando o carregamento dos cálculos
  /// com [Future.delayed].
  Future<ResumoFinanceiro> gerarResumo({
    Duration espera = const Duration(milliseconds: 800),
  }) async {
    if (espera > Duration.zero) {
      await Future<void>.delayed(espera);
    }
    return calcularResumo();
  }

  /// Cadastra movimentações fictícias para testar o programa rapidamente.
  ///
  /// Devolve quantas movimentações foram adicionadas.
  int carregarDadosDeExemplo() {
    final hoje = DateTime.now();
    const exemplos = [
      (
        descricao: 'Salário mensal',
        valor: 5200.0,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
        diasAtras: 20,
      ),
      (
        descricao: 'Freelance de site',
        valor: 800.0,
        tipo: TipoMovimentacao.receita,
        categoria: 'Freelance',
        diasAtras: 12,
      ),
      (
        descricao: 'Aluguel',
        valor: 1500.0,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Moradia',
        diasAtras: 18,
      ),
      (
        descricao: 'Mercado do mês',
        valor: 640.35,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
        diasAtras: 10,
      ),
      (
        descricao: 'Ônibus e metrô',
        valor: 180.0,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Transporte',
        diasAtras: 9,
      ),
      (
        descricao: 'Cinema com amigos',
        valor: 75.5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Lazer',
        diasAtras: 6,
      ),
      (
        descricao: 'Farmácia',
        valor: 42.9,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Saúde',
        diasAtras: 4,
      ),
      (
        descricao: 'Curso de Dart',
        valor: 120.0,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Educação',
        diasAtras: 2,
      ),
    ];

    for (final exemplo in exemplos) {
      adicionar(
        descricao: exemplo.descricao,
        valor: exemplo.valor,
        tipo: exemplo.tipo,
        categoria: exemplo.categoria,
        data: hoje.subtract(Duration(days: exemplo.diasAtras)),
      );
    }
    return exemplos.length;
  }
}
