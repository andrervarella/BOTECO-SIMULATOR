# Recomendações aplicadas no Boteco Simulator — 21/12/2026

Base: `RECOMENDACOES-DESTE-JOGO.md`. Testes que rodaram de verdade: `tests/regressao.tscn` (18 verificações, 0 falhas), jogada automática completa (sementes 1, 3 e 7, 0 erros de script), robô das cenas (`tools/testa_cenas.sh`, 0 erros) e capturas da versão web em navegador. **Não testado em Android.**

## Aplicado
| # | Recomendação | O que mudou | Onde |
|---|---|---|---|
| 1 | Zona de interação | Entra a 44 px e só sai a 54 px (o botão não pisca na borda); quem está na frente do personagem conta como mais perto | `scripts/main.gd` `_check_near` / `_dist_zona` |
| 4 | NPC vivo parado | Cada personagem respira no seu tempo (fase e ritmo sorteados) e sobe 1 pixel inteiro, sem tremer; antes todos respiravam juntos | `scripts/actor.gd` |
| 5 | Subir de nível com momento | Toca o som de nível, clarão rápido, onda de luz no chão, confete, banner grande que salta no meio e depois sobe; a barra de XP enche deslizando | `scripts/main.gd` `_level_banner`, `scripts/ui/hud.gd` |
| 6 | Camadas na ação (conserto) | Toque guardado: vale até ~0,1 s antes de entrar no verde e ~0,06 s depois de sair | `scripts/minigames/conserto.gd` |
| 7 | Onomatopeia pastelão | TUM!, PLOFT!, CATAPLOFT!, BONK!, BOING!, AU AU!, KABUM! saltam na tela junto do som (no máximo uma a cada 0,35 s) | `scripts/audio.gd` (`ONOMATO`), `scripts/main.gd` `_onomato` |
| — | Som que nunca repete igual | Todo efeito toca com tom sorteado (±7%) | `scripts/audio.gd` |
| 12 | Teste de regressão | Cena de testes nova; rodar: `godot --headless --path game res://tests/regressao.tscn` | `tests/regressao.gd` |

Atalho de teste visual novo: `index.html?cena=nivel` (onomatopeia + subir de nível).

## Conferido e já estava certo
- **Movimento em 8 direções:** teclado e analógico já normalizados (sem andar mais rápido na diagonal).
- **Filtro de textura:** projeto já usa *nearest*.
- **Barras:** dinheiro (só o caixa do bar fica negativo), moral (−100 a 100), barriga (0 a 2) e aspectos (mínimo 0) já presos; agora cobertos pelo teste de regressão.

## Pendências (não aplicado, e por quê)
- **Escala inteira dos pixels:** com `canvas_items` + `expand`, o celular amplia por número quebrado. Trocar para escala inteira muda o enquadramento na web (no Chrome do celular a altura útil varia com a barra de endereço e a câmera mostraria bem mais mundo). Precisa de teste no Android do André antes.
- **Luz 2D viva à noite** (poste, letreiro, TV): pede arte/ajuste de cena; fica para a próxima entrega.
- **Tutorial sem texto na primeira rua** e **escada com respiro entre missões:** são mudanças de roteiro; precisam da aprovação do André.
- **Camadas nos outros minigames** (espetinho, sinuca, tijolo, brasa): aplicar uma por entrega, a partir do padrão do conserto.

---

# Segunda rodada — 21/12/2026 (manhã)

Testes que rodaram de verdade: `tests/regressao.tscn` (**25 verificações, 0 falhas**), jogada automática completa (sementes 1, 3 e 7: semana inteira até o fim, 0 erros de script), robô das cenas (`tools/testa_cenas.sh`, 0 erros) e capturas da versão web (cena `?cena=nivel` gravada quadro a quadro, `?cena=brasa`). **Não testado em Android.**

