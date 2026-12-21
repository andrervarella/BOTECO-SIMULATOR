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
