import 'dart:convert';
import 'dart:io';

import 'package:desafio3/entrada.dart';
import 'package:desafio3/gerenciador_financeiro.dart';
import 'package:desafio3/menu.dart';

/// Ponto de entrada do FinanTrilha.
///
/// Cria o gerenciador, abre o menu no terminal e garante que o programa
/// termine com uma mensagem amigável mesmo se a entrada for encerrada.
Future<void> main(List<String> arguments) async {
  // Saída em UTF-8 para acentos e símbolos do Português.
  stdout.encoding = utf8;

  final gerenciador = GerenciadorFinanceiro();
  final menu = MenuTerminal(gerenciador);

  try {
    await menu.executar();
  } on EntradaEncerrada {
    print('');
    print('  Entrada encerrada. Até a próxima!');
  } catch (erro) {
    print('');
    print('  Ops! Algo inesperado aconteceu: $erro');
    print('  O programa foi encerrado com segurança.');
  }
}