## Aplicado (uma por vez, cada uma com teste)
| Recomendação | O que mudou | Onde | Teste |
|---|---|---|---|
| Impacto (1.3 / 8.2) | Toda pancada com onomatopeia congela o jogo por poucos milissegundos (TUM!/PLOFT!/BONK! 45 ms, CATAPLOFT! 72 ms, KABUM! 90 ms) e treme a tela proporcional; latido não treme. O tempo sempre volta a 1, mesmo com dois impactos juntos | `scripts/impacto.gd` (novo), `scripts/main.gd` `_onomato` | itens 5 do `regressao.gd` |
| Recompensa com momento (1.2 / 8.1) | O dinheiro do HUD nunca troca de uma vez: sobe/desce contando; quando entra grana, o valor dá um pulinho verde e volta ao normal | `scripts/ui/hud.gd` `_mostra_dinheiro` | item 6 |
| Toque guardado (1.1) na brasa do Cícero | Tocar até 0,12 s antes do espetinho ficar no ponto já serve (antes virava e o jogador perdia o ponto). Espetinho cru continua virando | `scripts/minigames/brasa.gd` `_pronto`, `GUARDA` | item 7 |

Cena de teste `?cena=nivel` agora mostra também o dinheiro subindo e o KABUM!.

## Conferido e já estava certo
- Onomatopeia, som com tom variado, personagem vivo parado, barras de dinheiro/moral/XP: feitos na primeira rodada e continuam passando.
- Lata do bar: só recebe valores positivos e a barra do HUD já é limitada à meta.

## Pendências (não aplicado, e por quê)
- Escala inteira dos pixels, tutorial sem texto, escada de dificuldade com respiro: continuam esperando o André (mexem em escala/roteiro).
- Toque guardado nos outros minigames: **pênalti e sinuca** usam ponteiro em movimento; guardar o toque ali mudaria a mira e pede teste no celular. **Espetinho e tijolo** ficam para a próxima entrega.
- Impacto dentro dos minigames: a tremida mexe só a câmera do mundo (o minigame fica por cima). Tremer o painel do minigame fica para quando cada um ganhar suas camadas.
- Recompensa "voando até onde fica guardada" (moeda voando até o caixa): pede arte de moeda própria do jogo; anotado.

---

# Terceira rodada — 21/12/2026 (tarde): personagens refeitos e 4 melhorias pedidas

Pedidos do André nesta tarde: Dirceu sem copiar o Higor (virou **ex-sogro do Adilson**, com o "quase jogou no Flamengo"
secundário), Tico com voz e "cachorro" mantidos mas **desculpa nova a cada venda** e **dono voltando atrás da coisa**,
**compra obrigatória**, retrato do Tico **mantido**, espeto do Cícero **de carne** (não verde), piadas de duplo sentido de
tiozão no **Zé Maria**, e as melhorias: primeiro dia gradual, Álbum de Causos, bairro por horário, minigames que faltavam.

Pesquisa: 10 vídeos de tiozão do Higor e 8 reels do Billy assistidos (notas em `docs/pesquisa-humor/NOTAS-BRUTAS-20-12.md`).
Falas gravadas nas vozes já aprovadas (Dirceu = voz 2 criada; Tico = voz 2; Osvaldo, Zé Maria, Prefeito, Genivaldo,
Expedito, Cícero, Adilson e Tonhão nas vozes aprovadas). Manifesto: `docs/pesquisa-humor/vozes-21-12.json`.

