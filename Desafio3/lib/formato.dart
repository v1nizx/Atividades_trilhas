/// Largura padrão das linhas decorativas do terminal.
const int larguraTerminal = 58;

/// Linha separadora horizontal.
String separador([String caractere = '─', int largura = larguraTerminal]) =>
    caractere * largura;

/// Formata um valor em reais no padrão brasileiro: `R$ 1.234,56`.
///
/// Valores negativos recebem o sinal antes do símbolo (`-R$ 10,00`).
/// Com [comSinal] verdadeiro, valores positivos ganham um `+` na frente.
String formatarMoeda(double valor, {bool comSinal = false}) {
  final negativo = valor < 0;
  final absoluto = valor.abs();
  final partes = absoluto.toStringAsFixed(2).split('.');
  final inteiro = partes[0];

  final comMilhares = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    if (i > 0 && (inteiro.length - i) % 3 == 0) {
      comMilhares.write('.');
    }
    comMilhares.write(inteiro[i]);
  }

  final texto = 'R\$ $comMilhares,${partes[1]}';
  if (negativo) return '-$texto';
  if (comSinal) return '+$texto';
  return texto;
}

/// Formata uma data no padrão `dd/mm/aaaa`.
String formatarData(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}

/// Ajusta [texto] ao [tamanho] informado, completando com espaços ou
/// cortando com reticências quando necessário.
String ajustarTexto(String texto, int tamanho) {
  final limpo = texto.trim();
  if (limpo.length <= tamanho) return limpo.padRight(tamanho);
  if (tamanho <= 1) return limpo.substring(0, tamanho);
  return '${limpo.substring(0, tamanho - 1)}…';
}

/// Formata um percentual com uma casa decimal e vírgula decimal.
String formatarPercentual(double valor) =>
    '${valor.toStringAsFixed(1).replaceAll('.', ',')}%';

/// Monta o texto no singular ou no plural conforme [quantidade].
String pluralizar(int quantidade, String singular, String plural) =>
    '$quantidade ${quantidade == 1 ? singular : plural}';
