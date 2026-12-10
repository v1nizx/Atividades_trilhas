import 'dart:io';

/// Lançada quando a entrada padrão é encerrada
/// (Ctrl+D, Ctrl+Z ou fim de um pipe).
class EntradaEncerrada implements Exception {
  const EntradaEncerrada();

  @override
  String toString() => 'Entrada encerrada pelo usuário.';
}

/// Lê uma linha do terminal. Lança [EntradaEncerrada] em fim de entrada.
String lerLinha(String mensagem) {
  stdout.write(mensagem);
  final linha = stdin.readLineSync();
  if (linha == null) {
    throw const EntradaEncerrada();
  }
  return linha;
}

/// Lê um texto obrigatório (descrição, categoria...), repetindo enquanto
/// o usuário deixar o campo vazio.
String lerTextoObrigatorio(String mensagem, {required String campo}) {
  while (true) {
    final texto = lerLinha(mensagem).trim();
    if (texto.isNotEmpty) return texto;
    print('  ⚠  O campo "$campo" não pode ficar vazio. Tente novamente.');
  }
}

/// Converte o texto digitado em valor monetário.
///
/// Aceita `150`, `150.50`, `150,50` e `1.234,56` (além de `R$`).
/// Devolve `null` quando o valor não é numérico, positivo e finito.
double? interpretarValor(String texto) {
  var limpo = texto.trim();
  limpo = limpo.replaceFirst(RegExp(r'^R\$\s*'), '');
  limpo = limpo.replaceAll(RegExp(r'\s'), '');
  if (limpo.isEmpty) return null;

  // Com vírgula: ponto é separador de milhar e vírgula é decimal.
  if (limpo.contains(',')) {
    limpo = limpo.replaceAll('.', '').replaceAll(',', '.');
  }

  final valor = double.tryParse(limpo);
  if (valor == null || !valor.isFinite || valor <= 0) return null;
  return valor;
}

/// Lê um valor em reais, repetindo até ser válido.
double lerValorMonetario(String mensagem) {
  while (true) {
    final valor = interpretarValor(lerLinha(mensagem));
    if (valor != null) return valor;
    print(
      '  ⚠  Informe um valor numérico, positivo e finito '
      '(ex.: 150.00 ou 150,00).',
    );
  }
}

/// Lê um identificador inteiro positivo (`#3` ou `3`).
///
/// Devolve `null` quando o texto não é um número válido.
int? lerIdentificador(String mensagem) {
  final texto = lerLinha(mensagem).trim().replaceFirst('#', '');
  final id = int.tryParse(texto);
  if (id == null || id <= 0) return null;
  return id;
}

/// Lê uma confirmação: `s`/`sim` devolve `true`; `n`/`não` devolve `false`.
bool lerSimNao(String mensagem) {
  while (true) {
    final resposta = lerLinha(mensagem).trim().toLowerCase();
    if (resposta == 's' || resposta == 'sim') return true;
    if (resposta == 'n' || resposta == 'nao' || resposta == 'não') return false;
    print('  ⚠  Responda com "s" (sim) ou "n" (não).');
  }
}
