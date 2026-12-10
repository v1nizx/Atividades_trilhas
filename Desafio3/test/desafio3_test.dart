import 'package:desafio3/entrada.dart';
import 'package:desafio3/formato.dart';
import 'package:desafio3/gerenciador_financeiro.dart';
import 'package:desafio3/movimentacao.dart';
import 'package:test/test.dart';

void main() {
  group('GerenciadorFinanceiro', () {
    late GerenciadorFinanceiro gerenciador;

    setUp(() {
      gerenciador = GerenciadorFinanceiro();
    });

    test('cadastra movimentações com identificadores únicos', () {
      final primeira = gerenciador.adicionar(
        descricao: 'Salário',
        valor: 5000,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );
      final segunda = gerenciador.adicionar(
        descricao: 'Mercado',
        valor: 200,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );

      expect(primeira.id, 1);
      expect(segunda.id, 2);
      expect(gerenciador.quantidade, 2);
      expect(gerenciador.listar().map((m) => m.descricao).toList(), [
        'Salário',
        'Mercado',
      ]);
    });

    test('não reutiliza identificadores após remoção', () {
      final primeira = gerenciador.adicionar(
        descricao: 'Primeira',
        valor: 10,
        tipo: TipoMovimentacao.receita,
        categoria: 'Outros',
      );
      gerenciador.remover(primeira.id);
      final segunda = gerenciador.adicionar(
        descricao: 'Segunda',
        valor: 20,
        tipo: TipoMovimentacao.receita,
        categoria: 'Outros',
      );

      expect(segunda.id, 2);
    });

    test('rejeita descrição ou categoria vazias', () {
      expect(
        () => gerenciador.adicionar(
          descricao: '   ',
          valor: 10,
          tipo: TipoMovimentacao.receita,
          categoria: 'Outros',
        ),
        throwsArgumentError,
      );
      expect(
        () => gerenciador.adicionar(
          descricao: 'Válida',
          valor: 10,
          tipo: TipoMovimentacao.receita,
          categoria: '  ',
        ),
        throwsArgumentError,
      );
    });

    test('rejeita valores não positivos ou não finitos', () {
      for (final valor in [0.0, -1.0, double.nan, double.infinity]) {
        expect(
          () => gerenciador.adicionar(
            descricao: 'Teste',
            valor: valor,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Outros',
          ),
          throwsArgumentError,
          reason: 'o valor $valor deveria ser recusado',
        );
      }
    });

    test('calcula receitas, despesas, saldo e gastos por categoria', () async {
      gerenciador.adicionar(
        descricao: 'Salário',
        valor: 5000,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );
      gerenciador.adicionar(
        descricao: 'Freelance',
        valor: 300,
        tipo: TipoMovimentacao.receita,
        categoria: 'Freelance',
      );
      gerenciador.adicionar(
        descricao: 'Mercado',
        valor: 350,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );
      gerenciador.adicionar(
        descricao: 'Ônibus',
        valor: 150,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Transporte',
      );

      final resumo = await gerenciador.gerarResumo(espera: Duration.zero);

      expect(resumo.totalReceitas, closeTo(5300, 0.001));
      expect(resumo.totalDespesas, closeTo(500, 0.001));
      expect(resumo.saldo, closeTo(4800, 0.001));
      expect(resumo.saldoNegativo, isFalse);
      expect(resumo.quantidadeMovimentacoes, 4);
      expect(resumo.quantidadeReceitas, 2);
      expect(resumo.quantidadeDespesas, 2);
      expect(resumo.gastosPorCategoria['Alimentação'], closeTo(350, 0.001));
      expect(resumo.gastosPorCategoria['Transporte'], closeTo(150, 0.001));
      expect(resumo.gastosPorCategoria.containsKey('Salário'), isFalse);
    });

    test('agrupa despesas da mesma categoria', () {
      gerenciador.adicionar(
        descricao: 'Mercado',
        valor: 100,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );
      gerenciador.adicionar(
        descricao: 'Padaria',
        valor: 25.5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );

      final resumo = gerenciador.calcularResumo();

      expect(resumo.gastosPorCategoria['Alimentação'], closeTo(125.5, 0.001));
    });

    test('permite saldo negativo', () {
      gerenciador.adicionar(
        descricao: 'Conta',
        valor: 200,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Contas',
      );

      final resumo = gerenciador.calcularResumo();

      expect(resumo.saldo, closeTo(-200, 0.001));
      expect(resumo.saldoNegativo, isTrue);
    });

    test('filtra por tipo', () {
      gerenciador.adicionar(
        descricao: 'Salário',
        valor: 1000,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );
      gerenciador.adicionar(
        descricao: 'Mercado',
        valor: 100,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );

      expect(
        gerenciador.filtrarPorTipo(TipoMovimentacao.receita),
        hasLength(1),
      );
      expect(
        gerenciador.filtrarPorTipo(TipoMovimentacao.despesa).single.descricao,
        'Mercado',
      );
    });

    test('filtra por categoria sem diferenciar maiúsculas de minúsculas', () {
      gerenciador.adicionar(
        descricao: 'Mercado',
        valor: 100,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );

      expect(gerenciador.filtrarPorCategoria('alimentação'), hasLength(1));
      expect(gerenciador.filtrarPorCategoria('ALIMENTAÇÃO'), hasLength(1));
      expect(gerenciador.filtrarPorCategoria('Lazer'), isEmpty);
    });

    test('remove pelo identificador e devolve false quando não existe', () {
      final movimentacao = gerenciador.adicionar(
        descricao: 'Mercado',
        valor: 100,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );

      expect(gerenciador.remover(99), isFalse);
      expect(gerenciador.remover(movimentacao.id), isTrue);
      expect(gerenciador.quantidade, 0);
      expect(gerenciador.calcularResumo().saldo, 0);
    });

    test('carrega dados de exemplo fictícios', () {
      final quantidade = gerenciador.carregarDadosDeExemplo();
      final resumo = gerenciador.calcularResumo();

      expect(quantidade, 8);
      expect(gerenciador.quantidade, 8);
      expect(resumo.quantidadeReceitas, 2);
      expect(resumo.quantidadeDespesas, 6);
      expect(resumo.saldo, greaterThan(0));
      expect(resumo.gastosPorCategoria, isNotEmpty);
    });
  });

  group('Formatação', () {
    test('formata reais com duas casas e separador de milhar', () {
      expect(formatarMoeda(1234.5), r'R$ 1.234,50');
      expect(formatarMoeda(0), r'R$ 0,00');
      expect(formatarMoeda(-987.65), r'-R$ 987,65');
      expect(formatarMoeda(1000000), r'R$ 1.000.000,00');
      expect(formatarMoeda(42.9, comSinal: true), r'+R$ 42,90');
      expect(formatarMoeda(-42.9, comSinal: true), r'-R$ 42,90');
    });

    test('formata datas no padrão brasileiro', () {
      expect(formatarData(DateTime(2026, 1, 5)), '05/01/2026');
      expect(formatarData(DateTime(2025, 12, 31)), '31/12/2025');
    });

    test('ajusta textos para a largura da tabela', () {
      expect(ajustarTexto('abc', 5), 'abc  ');
      expect(ajustarTexto('abcdefghij', 5), 'abcd…');
      expect(ajustarTexto('  espaços  ', 9), 'espaços  ');
    });

    test('pluraliza e formata percentuais', () {
      expect(pluralizar(1, 'item', 'itens'), '1 item');
      expect(pluralizar(3, 'item', 'itens'), '3 itens');
      expect(formatarPercentual(33.333), '33,3%');
    });
  });

  group('Entrada', () {
    test('interpreta valores com ponto ou vírgula decimal', () {
      expect(interpretarValor('150'), 150);
      expect(interpretarValor('150.50'), 150.5);
      expect(interpretarValor('150,50'), 150.5);
      expect(interpretarValor('1.234,56'), 1234.56);
      expect(interpretarValor(r'R$ 89,90'), 89.9);
      expect(interpretarValor('  42  '), 42);
    });

    test('recusa valores inválidos, zero, negativos ou não finitos', () {
      for (final texto in ['', 'abc', '0', '-10', 'NaN', 'Infinity']) {
        expect(
          interpretarValor(texto),
          isNull,
          reason: '"$texto" deveria ser recusado',
        );
      }
    });
  });

  group('TipoMovimentacao', () {
    test('interpreta as formas aceitas de receita e despesa', () {
      expect(TipoMovimentacao.interpretar('r'), TipoMovimentacao.receita);
      expect(TipoMovimentacao.interpretar('Receita'), TipoMovimentacao.receita);
      expect(TipoMovimentacao.interpretar('1'), TipoMovimentacao.receita);
      expect(TipoMovimentacao.interpretar('d'), TipoMovimentacao.despesa);
      expect(TipoMovimentacao.interpretar('despesa'), TipoMovimentacao.despesa);
      expect(TipoMovimentacao.interpretar('2'), TipoMovimentacao.despesa);
      expect(TipoMovimentacao.interpretar('x'), isNull);
      expect(TipoMovimentacao.interpretar(''), isNull);
    });

    test('valor com sinal soma receitas e subtrai despesas', () {
      final receita = Movimentacao(
        id: 1,
        descricao: 'Salário',
        valor: 100,
        tipo: TipoMovimentacao.receita,
        categoria: 'Salário',
      );
      final despesa = Movimentacao(
        id: 2,
        descricao: 'Mercado',
        valor: 100,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação',
      );

      expect(receita.valorComSinal, 100);
      expect(despesa.valorComSinal, -100);
    });
  });
}
