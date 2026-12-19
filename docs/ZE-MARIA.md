# Zé Maria — o tiozão das ciladas (implementado 19/12/2026)

Personagem original, inspirado no FORMATO das pegadinhas de duplo sentido de boteco baiano (pesquisa: 6 reels virais analisados no vidIQ em 18/12). Nenhuma piada, bordão ("lá ele") ou fala foi copiada; todas as ciladas são escritas para o jogo.

## Como o formato funciona (o que a pesquisa mostrou)
- Pergunta séria e inocente do cotidiano (troco, bicicleta, gramática, trabalho de entregador).
- A resposta ingênua da vítima completa a malícia; o tiozão arremata e solta a gargalhada; o bar ri junto.
- Variações: "qual é o certo, A ou B?" (qualquer resposta perde); reenquadrar o trabalho da vítima; duelo em que a vítima devolve.
- A defesa é mostrar que sacou a malícia antes de cair; a vitória é devolver a piada.

## Mecânica no jogo
- Zé Maria fica no bar o dia todo (sprite PixelLab `assets/chars/zemaria.png`, retrato `assets/portraits/zemaria.png`).
- Uma cilada por turno (`ze_turno`). Gasta 1 ação.
- 4 respostas embaralhadas:
  - **Cair**: ele arremata (fala própria de cada cilada); moral -8, aspecto -3. A cilada entra na coleção "Ciladas do Zé Maria X/21" — vale cair de propósito para ouvir a zoeira.
  - **Empatar**: desconversa; moral +1.
  - **Sacar**: "sai fora, Zé"; aspecto +6, moral +3.
  - **Quebrar**: resposta esperta que vira a piada contra ele; aspecto +15, moral +8, bar inteiro ri dele.
- Aspecto: Adilson = malandragem, Tonhão = marra, Osvaldo = resenha.
- 10 ciladas em `scripts/semana/zemaria.gd` (bicicleta, carona, coxa, chiclete, mangueira, sentar, come, gargalo, laje, traseira). Não repete até ver todas.

## Voz
- ElevenLabs `O0SWh4MtT6vmtdukDqXn` ("Voice 1" do cartão nordestino, aprovada pelo André em 19/12). O Zé não ri depois da piada: toca uma risada de plateia curta (sfx plateia1/plateia2) logo depois da fala. Falas escritas com a boca mais mole na grafia ("meu fíi", "rapáiz", "aprendê"), sem marcação entre colchetes.
- Arquivos: `assets/audio/vox/zemaria/<id>_s.ogg` (armação), `<id>_p.ogg` (arremate), `r_empate`, `r_sacar`, `r_quebrar`, `r_caiu`.
