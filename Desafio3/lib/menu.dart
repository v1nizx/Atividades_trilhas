import 'entrada.dart';
import 'formato.dart';
import 'gerenciador_financeiro.dart';
import 'movimentacao.dart';
import 'resumo_financeiro.dart';

/// Interface de terminal do gerenciador financeiro.
///
/// Cuida da leitura dos dados, da validação da conversa com o usuário e da
/// apresentação das informações. As regras de negócio ficam em
/// [GerenciadorFinanceiro].
class MenuTerminal {
  MenuTerminal(this._gerenciador);

  final GerenciadorFinanceiro _gerenciador;

  static const String nomeDoApp = 'FinanTrilha';
  static const String slogan = 'Seu dinheiro na trilha certa.';
  static const String versao = '1.0.0';

  static const List<String> _categoriasDeReceita = [
    'Salário',
    'Freelance',
    'Investimentos',
    'Presente',
    'Outros',
  ];

  static const List<String> _categoriasDeDespesa = [
    'Alimentação',
    'Moradia',
    'Transporte',
    'Saúde',
    'Lazer',
    'Educação',
    'Contas',
    'Outros',
  ];

  /// Executa o menu até o usuário escolher sair (ou a entrada terminar).
  Future<void> executar() async {
    _mostrarBoasVindas();

    var continuar = true;
    while (continuar) {
      _desenharMenu();
      final opcao = lerLinha('  Opção: ').trim();
      try {
        continuar = await _executarOpcao(opcao);
      } on EntradaEncerrada {
        rethrow;
      } catch (erro) {
        // Nada aqui deve derrubar o programa: avisa e volta ao menu.
        print('');
        print('  ✖  Não foi possível concluir: $erro');
        print('     Nada foi perdido. Tente novamente.');
      }
      if (continuar) print('');
    }

    _mostrarDespedida();
  }

  void _mostrarBoasVindas() {
    print(separador('═'));
    print('   💰  $nomeDoApp  ·  v$versao');
    print('   $slogan');
    print(separador('═'));
    print('');
    print('  Olá! Bem-vindo(a) ao seu gerenciador financeiro.');
    print('  Registre receitas e despesas, acompanhe o saldo e');
    print('  descubra para onde o seu dinheiro está indo.');
    print('');
  }

  void _desenharMenu() {
    print(separador());
    print('  MENU PRINCIPAL');
    print(separador());
    print('   1 · Cadastrar receita');
    print('   2 · Cadastrar despesa');
    print('   3 · Listar movimentações');
    print('   4 · Filtrar movimentações');
    print('   5 · Remover movimentação');
    print('   6 · Resumo financeiro');
    print('   7 · Carregar dados de exemplo');
    print('   0 · Sair');
    print(separador());
  }

  Future<bool> _executarOpcao(String opcao) async {
    switch (opcao) {
      case '1':
        _cadastrar(TipoMovimentacao.receita);
        return true;
      case '2':
        _cadastrar(TipoMovimentacao.despesa);
        return true;
      case '3':
        _listar();
        return true;
      case '4':
        _filtrar();
        return true;
      case '5':
        _remover();
        return true;
      case '6':
        await _mostrarResumo();
        return true;
      case '7':
        _carregarExemplos();
        return true;
      case '0':
        return false;
      default:
        print('');
        if (opcao.isEmpty) {
          print('  ⚠  Digite o número de uma opção do menu.');
        } else {
          print('  ⚠  Opção "$opcao" inválida. Escolha um número do menu.');
        }
        return true;
    }
  }
  // ───────────────────────── Cadastro ─────────────────────────

