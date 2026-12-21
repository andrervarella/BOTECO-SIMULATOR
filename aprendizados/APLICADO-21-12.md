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

Testes que rodaram de verdade: `tests/regressao.tscn` (**26 verificações, 0 falhas**), jogada automática completa (sementes 1, 3 e 7: semana inteira até o fim, 0 erros de script), robô das cenas (`tools/testa_cenas.sh`, 0 erros) e capturas da versão web (cena `?cena=nivel` gravada quadro a quadro, `?cena=brasa`). **Não testado em Android.**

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
