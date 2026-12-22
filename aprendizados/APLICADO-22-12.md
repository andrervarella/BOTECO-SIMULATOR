# Aplicado em 22/12/2026 — Rubão do Passinho e o bordão do Beto

Pedido do André: personagem novo inspirado no "tiozão marrento que dança" (análise de um perfil do Instagram),
passando de bicicleta com caixinha de som, 3 músicas no estilo do que toca no perfil, "tchau brigadu" rápido e cantado
no fim de toda frase, voz engraçada (ele escolheu a voz 3), e um personagem já existente com o bordão "bem legal, fii".

Personagem original: nome, rosto, roupa e músicas inventados; a referência foi só o TIPO (marra + dancinha + mão no bolso).

| O que | Onde |
|---|---|
| Rubão do Passinho: sprite 4 direções + dança (mão no bolso, braço socando o ar), bicicleta com caixinha, retrato | `assets/chars/rubao*.png`, `assets/portraits/rubao.png` (PixelLab) |
| 3 músicas originais e instrumentais: synth-pop anos 80 (107 bpm), eurodance anos 90 (136), "hands up" anos 2000 (147); uma por dia | `assets/audio/music/rubao80/90/2000.ogg` (PixelLab) |
| Passa de bicicleta na rua (manhã e tarde, de quarta em diante), desce, dança 11 s e vai: "tchau brigadu" | `scripts/semana/rubao.gd` `passa`, `gags.gd` |
| Tocar nele enquanto dança: dançar junto (minigame de passinho com a música do dia, fundo de rua próprio), encarar de volta | `rubao.gd` `rubao`, `minigames/danca.gd` (estilos rubao80/90/2000) |
| "Bom dia, é nóis" no zap do bairro toda manhã + comentário de alguém (o Beto com voz) | `rubao.gd` `zap_bom_dia` |
| Correntão: o Tico vende o correntão do Rubão (4ª venda); o Rubão chega atrás. Devolver / culpar o Tico / encarar | `tiozada.gd` (TICO_ITENS, desculpa 7), `rubao.gd` `fim_correntao` |
| Parça do Rubão: chama ele pra dar a encarada no Tico, que baixa pra R$ 5 | `tiozada.gd` pechincha |
| Beto do Rolo ganha o bordão "bem legal, fii" (caipira de Ribeirão Preto): no cumprimento e quando fecha negócio | `semana.gd`, `story.gd` |

Testes: regressão (novos: arte/músicas/falas existem, toda fala do Rubão termina em "tchau brigadu", estilo de dança por
música, chegada na quarta, Tico vende o correntão), cenas `rubao`, `rubaomenu` (todas as escolhas), `rubaodanca`,
`tiozada`, semanas completas no automático; capturas da bicicleta chegando, dele parado e do minigame.

Pendências:
- A voz do Rubão não está salva na biblioteca do ElevenLabs (conta cheia). Falas novas dele pedem abrir uma vaga.
- A dança dele mexe pouco o braço (animação do PixelLab). Dá pra refazer com mais exagero se ficar sem graça no celular.
