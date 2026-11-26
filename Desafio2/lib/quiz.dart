import 'dart:convert';
import 'dart:io';

import 'pergunta.dart';

/// Letras válidas para responder.
const List<String> letrasValidas = ['A', 'B', 'C', 'D'];

/// Largura das linhas decorativas no terminal.
const int largura = 56;

/// Linha separadora.
String separador([String caractere = '=']) => caractere * largura;

/// Letra correspondente a um índice de alternativa (0 -> A, 1 -> B, ...).
String letraDaAlternativa(int indice) => String.fromCharCode(65 + indice);

/// Lê uma linha da entrada padrão, sempre em UTF-8.
/// Retorna uma string vazia quando não há nada digitado (Enter puro)
/// ou quando a entrada termina (EOF).
String lerLinha() {
  final linha = stdin.readLineSync(encoding: utf8);
  return linha ?? '';
}

/// Pergunta o nome do jogador e o devolve.
/// Se o jogador não digitar nada, usa um nome padrão.
String pedirNomeDoJogador() {
  stdout.write('Como você se chama, viajante? ');
  final nome = lerLinha().trim();
  if (nome.isEmpty) {
    print('Nome não informado. Vamos chamar você de "Astronauta".');
    return 'Astronauta';
  }
  return nome;
}

/// Lê e valida a resposta do jogador.
///
/// - Aceita letras maiúsculas ou minúsculas (A ou a, B ou b, ...).
/// - Ignora espaços em branco ao redor.
/// - Se o jogador pressionar Enter sem responder, pede uma nova resposta.
/// - Se a alternativa for inválida (qualquer coisa que não seja A, B, C ou D),
///   pede uma nova resposta.
/// - Repete até obter uma resposta válida.
String lerRespostaValida(String nome) {
  while (true) {
    stdout.write('Resposta de $nome (A, B, C ou D): ');
    final entrada = stdin.readLineSync(encoding: utf8);

    // EOF (fim da entrada) ou Entrada vazia: pedir novamente.
    // Nota: pressionar Enter em uma linha vazia devolve '' (não null);
    //       null indica fim de entrada (Ctrl+D / Ctrl+Z ou pipe encerrado).
    if (entrada == null) {
      print('\nEntrada inválida! Digite uma letra: A, B, C ou D.');
      continue;
    }

    final resposta = entrada.trim().toUpperCase();

    if (resposta.isEmpty) {
      print('Você não digitou nada! Pressione A, B, C ou D e Enter.');
      continue;
    }

    if (!letrasValidas.contains(resposta)) {
      print('Alternativa inválida! Digite apenas A, B, C ou D.');
      continue;
    }

    return resposta;
  }
}

/// Apresenta todas as perguntas, lê as respostas e devolve a pontuação.
///
/// As perguntas são armazenadas em uma lista e percorridas com `for`.
int jogarQuiz(String nome, List<Pergunta> perguntas) {
  var pontuacao = 0;
  final total = perguntas.length;

  // Repetição `for`: apresenta uma pergunta de cada vez.
  for (var i = 0; i < total; i++) {
    final pergunta = perguntas[i];

    print('');
    print(separador('-'));
    print('Pergunta ${i + 1} de $total');
    print(separador('-'));
    print(pergunta.enunciado);
    print('');

    // Apresenta as quatro alternativas A, B, C e D.
    for (var j = 0; j < pergunta.alternativas.length; j++) {
      final letra = letraDaAlternativa(j);
      print('  $letra) ${pergunta.alternativas[j]}');
    }
    print('');

    // Lê a resposta (aceita maiúsculas/minúsculas; rejeita inválidas/vazias).
    final resposta = lerRespostaValida(nome);
    final correta = pergunta.correta.trim().toUpperCase();

    // Estrutura condicional para verificar se a resposta está correta.
    if (resposta == correta) {
      pontuacao++;
      print('>>> CERTO, $nome! Acerto em cheio.');
    } else {
      print('>>> vc errou, $nome.');
      print('    Você respondeu $resposta.');
      print('    A resposta correta é $correta) ${pergunta.textoCorreto}');
    }
  }

  return pontuacao;
}

/// Mensagem final que varia conforme o desempenho do jogador.
String mensagemFinal(int pontuacao, int total, String nome) {
  final percentual = total == 0 ? 0.0 : pontuacao / total * 100;

  if (pontuacao == total) {
    return '🌟 PERFEITO, $nome! Você é uma verdadeira estrela do universo! '
        'Acertou todas as perguntas!';
  } else if (percentual >= 80) {
    return '🚀 EXCELENTE, $nome! Você navega muito bem pelo cosmos. '
        'Só faltou pouquinho para a perfeição!';
  } else if (percentual >= 60) {
    return '🌙 MUITO BOM, $nome! Você tem um bom conhecimento do universo. '
        'Continue explorando!';
  } else if (percentual >= 40) {
    return '🛰️ BOM COMEÇO, $nome! Você acertou uma boa parte, '
        'mas ainda há galáxias novas para descobrir.';
  } else if (percentual >= 20) {
    return '🔭 NÃO DESANIME, $nome! O universo é enorme e cheio de '
        'surpresas. Vale uma nova tentativa!';
  } else {
    return '🌌 TODO MUNDO COMEÇA POR ALGUM LUGAR, $nome! '
        'Que tal estudar um pouco sobre o espaço e jogar de novo?';
  }
}

/// Pergunta se o jogador quer jogar novamente.
///
/// Aceita 's'/'sim' e 'n'/'não' (maiúsculas ou minúsculas).
/// Em fim de entrada (EOF), encerra o jogo.
bool querJogarNovamente() {
  while (true) {
    stdout.write('Quer jogar novamente? (s/n): ');
    final entrada = stdin.readLineSync(encoding: utf8);
    if (entrada == null) return false; // EOF

    final resposta = entrada.trim().toLowerCase();
    if (resposta == 's' || resposta == 'sim') return true;
    if (resposta == 'n' || resposta == 'nao' || resposta == 'não') return false;

    print('Digite "s" para sim ou "n" para não.');
  }
}
