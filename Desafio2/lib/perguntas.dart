import 'pergunta.dart';

const String nomeDoQuiz = 'QUIZ CÓSMICO — Viagem pelo Universo';


const String temaDoQuiz = 'Curiosidades sobre o Espaço e o Sistema Solar';

/// Banco de perguntas do quiz.
///
/// Todas as perguntas seguem o tema espacial e possuem exatamente
/// quatro alternativas (A, B, C, D), com apenas uma correta.
/// O programa percorre esta lista com uma estrutura `for`.
const List<Pergunta> perguntas = [
  Pergunta(
    enunciado: 'Qual é o maior planeta do Sistema Solar?',
    alternativas: ['Terra', 'Júpiter', 'Saturno', 'Marte'],
    correta: 'B',
  ),
  Pergunta(
    enunciado: 'Qual planeta é conhecido como o "Planeta Vermelho"?',
    alternativas: ['Vênus', 'Mercúrio', 'Marte', 'Netuno'],
    correta: 'C',
  ),
  Pergunta(
    enunciado: 'Qual é a estrela que fica no centro do nosso Sistema Solar?',
    alternativas: ['A Lua', 'O Sol', 'Polaris', 'Sírius'],
    correta: 'B',
  ),
  Pergunta(
    enunciado: 'Quantos planetas existem no Sistema Solar?',
    alternativas: ['Sete', 'Oito', 'Nove', 'Dez'],
    correta: 'B',
  ),
  Pergunta(
    enunciado: 'Qual é o satélite natural da Terra?',
    alternativas: ['Fobos', 'Europa', 'A Lua', 'Titã'],
    correta: 'C',
  ),
  Pergunta(
    enunciado: 'Em qual planeta fica o Monte Olimpo, a maior montanha conhecida do Sistema Solar?',
    alternativas: ['Terra', 'Vênus', 'Marte', 'Mercúrio'],
    correta: 'C',
  ),
  Pergunta(
    enunciado: 'Qual é o planeta mais próximo do Sol?',
    alternativas: ['Terra', 'Vênus', 'Marte', 'Mercúrio'],
    correta: 'D',
  ),
  Pergunta(
    enunciado: 'O que é uma galáxia?',
    alternativas: [
      'Um tipo de estrela',
      'Um imenso conjunto de estrelas, gás e poeira',
      'Um planeta sem lua',
      'Um cometa antigo',
    ],
    correta: 'B',
  ),
];
