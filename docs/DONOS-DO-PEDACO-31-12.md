# Donos do Pedaço (31/12/2026)

Pedido do André: "Faça tudo que vc sugeriu". Ramo `donos/pedaco`, código novo em `game/scripts/donos/`, arte em `game/assets/donos/` e `game/assets/portraits/emo/`. A versão guardada `guardado/versao-2026-12-29` não foi tocada.

## O que entrou
| Parte | Arquivo | Como funciona |
|---|---|---|
| Poderes | `poderes.gd` | Trapalhada enche a barra CARA DE PAU (desfecho ruim +30, teste perdido +25, minigame perdido +45). Cheia: Adilson METE O LOUCO vira conversa perdida; Tonhão GAMBIARRA segura minigame perdido (3,2 s pra apertar); Osvaldo OLHAR DE DONO deixa o minigame a 40% da velocidade por 5 s. Não vale em sorte pura (moeda, bingo, búzios), na lupa nem no Beto. |
| Donos do Pedaço | `chefes.gd` | Entrada com nome e música própria. Brutão: ciúme (GRITAR no `fuga.gd`). Sargento: cafezinho (garrafa com vapor no `pensao.gd`). Expedito: notícia melhor que a dívida (pular na manchete, `cobrador.gd`). Vencer dá o item dele. |
| Beto em 3 fases | `chefe_beto.gd` | 1 letra miúda, 2 capinhas e copos, 3 verdade na hora em que ele vacila. Pistas da semana valem 34 na barra dele; frase fraca vale 15. Vitória: R$ 30 na lata e 1 ponto na frente no truco. Derrota: ele larga 1 ponto na frente. |
| Bugigangas | `itens.gd` | 11 itens, 2 vagas por personagem, efeito e defeito, aparecem no boneco. Trocar em MENU > Inventário. |
| História do Beto | `noite_lata.gd` `passado()` | Em 98 ele tinha 19 anos e lavava copo no bar; o Osvaldo gritou "carta marcada", fugiu e no outro dia botou ele pra fora. Escolha: cadeira ou microfone. Muda desfecho e epílogo. |
| Gancho do dia | `gancho.gd` | Batida na porta e silhueta de quem vem amanhã, depois do jornal. |
| Rostos | `emocao.gd` | 18 retratos (susto, raiva, choro) de 7 personagens; trocam só com sinal claro na fala. |
| Chuva | `chuva.gd` | Rua na quinta de tarde e de noite. |
| Bar mudando | `reforma.gd` | Lata em 50/100/150/200/250: some goteira, rachadura, lixo e luz piscando; entram planta, girassol, foto e troféu. |
| Causo do Dia | `causo.gd` | 10 desafios x 6 condições pela data de Brasília. Só a primeira tentativa do dia vale. Guarda no aparelho. |
| Mandar no zap | `zap.gd` | Cartão 1080x1350 da manchete e do causo; compartilha, copia ou pede print. |

## Decisões
- O Brutão agora aparece no sábado à noite pra quem não mandou dedicatória: o gancho de sexta promete e cumpre.
- O microfone do Expedito dobra a perda de moral (item com defeito de verdade).
- Nenhuma opção indica qual é a "boa".
- Números (barra, danos, preços) são hipóteses testáveis.

## Como ver cada parte
`?cena=don_brutao | don_moreira | don_expedito | don_beto | don_bigode | don_poder | don_olho | don_gancho | don_causo | don_inv | don_jornal | don_passado | don_card`. Nada disso grava no jogo salvo.

## Pendências
- Ouvir as 18 falas novas (tom medido, ninguém ouviu) e a música `dono_pedaco`.
- Jogar no Android de verdade: ritmo do botão do poder, tamanho do OLHO e as capinhas do Beto.
- Causo do Dia não tem placar online: cada um compara pelo cartão.
- Rostos só dos 7 principais. Osvaldo sem bigode fica com o rosto normal.
- Levar pra experiência de venda depois da aprovação.
- Causo do Dia: fechar a página no meio não gasta a tentativa (de propósito, pra não punir celular que trava; dá pra trapacear).

## Revisão independente (31/12)
7 problemas, todos corrigidos: olhos do Osvaldo tapavam o pedido; Brutão de sábado contava pro Osvaldo; gambiarra não valia na bancada; OLHO aparecia na luta do Beto; gambiarra dava conserto perfeito; Causo dizia "hoje tá mais fácil"; a história do Beto batia de frente com a pista do Firmino (fala regravada).
