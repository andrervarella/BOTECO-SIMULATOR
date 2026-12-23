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

---

# A Casa do Adilson (22/12, tarde) — objetivo grande do Adilson, com upgrade visível

Pedido do André: o objetivo de fundo do Adilson é terminar a casa (a ex mandou ele embora). Ele dorme lá desde o começo,
do jeito que estiver; a casa vai melhorando em níveis que se veem no mapa; material comprado na vendinha do Zizico;
Vardeci enrolando; rolo com o Prefeito; tudo no humor bagaceira. Base teórica: post de economia de jogo
(torneira = bicos/missões/rolos, ralo = material/fiado/pensão; 1 a 2 dias por nível, sem grind e sem inflação).
Decisão do Claude (André perguntou): só o dinheiro do Adilson compra material; Tonhão e Osvaldo ajudam trabalhando na obra.

| O que | Onde |
|---|---|
| 6 níveis com arte própria, a mesma casa evoluindo: barraco de lona → paredes de bloco → telhado → porta, janela e caixa d'água → reboco verde-esperança → caprichada (muro, portão, samambaia, churrasqueira, luzinha, antena torta) | `assets/props/casa_adilson_0..5.png` (PixelLab, cada nível editado do anterior) |
| A casa fica no terreno do lado do bar (onde era a "casa de vizinho"); tocar nela abre a obra | `maps.gd`, `story.gd`, `semana.gd` |
| Upgrade simples: material do nível no Zizico (R$ 15/25/25/30/40) + obra do Vardeci no ponto (45/60/75/90/100%). Sem material, a obra para | `scripts/semana/casa.gd`, `semana.gd` `_obra_add`, `_obra` |
| Telhado de graça num rolo com o Prefeito ("Minha Telha, Minha Vida"), em troca de uma placa dele na sua casa | `casa.gd` `rolo_telha`, `semana.gd` `_prefeito` |
| O Adilson acorda na casa, com a frase mudando por nível; painel de missão mostra "Casa do Adilson: nível X/5" e o que falta | `semana.gd` (manhã e painel) |
| A cada nível: festa, toast e áudio escrito da ex no zap (ela nunca aparece) | `casa.gd` `tenta_subir` |
| 7 causos da obra, adaptados de histórias que viralizaram, cada um com 2 escolhas e 2 desfechos: escada que termina no teto, goiabeira dentro do quarto, parede no terreno do vizinho, casa-corredor de 1,80 m, placa "não piche" pichada, música com a marretada (com o Rubão), pedreiro que pintou a casa da Dona Cotinha | `casa.gd` `CAUSOS` |

Testes: regressão (arte dos 6 níveis, limiares subindo, material trava a obra, causos com 2 desfechos diferentes),
cena `casa` com todas as escolhas (5 níveis, 7 causos, Prefeito), semanas completas no automático, capturas no mapa
dos níveis 0, 3 e 5.

Pendências:
- Falas novas do Vardeci nos causos estão só escritas: o ElevenLabs recusou gerar voz nesta tarde (erro do serviço,
  "Query rejected"). Gravar com a voz 1iqz4vx5bbhE216RFB4P (chaves vox/vardeci/c_escada, c_arvore, c_terreno,
  c_corredor, c_pintou, c_placa, c_som) quando voltar.
- A placa do Prefeito na casa (quando o rolo dá certo) ainda é só texto, não aparece no desenho.
- Interior da casa (dormir, guardar coisas) ainda não existe: por enquanto ele "acorda" na casa pelo texto da manhã.

## Flow (noite)
- 1.2 / 8.1 (recompensa com momento, recompensa viaja até onde fica guardada): moedas voam até a lata, cartão de nível e de melhoria.
- Item 9 das recomendações (ensinar sem texto): balão com desenho aponta quem procurar. Item 11 (uma mecânica por vez): o mutirão só abre na quarta.
- Detalhes em `docs/FLOW-MUTIRAO-22-12.md`.

## 23/12 — as seis melhorias
Itens 4, 7, 8, 9 e 10 das recomendações (bairro que se mexe, pastelão na tela, luz viva à noite, ensinar sem texto, respiro). Ver `docs/SEIS-MELHORIAS-23-12.md`.

## 22/12 (23h) — músicas do Rubão refeitas
O André reprovou as 3 primeiras: "tom meio de humor". Análise só da música em 8 vídeos da referência: 6 em tom MENOR; italo disco/synth-pop 80 (3), eurodance/hip house 90 (2), freestyle, lambada; clima sério e nostálgico, tocado sem ironia (a graça é a cara de bravo, não a música).
As antigas: 2 de 3 em tom maior, 24 kHz abafado. As novas são originais (PixelLab create_music, 12 tomadas, pedido em inglês com tom menor, "played completely straight" e exclusão de chiptune/comédia):
- rubao80 = italo disco/space synth, Ré menor, 120 bpm (song 9be3444a) | rubao90 = eurodance, Dó menor, 136,3 (5b13ceba) | rubao2000 = freestyle 88, Sol menor, 121,4 (2e18beb0).
- O gerador acelera ~1% ao longo da faixa: andamento travado por reamostragem (erro de batida de 1 a 3 ms), 32 compassos em loop, começando na parte forte. Mono 44,1 kHz.
**Lição:** música de personagem cômico não precisa ser cômica. Pedir tom menor, dizer que é séria e conferir o tom antes de mostrar.