  void _cadastrar(TipoMovimentacao tipo) {
    print('');
    print(separador('─'));
    print('  NOVA ${tipo.rotulo.toUpperCase()}');
    print(separador('─'));

    final descricao = lerTextoObrigatorio('  Descrição: ', campo: 'descrição');
    final valor = lerValorMonetario('  Valor (R\$): ');

    final sugestoes = tipo.ehReceita
        ? _categoriasDeReceita
        : _categoriasDeDespesa;
    print('  Sugestões: ${sugestoes.join(' · ')}');
    final categoria = lerTextoObrigatorio('  Categoria: ', campo: 'categoria');

    final movimentacao = _gerenciador.adicionar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    print('');
    print(
      '  ✔  ${tipo.rotulo} #${movimentacao.id} registrada: '
      '${formatarMoeda(valor)} · $descricao '
      '(${movimentacao.categoria})',
    );
  }

  // ───────────────────────── Consulta ─────────────────────────

  void _listar() {
    final movimentacoes = _gerenciador.listar();
    print('');

    if (movimentacoes.isEmpty) {
      print('  Nenhuma movimentação registrada ainda.');
      print('  Use as opções 1, 2 ou 7 para começar.');
      return;
    }

    print(
      '  ${pluralizar(movimentacoes.length, 'movimentação registrada', 'movimentações registradas')}:',
    );
    print('');
    _imprimirCabecalhoDaTabela();
    for (final movimentacao in movimentacoes) {
      print('  ${_linhaDaMovimentacao(movimentacao)}');
    }

    final saldo = _gerenciador.calcularResumo().saldo;
    print('');
    print('  Saldo atual: ${formatarMoeda(saldo)}');
  }

  void _filtrar() {
    print('');
    if (_gerenciador.vazio) {
      print('  Não há movimentações para filtrar.');
      return;
    }

    print('  Filtrar por:');
    print('   1 · Tipo (receita ou despesa)');
    print('   2 · Categoria');
    print('   0 · Voltar');
    final opcao = lerLinha('  Opção: ').trim();

    if (opcao == '0') return;

    if (opcao == '1') {
      final tipo = _perguntarTipo();
      final resultado = _gerenciador.filtrarPorTipo(tipo);
      _exibirResultadoDoFiltro(resultado, 'tipo ${tipo.rotulo.toLowerCase()}');
      return;
    }

    if (opcao == '2') {
      print('  Categorias registradas: ${_gerenciador.categorias.join(', ')}');
      final categoria = lerTextoObrigatorio(
        '  Categoria: ',
        campo: 'categoria',
      );
      final resultado = _gerenciador.filtrarPorCategoria(categoria);
      _exibirResultadoDoFiltro(resultado, 'categoria "$categoria"');
      return;
    }

    print('  ⚠  Opção inválida. Escolha 1, 2 ou 0.');
  }

  TipoMovimentacao _perguntarTipo() {
    while (true) {
      final texto = lerLinha('  Tipo (r = receita, d = despesa): ');
      final tipo = TipoMovimentacao.interpretar(texto);
      if (tipo != null) return tipo;
      print('  ⚠  Digite "r" para receita ou "d" para despesa.');
    }
  }

  void _exibirResultadoDoFiltro(
    List<Movimentacao> resultado,
    String descricao,
  ) {
    print('');
    if (resultado.isEmpty) {
      print('  Nenhuma movimentação encontrada para $descricao.');
      return;
    }
    print(
      '  ${pluralizar(resultado.length, 'movimentação encontrada', 'movimentações encontradas')} para $descricao:',
    );
    print('');
    _imprimirCabecalhoDaTabela();
    for (final movimentacao in resultado) {
      print('  ${_linhaDaMovimentacao(movimentacao)}');
    }
  }

  void _imprimirCabecalhoDaTabela() {
    print(
      '  ${'ID'.padRight(5)}${'DATA'.padRight(12)}${'TIPO'.padRight(9)}'
      '${'DESCRIÇÃO'.padRight(26)}${'CATEGORIA'.padRight(14)}'
      '${'VALOR'.padLeft(14)}',
    );
    print('  ${separador('─', 80)}');
  }