| O que | Onde |
|---|---|
| Seu Dirceu = ex-sogro do Adilson: nada presta, compara com o genro novo (instrutor da autoescola), bronca da madrugada, fofoca, "no meu tempo", joelho do Flamengo que avisa chuva; encontros com Tico (antena) e Genivaldo (Flamengo) | `scripts/semana/tiozada.gd` (dirceu, poste, negocio, sermao), `semana.gd` (nome, bar à noite) |
| A fofoca do Dirceu vale no domingo: "desconto de silêncio" do Beto | `semana.gd` `_fofoca_final` |
| Tico: 6 vendas (aspirador, som, pizza, cão de guarda = o Fiado, colchão do Dirceu, caderneta do fiado OBRIGATÓRIA), pergunta "isso aí não é roubado não, né?" com 6 desculpas diferentes, dono sempre volta (Naldo, Zé Maria, Osvaldo, Dirceu, Prefeito procurando o aspirador) | `tiozada.gd` (TICO_ITENS, DESCULPAS, pechincha, _fim_*, prefeito_volta), `semana.gd` `_prefeito` |
| Cícero: espeto de carne no sprite, retrato e corrida (sem verde); espeto do capeta agora é picanha com pimenta | `assets/chars/cicero.png`, `assets/portraits/cicero.png`, `assets/ui/minigames/cicero_corre.png`, `tiozada.gd` capeta |
| Zé Maria: 5 ciladas novas de tiozão de pescaria/churrasco (vara, minhoca, piranha, linguiça, cobra) — 26 no total | `scripts/semana/zemaria.gd` |
| Primeiro dia: setinha amarela pulando em cima de quem procurar em cada passo (sem ler texto) | `main.gd` `_atualiza_seta`, `story.gd` `marker_target` |
| Álbum de Causos: todo desfecho vira figurinha (341 no jogo, já contando os desfechos novos do Dominó, Noite da Lata e família do Tonhão), salvo fora do save, página na pausa e aviso de figurinha nova | `scripts/album.gd`, `main.gd` desfecho, `ui/menus.gd` `_page_album`, `tools/gera_album.py` |
| Bairro por horário: Cícero tarde/noite, Dirceu calçada de dia e bar de noite, Tico muda de esquina e some de noite, Zuleide só de manhã | `semana.gd` layout |
| Minigames que faltavam: impacto (pausa curta + tremida do painel) no tijolo, espetinho, sinuca e pênalti; toque guardado no tijolo (tolerância do prumo) | `scripts/minigames/*.gd` `_impacto`, `tijolo.gd` `PERFEITO_TOL` |

Testes rodados: `tests/regressao.tscn` 41 verificações, 0 falhas (novos: espeto sem verde, todas as falas com voz,
desculpa por venda, compra obrigatória, ciladas com voz, impacto nos 4 minigames, tolerância do tijolo, álbum);
cena `--cena=tiozada --robo` até "TIOZADA OK"; semanas completas no automático; capturas de tela (bar à noite com o
Dirceu, menu do Tico com a pergunta do roubo, álbum, setinha em cima do Nelsinho, tijolo).

Ficou de fora / pendências:
- Pênalti e sinuca sem toque guardado (ponteiro em movimento: mexer muda a mira; pede teste no celular).
- Seta do primeiro dia só aponta pra pessoas; passos que pedem objeto (engradado, chave 13) seguem só com texto.
- Retrato do Tico: mantido o atual por decisão do André.
- Ouvir as falas novas no celular (não dá pra eu ouvir).
- Junção com a outra rodada do mesmo dia (abertura gradual, balcão com gestos, Dominó, Noite da Lata): o Dirceu chega na
  quinta e o Tico e o Cícero na sexta, então numa semana o jogador vê só parte das 6 vendas do Tico (as outras ficam pra
  semana seguinte/rejogada). Os horários deste lote valem por cima da chegada por dia.

## Decisões do Claude no que dependia do André (21/12, noite)
- **Pênalti e sinuca:** a outra conversa já trocou pelo arrasto (sinuca estilingue, pênalti de dedo). Fiquei com a versão dela.
- **Tico:** uma venda por turno (manhã ou tarde), não por dia, e nova ordem: aspirador → colchão do Dirceu → caderneta
  do fiado (obrigatória) → som → pizza → cão. Com a chegada na sexta, o jogador agora vê o rolo da caderneta.
  O soprador do aspirador joga a caderneta na rua e na venda seguinte o Tico "acha" ela: a história fecha.
  O Expedito só fala do sumiço do som depois da 4ª venda.
- **Vozes:** sem trocar voz nenhuma, igualei o volume de todas as falas em -19 LUFS (antes iam de -22 a -12:
  umas sussurradas, outras estourando). 249 arquivos ajustados.

## Auditoria depois das duas conversas (21/12, noite)
Rodado no código já juntado (as duas conversas): testes automáticos 45/45; 5 semanas completas no automático
(sementes 3, 5, 11, 29, 47) sem erro, com 3 finais diferentes; 74 cenas de teste; cena dos tiozões até o fim;
capturas da sinuca estilingue, pênalti de dedo, balcão, Tico, Dirceu e manhã de terça.
Corrigido:
- Tico fechava no "dezão" calado e sempre pedia "um pedacinho" (fala da pizza) em qualquer venda: agora aceita o dez
  com fala própria e só pede pedaço na pizza; nas outras, despedida própria (escrita).
- Duas linhas da semana quebravam se o "chato do dia" ou o "cliente" ainda não estivessem sorteados.
