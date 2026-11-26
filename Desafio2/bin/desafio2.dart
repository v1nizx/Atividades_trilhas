import 'dart:convert';
import 'dart:io';

import 'package:desafio2/perguntas.dart';
import 'package:desafio2/quiz.dart';

/// Ponto de entrada do jogo.
///
/// Apresenta o quiz, identifica o jogador pelo nome, executa as rodadas
/// (lista de perguntas percorrida com `for`) e mostra a pontuação final
/// com uma mensagem que varia conforme o desempenho.
void main(List<String> arguments) {
  // Garante que a saída use UTF-8 (acentos do Português e símbolos).
  stdout.encoding = utf8;

  apresentarCabecalho();

  final nome = pedirNomeDoJogador();

  print('');
  print('Olá, $nome! Bem-vindo(a) à $nomeDoQuiz.');
  print('Tema: $temaDoQuiz.');
  print(
    'Responda cada pergunta com A, B, C ou D '
    '(maiúsculas ou minúsculas).',
  );
  print('Respostas inválidas ou em branco serão recusadas: tente de novo!');

  var rodada = 1;
  do {
    final pontuacao = jogarQuiz(nome, perguntas);
    final total = perguntas.length;
    final percentual = total == 0 ? 0.0 : pontuacao / total * 100;

    print('');
    print(separador());
    print('FIM DE JOGO — Rodada $rodada');
    print(separador());
    print(
      '$nome, você acertou $pontuacao de $total perguntas '
      '(${percentual.toStringAsFixed(0)}%).',
    );
    print(mensagemFinal(pontuacao, total, nome));
    print(separador());

    rodada++;
  } while (querJogarNovamente());

  print('');
  print('Obrigado por jogar, $nome! Até a próxima viagem pelo cosmos.');
}

/// Cabeçalho criativo exibido no início.
void apresentarCabecalho() {
  print(separador());
  print(r'''
      .   *   .    .   *   .    .   *   .    .   *
         ____  _   _ ___ _____   ___ ___  ___  ___
        / _ \| | | |_ _|__  /  / __/ _ \/ __|/ __|
       | (_) | |_| || |  / /  | (_| (_) \__ \__ \
        \__\_\___/|___/ /___|  \___\___/|___/|___/
      *   .   *   .   *   .   *   .   *   .   *
                     Q U I Z   C O S M I C O
''');
  print(separador());
  print('        $nomeDoQuiz');
  print('');
  print('Bem-vindo(a)! Embarque nesta viagem pelo espaço e teste');
  print(
    'seus conhecimentos sobre o Universo. Há ${perguntas.length} perguntas',
  );
  print('esperando por você. Cada uma tem quatro alternativas,');
  print('e apenas uma está certa. Boa viagem!');
  print(separador());
}