  String _linhaDaMovimentacao(Movimentacao movimentacao) {
    final valor = formatarMoeda(movimentacao.valorComSinal, comSinal: true);
    return '${'#${movimentacao.id}'.padRight(5)}'
        '${formatarData(movimentacao.data).padRight(12)}'
        '${ajustarTexto(movimentacao.tipo.rotulo, 9)}'
        '${ajustarTexto(movimentacao.descricao, 26)}'
        '${ajustarTexto(movimentacao.categoria, 14)}'
        '${valor.padLeft(14)}';
  }

  // ───────────────────────── Remoção ─────────────────────────

  void _remover() {
    print('');
    if (_gerenciador.vazio) {
      print('  Não há movimentações para remover.');
      return;
    }

    final id = lerIdentificador('  ID da movimentação que deseja remover: ');
    if (id == null) {
      print(
        '  ⚠  Identificador inválido. '
        'Use um número inteiro positivo (ex.: 3).',
      );
      return;
    }

    final movimentacao = _gerenciador.buscarPorId(id);
    if (movimentacao == null) {
      print('  ✖  Não existe movimentação com o ID #$id.');
      return;
    }

    print(
      '  Encontrada: ${movimentacao.descricao} · '
      '${formatarMoeda(movimentacao.valorComSinal, comSinal: true)}',
    );
    final confirmou = lerSimNao('  Confirmar remoção? (s/n): ');
    if (!confirmou) {
      print('  Remoção cancelada. Nada foi alterado.');
      return;
    }

    _gerenciador.remover(id);
    print('  ✔  Movimentação #$id removida. Os totais foram atualizados.');
  }

  // ───────────────────────── Resumo ─────────────────────────

  Future<void> _mostrarResumo() async {
    print('');
    print('  ⏳ Carregando o resumo financeiro...');
    final resumo = await _gerenciador.gerarResumo();
    print('');
    _imprimirResumo(resumo);
  }

  void _imprimirResumo(ResumoFinanceiro resumo) {
    print(separador('═'));
    print('  RESUMO FINANCEIRO');
    print(separador('═'));
    print(
      '  Movimentações : ${pluralizar(resumo.quantidadeMovimentacoes, 'registro', 'registros')} '
      '(${pluralizar(resumo.quantidadeReceitas, 'receita', 'receitas')}, '
      '${pluralizar(resumo.quantidadeDespesas, 'despesa', 'despesas')})',
    );
    print('  Total receitas: ${formatarMoeda(resumo.totalReceitas)}');
    print('  Total despesas: ${formatarMoeda(resumo.totalDespesas)}');
    print(separador('─'));

    final saldo = resumo.saldo;
    final situacao = saldo.abs() < 0.005
        ? '  (zerado)'
        : (resumo.saldoNegativo ? '  ⚠ saldo negativo' : '  ✔ saldo positivo');
    print('  Saldo         : ${formatarMoeda(saldo)}$situacao');
    print(separador('─'));

    print('  Gastos por categoria:');
    if (resumo.gastosPorCategoria.isEmpty) {
      print('    Nenhuma despesa registrada. 🎉');
    } else {
      for (final entrada in resumo.gastosOrdenados) {
        final percentual = resumo.totalDespesas == 0
            ? 0.0
            : entrada.value / resumo.totalDespesas * 100;
        print(
          '    ${ajustarTexto(entrada.key, 18)}'
          '${formatarMoeda(entrada.value).padLeft(14)}'
          '  ${formatarPercentual(percentual).padLeft(6)}',
        );
      }
    }
    print(separador('═'));
  }

  // ───────────────────────── Extras ─────────────────────────

  void _carregarExemplos() {
    final quantidade = _gerenciador.carregarDadosDeExemplo();
    print('');
    print(
      '  ✔  ${pluralizar(quantidade, 'movimentação fictícia carregada', 'movimentações fictícias carregadas')}.',
    );
    print('     Use a opção 3 para listar ou 6 para ver o resumo.');
  }

  void _mostrarDespedida() {
    print('');
    print(separador('═'));
    print('  Até a próxima! Que suas finanças sigam na trilha certa. 👋');
    print(separador('═'));
  }
}
