import 'dart:convert';
import 'dart:io';

import 'pergunta.dart';
import 'perguntas.dart';

/// Quantidade de perguntas sorteadas no modo misto.
const int questoesMisto = 10;

/// Arquivo onde o ranking fica salvo entre execuções do programa.
const String arquivoRanking = 'ranking.json';

/// Guarda o nome, a pontuação e o nível de uma partida (usado no ranking).
class Resultado {
  final String jogador;
  final int acertos;
  final int total;
  final String nivel;

  Resultado(this.jogador, this.acertos, this.total, this.nivel);

  Map<String, dynamic> toJson() => {
        'jogador': jogador,
        'acertos': acertos,
        'total': total,
        'nivel': nivel,
      };

  factory Resultado.fromJson(Map<String, dynamic> json) => Resultado(
        json['jogador'] as String,
        json['acertos'] as int,
        json['total'] as int,
        json['nivel'] as String? ?? 'Misto',
      );
}

/// Carrega o ranking salvo. Se o arquivo não existir ou estiver
/// corrompido, começa com um ranking vazio.
List<Resultado> carregarRanking() {
  final arquivo = File(arquivoRanking);
  if (!arquivo.existsSync()) return [];
  try {
    final dados = jsonDecode(arquivo.readAsStringSync()) as List<dynamic>;
    return dados
        .map((e) => Resultado.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return [];
  }
}

void salvarRanking(List<Resultado> ranking) {
  try {
    File(arquivoRanking).writeAsStringSync(
      jsonEncode(ranking.map((r) => r.toJson()).toList()),
    );
  } catch (_) {
    print('Não foi possível salvar o ranking.');
  }
}

/// Lê uma resposta válida (A, B, C ou D, maiúscula ou minúscula).
/// Repete a pergunta enquanto a entrada for vazia ou inválida.
String lerResposta() {
  while (true) {
    stdout.write('Sua resposta (A/B/C/D): ');
    final entrada = stdin.readLineSync()?.trim().toUpperCase() ?? '';

    if (entrada.isEmpty) {
      print('Você não digitou nada! Tente de novo.');
    } else if (['A', 'B', 'C', 'D'].contains(entrada)) {
      return entrada;
    } else {
      print('"$entrada" não é uma alternativa válida. Use A, B, C ou D.');
    }
  }
}

/// Mostra o menu de dificuldade e devolve a opção escolhida (1 a 4).
int lerOpcaoNivel() {
  print('\nEscolha a dificuldade:');
  print('  1) Fácil');
  print('  2) Médio');
  print('  3) Difícil');
  print('  4) Misto ($questoesMisto perguntas sorteadas de todos os níveis)');
  while (true) {
    stdout.write('Opção (1-4): ');
    final entrada = stdin.readLineSync()?.trim() ?? '';
    if (['1', '2', '3', '4'].contains(entrada)) return int.parse(entrada);
    print('Opção inválida. Digite um número de 1 a 4.');
  }
}

String nomeDoNivel(int opcao) =>
    opcao == 4 ? 'Misto' : Dificuldade.values[opcao - 1].rotulo;

/// Seleciona e embaralha as perguntas conforme o nível escolhido.
List<Pergunta> selecionarPerguntas(int opcao) {
  if (opcao == 4) {
    return (List<Pergunta>.from(perguntas)..shuffle())
        .take(questoesMisto)
        .toList();
  }
  final nivel = Dificuldade.values[opcao - 1];
  return perguntas.where((p) => p.dificuldade == nivel).toList()..shuffle();
}

void mostrarPergunta(int numero, int total, Pergunta p) {
  print('\n── Pergunta $numero de $total ──');
  print(p.enunciado);
  for (var i = 0; i < p.alternativas.length; i++) {
    print('  ${String.fromCharCode(65 + i)}) ${p.alternativas[i]}');
  }
}

String mensagemFinal(String nome, int acertos, int total) {
  final taxa = acertos / total;
  if (taxa == 1) {
    return 'Incrível, $nome! Você é o Herói de Hyrule! A Triforce brilha em você!';
  } else if (taxa >= 0.7) {
    return 'Muito bem, $nome! Você já pode empunhar a Master Sword.';
  } else if (taxa >= 0.4) {
    return 'Nada mal, $nome! Mas ainda falta treino para derrotar Ganon.';
  }
  return 'Ah não, $nome... Volte à Floresta Kokiri e estude mais a lenda!';
}

/// Joga uma rodada com as perguntas recebidas e devolve o número de acertos.
int jogarRodada(String nome, List<Pergunta> lista) {
  var acertos = 0;

  for (var i = 0; i < lista.length; i++) {
    final p = lista[i];
    mostrarPergunta(i + 1, lista.length, p);
    final resposta = lerResposta();

    if (resposta == p.letraCorreta) {
      acertos++;
      print('Correto, $nome! (+1 rupee)');
    } else {
      print('Errou! A alternativa correta era ${p.letraCorreta}) '
          '${p.alternativas[p.indiceCorreto]}.');
    }
  }
  return acertos;
}

void mostrarRanking(List<Resultado> ranking) {
  final ordenado = List<Resultado>.from(ranking)
    ..sort((a, b) => b.acertos.compareTo(a.acertos));
  print('\nRANKING DOS HERÓIS (top 10)');
  final limite = ordenado.length < 10 ? ordenado.length : 10;
  for (var i = 0; i < limite; i++) {
    final r = ordenado[i];
    print('  ${i + 1}. ${r.jogador} — ${r.acertos}/${r.total} (${r.nivel})');
  }
}

bool querJogarNovamente() {
  while (true) {
    stdout.write('\nJogar novamente? (S/N): ');
    final r = stdin.readLineSync()?.trim().toUpperCase() ?? '';
    if (r == 'S') return true;
    if (r == 'N') return false;
    print('Digite S para sim ou N para não.');
  }
}

void executarJogo() {
  print('╔══════════════════════════════════════════╗');
  print('║   THE LEGEND OF ZELDA — O GRANDE QUIZ    ║');
  print('╚══════════════════════════════════════════╝');
  print('Bem-vindo(a) a Hyrule! Teste seus conhecimentos sobre a lenda.');

  var nome = '';
  while (nome.isEmpty) {
    stdout.write('\nQual é o seu nome, aventureiro(a)? ');
    nome = stdin.readLineSync()?.trim() ?? '';
    if (nome.isEmpty) print('Todo herói precisa de um nome!');
  }
  print('É uma honra, $nome! Que a Triforce te guie.');

  final ranking = carregarRanking();
  do {
    final opcao = lerOpcaoNivel();
    final nivel = nomeDoNivel(opcao);
    final lista = selecionarPerguntas(opcao);

    final acertos = jogarRodada(nome, lista);
    final total = lista.length;

    print('\n══════════ RESULTADO ($nivel) ══════════');
    print('$nome, você acertou $acertos de $total perguntas.');
    print(mensagemFinal(nome, acertos, total));

    ranking.add(Resultado(nome, acertos, total, nivel));
    salvarRanking(ranking);
    mostrarRanking(ranking);
  } while (querJogarNovamente());

  print('\nAté a próxima aventura, $nome!');
}
