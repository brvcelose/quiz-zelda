# Quiz Zelda (Desafio 2 — Dart)

**Integrantes:** Welderson Bruce Le Araujo de Sousa  
**Trilha:** Desenvolvimento Mobile

## Sobre o quiz
Quiz de terminal sobre **The Legend of Zelda**. O jogador informa o nome, escolhe a dificuldade e responde às perguntas
(A, B, C ou D) e recebe a pontuação final com uma mensagem de acordo com o desempenho.

**Exemplo de pergunta:**
> Qual parte da Triforce está ligada a Link?
> A) Poder  B) Sabedoria  C) Coragem  D) Esperança

## Como executar
```bash
dart pub get
dart run
```

## Estrutura
- `bin/quiz_zelda.dart` — ponto de entrada
- `lib/src/pergunta.dart` — classe `Pergunta`
- `lib/src/perguntas.dart` — lista de perguntas
- `lib/src/jogo.dart` — lógica do jogo (validação, repetição `for`, pontuação, ranking)

## Funcionalidades
- Perguntas armazenadas em lista e apresentadas com `for`
- Aceita letras maiúsculas e minúsculas; trata Enter vazio e alternativas inválidas
- Mostra a alternativa correta em caso de erro
- Mensagem final variável conforme o desempenho
- 24 perguntas: 8 fáceis, 8 médias e 8 difíceis
- **Extras:** níveis de dificuldade (Fácil, Médio, Difícil e Misto), ordem das perguntas embaralhada, jogar novamente e ranking salvo em `ranking.json` (persiste entre execuções)