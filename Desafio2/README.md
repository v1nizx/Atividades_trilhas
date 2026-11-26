# Quiz Cósmico (Desafio2)

**Nome do projeto:** Quiz Cósmico — Viagem pelo Universo
**Pacote Dart:** `desafio2`

## Integrantes

- **Integrante :** Marcos Vinicius Morais Rios


## Trilha

**Trilha:** Dart:Fundamento de Linguagem

## Apresentação do quiz

**Quiz Cósmico** é um jogo de perguntas e respostas para terminal escrito em
Dart. O jogador informa o nome, responde a **8 perguntas** sobre o espaço e,
ao final, vê a **pontuação** (`X de N perguntas corretas`) e uma **mensagem
criativa que varia conforme o desempenho**. O jogo aceita respostas em
**maiúsculas ou minúsculas**, **rejeita respostas inválidas ou em branco**
(pedindo uma nova resposta) e oferece a opção de **jogar novamente**.

### Tema escolhido

**Curiosidades sobre o Espaço e o Sistema Solar** — planetas, estrelas,
luas, montanhas cósmicas e galáxias.

### Exemplo de pergunta

```
Pergunta 1 de 8
Qual é o maior planeta do Sistema Solar?

  A) Terra
  B) Júpiter
  C) Saturno
  D) Marte

Resposta (A, B, C ou D): b
>>> CERTO! Acerto em cheio.
```

As perguntas são armazenadas em uma **lista** (`List<Pergunta>`) e
apresentadas uma a uma com uma estrutura de repetição **`for`**. Cada pergunta
tem **quatro alternativas (A, B, C e D)** com **apenas uma correta**, e as
respostas são lidas com **`stdin.readLineSync()`**.

## Como executar

O projeto foi criado com `dart create` e mantém a estrutura gerada pelo Dart.
Dentro da pasta `Desafio2`, execute:

```bash
dart run
```

É necessário ter o **Dart SDK** instalado (testado com Dart 3.14.1).

### Verificações

```bash
dart analyze   # análise estática
dart test      # testes
dart format .  # formatação
```

## Estrutura de arquivos

```
Desafio2/
├── bin/
│   └── desafio2.dart     # ponto de entrada (main) e apresentação
├── lib/
│   ├── pergunta.dart     # classe Pergunta (enunciado, alternativas, correta)
│   ├── perguntas.dart    # nome do quiz + lista de perguntas (tema espacial)
│   ├── quiz.dart         # lógica: leitura, validação, pontuação, mensagens
│   └── desafio2.dart     # gerado pelo dart create (mantido)
├── test/                 # testes gerados pelo dart create
├── pubspec.yaml
└── README.md
```

## Funcionalidades implementadas

- Nome do quiz e mensagem de boas-vindas.
- Identificação do jogador pelo nome (usado nas mensagens).
- Pelo menos 5 perguntas (8 no total), cada uma com 4 alternativas (A–D) e 1 correta.
- Leitura da resposta com `stdin.readLineSync()`.
- Verificação com estruturas condicionais (`if`/`else`).
- Feedback de acerto e, em caso de erro, a **alternativa correta**.
- Aceita respostas em **maiúsculas ou minúsculas** (`A`/`a`, `B`/`b`, ...).
- **Resposta inválida ou Enter sem responder** → nova solicitação de resposta.
- Contagem de acertos e **pontuação final** (`X de N perguntas corretas`).
- **Mensagem final variável** conforme o desempenho.
- Perguntas em **lista** + **repetição `for`** (nenhuma pergunta programada separadamente).
- Extra: **jogar novamente** (`s`/`n`).

## Testes realizados

O quiz foi executado várias vezes (`dart run`) verificando:

- todas as perguntas e alternativas aparecem corretamente;
- respostas certas e erradas são identificadas;
- erros mostram a alternativa correta;
- letras maiúsculas e minúsculas são aceitas;
- respostas inválidas e Enter vazio são tratados (nova pergunta);
- a pontuação final corresponde à quantidade de acertos;
- `dart analyze` sem problemas e `dart test` passando.
