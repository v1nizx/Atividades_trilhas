# FinanTrilha (Desafio3)

**Nome do projeto:** FinanTrilha — Meu Gerenciador Financeiro
**Pacote Dart:** `desafio3`

## Integrantes

- **Integrante:** Marcos Vinicius Morais Rios

## Trilha

**Trilha:** Dart: Fundamento de Linguagem

## Apresentação

**FinanTrilha** é um gerenciador financeiro para terminal escrito em Dart.
Com ele é possível registrar **receitas** e **despesas**, consultar as
movimentações, filtrar por tipo ou categoria, remover registros pelo
identificador e acompanhar o **resumo financeiro** com o total de receitas,
o total de despesas, o **saldo** (que pode ficar negativo) e os **gastos
agrupados por categoria**.

As movimentações ficam em memória durante a execução do programa, em uma
`List<Movimentacao>`. As despesas são agrupadas por categoria em um
`Map<String, double>` no momento de calcular o resumo.

## Funcionalidades

- Nome do gerenciador, versão e mensagem de boas-vindas.
- Menu interativo em loop, lido com `stdin.readLineSync()`, até o usuário sair.
- Cadastro de receitas e despesas com **identificador único**, descrição,
  valor, tipo, categoria e data.
- Listagem de todas as movimentações em formato de tabela, com os IDs.
- Filtro por **tipo** (receita/despesa) ou por **categoria**
  (sem diferenciar maiúsculas de minúsculas).
- Remoção pelo identificador, com confirmação e atualização dos totais.
- Resumo financeiro assíncrono (com `Future.delayed` simulando o
  carregamento) contendo receitas, despesas, saldo e gastos por categoria.
- Opção de carregar **dados fictícios de exemplo** para testar rapidamente.
- Valores exibidos em reais, com duas casas decimais (`R$ 1.234,56`).

## Validações e tratamento de erros

- Aceita apenas valores **numéricos, positivos e finitos**
  (`0`, negativos, `NaN` e `Infinity` são recusados).
- Valores aceitam ponto ou vírgula decimal: `150.00`, `150,50`, `1.234,56`.
- Descrição e categoria **não podem ser vazias**.
- Opções inválidas do menu são avisadas e o menu continua.
- Identificadores inexistentes são tratados com mensagem própria.
- `try/catch` em volta de cada ação e no `main`: uma entrada inesperada
  nunca encerra o programa de forma abrupta.
- Fim de entrada (Ctrl+D/Ctrl+Z ou pipe encerrado) finaliza com elegância.

## Menu do programa

```text
  MENU PRINCIPAL
   1 · Cadastrar receita
   2 · Cadastrar despesa
   3 · Listar movimentações
   4 · Filtrar movimentações
   5 · Remover movimentação
   6 · Resumo financeiro
   7 · Carregar dados de exemplo
   0 · Sair
```

## Como executar

O projeto foi criado com `dart create` e mantém a estrutura gerada pelo Dart.
Dentro da pasta `Desafio3`, execute:

```bash
dart run
```

É necessário ter o **Dart SDK** instalado (testado com Dart 3.14.3).

### Verificações

```bash
dart analyze   # análise estática
dart test      # testes automatizados
dart format .  # formatação
```

## Estrutura de arquivos

```text
Desafio3/
├── bin/
│   └── desafio3.dart            # ponto de entrada (main)
├── lib/
│   ├── entrada.dart            # leitura do teclado e validações
│   ├── formato.dart            # moeda, data, tabela e plural
│   ├── gerenciador_financeiro.dart  # regras: List, Map, resumo assíncrono
│   ├── menu.dart               # interface do terminal (menu e ações)
│   ├── movimentacao.dart       # classe Movimentacao e TipoMovimentacao
│   ├── resumo_financeiro.dart  # classe ResumoFinanceiro
│   └── desafio3.dart           # biblioteca que exporta tudo
├── test/
│   └── desafio3_test.dart      # testes do serviço, formatação e entrada
├── pubspec.yaml
└── README.md
```

## Conceitos de Dart aplicados

- **Orientação a objetos:** `Movimentacao`, `ResumoFinanceiro`,
  `GerenciadorFinanceiro` e `MenuTerminal`, com atributos, construtores e
  métodos.
- **Coleções:** `List` para as movimentações e `Map` para os gastos por
  categoria.
- **Enum** com campos para o tipo da movimentação (receita/despesa).
- **Funções, condicionais e repetições** (`while`, `for`, `switch`/`if`).
- **Programação assíncrona:** `Future`, `async`, `await` e `Future.delayed`
  no carregamento do resumo.
- **Tratamento de erros:** `try/catch`, exceção própria `EntradaEncerrada`
  e validação com `double.tryParse`/`isFinite`.

## Dados de exemplo

A opção **7** do menu cadastra oito movimentações fictícias (2 receitas e
6 despesas), úteis para testar listagem, filtros, remoção e resumo:

- Receitas: salário mensal e freelance.
- Despesas: aluguel, mercado, transporte, cinema, farmácia e curso.

## Testes realizados

Executando `dart run` e `dart test` foram verificados:

- cadastro de receitas e despesas com IDs únicos e crescentes;
- recusa de descrição/categoria vazias e de valores `0`, negativos,
  `NaN` e `Infinity`;
- cálculo de receitas, despesas, saldo positivo e negativo;
- agrupamento das despesas por categoria no `Map`;
- filtros por tipo e por categoria (maiúsculas/minúsculas);
- remoção por ID existente e tratamento de ID inexistente;
- formatação de valores em reais e datas;
- leitura de valores com ponto ou vírgula decimal.
