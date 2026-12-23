# Lapidação da semana (22/12/2026, noite)

Pedido do André: "faça o que falta e tudo que pode ser feito pra lapidar a experiência, humor, amarração da história e experiência do jogador".
Método: 7 semanas do robô lidas como transcrição, medição de texto repetido, filmagem das cenas novas na versão web. Valores são hipóteses testáveis.

## O que foi medido
| | antes | depois |
|---|---|---|
| Texto repetido dentro da mesma semana | 26% | 11% (24 semanas) |
| Casa do Adilson saindo do nível 0 (robô ao acaso) | 0 de 7 | às vezes (material agora se compra na obra) |

## O que mudou
1. **Piada que não se repete** (`semana/variado.gd`): da 2ª vez em diante cada fala, menu ou cartão que volta ganha outra versão. Sorteio sem repetição para saudações, conselhos do gaúcho e apostas. Correção junto: a saudação tocava sempre a mesma voz, mesmo com outro texto no balão.
2. **O Beto ronda o bar** (`semana/beto_rondas.gd`): uma cena por manhã na porta do bar, preparando o bigode do domingo (elogio, trena, ensaio, navalha, última pista do Firmino). Substitui o aviso escrito.
3. **Fila da lata** (`semana/fila_lata.gd`): domingo, 19h30, até 4 vizinhos entram por causa das escolhas da semana (até R$ 26 no total; quem foi enrolado vem só avisar que não põe).
4. **O Linguarudo** (`ui/jornal.gd`): jornal no fim de cada dia (manchete com foto, lata, classificado, tempo, gancho de amanhã), no lugar do boletim da meia-noite e do Plantão da manhã. Edição final com o resultado.
5. **Onde a gente parou**: ao continuar o jogo salvo, resumo de uma caixa.
6. **O bairro reage** (`semana/reage.gd`): até dois vizinhos comentam em balãozinho depois do desfecho.
7. **A lata existe**: em cima do balcão, em 3 estados (vazia, meio, transbordando). Trena, navalha, pincel e letreiro na mão do Beto. Arte: PixelLab, objeto 9d51d7d0.
8. **Ficou pra próxima semana**: até 3 pistas do que o jogador não viu, na tela final.

## Coerência corrigida
- Domingo tinha boletim da MEIA-NOITE antes do confronto das OITO. Agora: fila 19h30, vaquinha 19h45, Beto 20h.
- O Fiado cheirava a "linguiça do pagode" na sexta (o pagode é sábado). O Uélinton perdeu a bike "na terça" (foi segunda).
- A desculpa do Tonhão citava o apagão e o velório antes de acontecerem.
- A trilha dava ao personagem errado o crédito da vassoura, do apagão etc. Agora guarda quem resolveu (`tr_quem_*`).
- "Sofá na pensão" x "barraco de lona": vale o barraco, no terreno que era do avô. Regravados `narrador/cap_terca2` e `adilson/v19_07b`.
- Falas da Dona Nalva em pessoa apareciam como "(no telefone)". Domingo ela liga pelo aniversário de casamento (5ª ligação nova).
- A opção de cima sumia da tela quando havia 4 escolhas compridas. Apelido com aspas dobradas.

## Vozes
47 falas novas (`bt_*`, `fl_*`, `vd_*`) nas vozes aprovadas, eleven_v4, escolhidas por medição de tom e timbre. Não ouvidas por ninguém ainda. As mais fora do padrão: tonhao/vd_3 (+32% de tom), beto/bt_4 (-37%, fala baixinho de propósito).
As outras variações estão só escritas.

## Pendências
- Android de verdade: fluidez, tamanho da letra do jornal, tempo das cenas do Beto.
- Reservar voz pras variações que mais aparecerem se o André gostar.

## Medição final (robô)
Ao acaso 8 de 24 semanas salvam o bar; quem cuida da lata 10 de 10; quem larga 0 de 10 (igual a antes).

## Revisão por outro agente
8 achados, todos corrigidos: voz antiga na fala da Sandra, Uélinton mudo, controle solto durante o resumo, Naldo cobrando venda que podia não ter acontecido, Adilson e Tonhão ausentes na fila, letreiro no jornal final, feijoada prometida com a lata cheia, Fiado fora do lugar. Teste novo: toda gravação do manifesto precisa ter um balão com o mesmo texto.
