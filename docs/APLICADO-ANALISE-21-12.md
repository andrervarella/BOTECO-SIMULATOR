# O que foi aplicado da análise profunda — 21/12/2026

O André aprovou toda a `ANALISE-PROFUNDA-21-12.md` e pediu também o balcão com gestos e o apartar briga com gesto próprio. Tom: popular, pastelão, toscão, sempre com alguém entrando numa fria.

## Implementado (branch `prototype/vertical-slice`)
| Item | Onde | O que faz |
|---|---|---|
| Abertura gradual (P4) | `semana/abertura.gd`, `layout()` | Terça só o povo da história principal; quarta Expedito, Padre, Zuleide e Lourival; quinta Uélinton, Zizico e Dirceu; sexta Prefeito, Cícero e Tico. Vendinha fechada com plaquinha até quinta. Menos narração por turno (o chato do dia e o "SEXTOU" viraram aviso curto). |
| Desculpas do Tonhão (P2) | `minigames/desculpa.gd`, `_desculpa_tonhao()` | 3 cartas (culpado, motivo, prazo), relógio por fileira, desconfiômetro, desculpa repetida o cliente lembra, absurda demais vira "desculpa lendária". Entra no "enrolar" e quando o conserto dá errado. |
| Família do Tonhão (H3) | `semana/familia_tonhao.gd` | Dona Nalva liga no meio da tarde (quarta em diante): mistura, excursão da Kellyane, Tonhão Júnior e o ventilador, trigêmeos e a janela do Dirceu. Duas saídas prontas em cada ligação. Epílogo no domingo. |
| Dominó do Dia (P1) | `semana/domino.gd` | Quarta (bilhete do avestruz), sexta (caixa de som "doa-se") e sábado (bolo da Dona Cotinha): a manhã do Adilson decide o galho; a tarde do Tonhão e a noite do Osvaldo caem nele. |
| Noite da Lata (P5, H1, H7) | `semana/noite_lata.gd`, `_final()` | Segredo do Beto: o bigode do Osvaldo apostado no truco de 98. Pistas com o Firmino (quarta+) e o Genivaldo (quinta+). Domingo: revanche no truco, raspar o bigode, recusar, entregar a chave ou jogar na cara a Brasília que o Beto deve ao Firmino. Epílogos de Adilson, Tonhão e Osvaldo. |
| Bicicleta e ex (H4, H5) | `noite_lata.gd` | Domingo cedo o Uélinton cobra a bicicleta. A Rosimeire (ex do Adilson) manda áudio no zap toda noite. |
| Balcão com gestos (pedido do André) | `minigames/balcao.gd` | Cerveja: segurar pra virar a garrafa e encher o copo americano até a linha (rápido vira espuma, passou transborda). Pinga: dose no copinho ("pro santo"). Coxinha: pinça na estufa, foge da de ontem. Espetinho: virar e tirar na brasa. Entrega: arrastar o copo até o freguês com a força certa. Fila de 3 com pedido em gíria; o chato muda o pedido. Primeiro dia só cerveja e pinga. |
| Intervalo do jogo (P6) | `_futebol()` | Antes do placar, rush de 8 fregueses no balcão. |
| Apartar briga | `minigames/apartar.gd` | Deslizar pro lado de quem avança, segurar no meio quando os dois vêm, tocar na cadeira voando. Usado na briga da política e na briga do futebol. |
| Fundo do bar com o elenco | `minigames/bar_fundo.gd`, `assets/ui/minigames/balcao_vazio_bg.png` | Fundo antigo tinha pessoas pintadas que não são do elenco. Agora o salão está vazio (inpaint PixelLab) e o nosso elenco aparece animado nas mesas, reagindo (festa num acerto, susto num desastre). |
| Cenas animadas com sprites | `noite_lata.gd`, `familia_tonhao.gd` | Beto entra no bar andando, Firmino pula, Beto foge, Genivaldo vem com a bacia, o Fiado late na saída, o Tonhão pula a cada toque do telefone. |
| Bairro vivo e piada que volta (P3) | `semana/gags.gd` | Na rua, cenas curtas sem menu: o Fiado foge com um objeto roubado (um por dia), o Genivaldo cambaleia, o Osvaldo corre atrás do Nelsinho. No domingo acham a casinha do Fiado. |
| Sons novos | `assets/audio/sfx/despeja, desliza, chiado, derrama.ogg` | Gerados no PixelLab. |

## Testes que rodaram de verdade
- Regressão: 0 falhas.
- Partidas completas no robô, sementes 1, 3 e 7: 0 erros de script, semana até o final.
- Cenas de teste no robô: `mg_balcao`, `mg_rush`, `mg_desculpa`, `mg_apartar`, `nalva`, `domino`, `noitelata`: 0 erros.
- Capturas na versão web: balcão (garrafa virando, espuma, copo pronto pra arrastar), apartar, desculpa, Noite da Lata com o Beto entrando e fugindo, gag do Fiado na rua.
- **Não testado num Android de verdade.**

## Pendências
- Testar no Android: força do arrasto do copo, tempo de segurar a garrafa e tamanho dos botões.
- Falas novas estão só escritas (sem voz). Se o André quiser, gravar com as vozes aprovadas (`VOZES-IDS.txt`).
- Retratos da Nalva e da Rosimeire não existem (aparecem sem retrato, no telefone e no zap).
- Sprite do Osvaldo sem bigode (depois da raspagem) não existe; hoje é só texto.
- O "pro santo" da pinga é só fala; poderia virar animação.
- Levar o balcão com gestos e o apartar para o Fiado Só Amanhã (próxima tarefa).

## 21/12 tarde — pedidos novos do André
- Primeiro contato com o Nelsinho refeito: a bicicleta é da sogra dele, Dona Jurema ("levaram a sogra e pagaram pra não devolver", tema de samba de malandro contado com palavras nossas, sem copiar letra). Ele aluga a magrela por dez; opções: pagar (mané), botar pilha, **dar a volta no malandro** (teste de malandragem: ganha a bike de graça + R$5, ou paga quinze) e trocar pela chave do Del Rey. Ligação: o Gumercindo reconhece a bike da Jurema; o Nelsinho comenta na calçada depois.
- Gumercindo com conselhos "de bagual" (costela, chimarrão, quem lava a cuia). Pesquisa sobre o "Rubão do Pontaço" não achou fonte; o estilo foi escrito no tom do gaúcho que já existe.
- 15 falas novas gravadas nas vozes aprovadas (Nelsinho, Adilson, Gumercindo), conferidas pela transcrição; mapeadas em `vox/falas.json`.
- Barrinha de XP animada em cada atributo no cartão de desfecho (enche com som; pisca ao subir de nível). Cena de teste `?cena=xpbar`.
- Dona Nalva e Rosimeire: sprite andando (PixelLab) e retrato; a Nalva aparece em pessoa de chinelo quando a enrolação falha; a Rosimeire aparece em 3 noites com a fala escrita (sem voz).
- Osvaldo sem bigode: sprite e retrato trocam quando o bigode é raspado na Noite da Lata.
- Animação "pro santo" no balcão (copinho inclina, gole cai, poça e aureolinha).
- Testes: regressão 0 falhas; jogadas automáticas sementes 1, 2, 3, 5, 7 sem erro; captura web da barra de XP. Não testado em Android real.

## 21/12 noite — toque nos minigames (pesquisa docs/TOQUE-MINIGAMES-21-12.md)
- Sinuca: estilingue. Encosta, puxa pra trás e solta; lado do puxão = mira, tamanho = força; puxou demais a bola pula da mesa. Bebida treme a mira enquanto puxa.
- Pênalti: chute de dedo. Desliza da bola pro gol; direção = canto, velocidade = altura (rápido demais vai no telhado), curva = efeito (goleiro alcança menos).
- Conserto do Tonhão: gira o dedo em volta do parafuso no sentido do relógio; 2 voltas por parafuso; rápido demais espana a rosca (vira erro). Gambiarra deixa girar mais rápido.
- Testes novos na regressão para os três gestos. Teclado continua funcionando (E/Enter).
- Brasa do Cícero: desliza no espetinho — pra cima vira (o espeto pula no ar), pro lado serve, pra baixo joga fora. Toque parado só mostra a dica.
- Fuga: arrasta o Adilson de um esconderijo pro outro (tocar no esconderijo continua valendo).
- Pensão (sargento): segura o dedo pra armar a bagunça e solta quando o sargento pisar na zona.

## 22/12 — Conferência das vozes por transcrição
- Juntei as 148 falas novas (Boteco e Fiado) num áudio só e transcrevi no ElevenLabs. 146 bateram com o texto do balão.
- Beto: a voz fala "porra" no lugar de "ôrra"; o balão passou a escrever "porra" (texto = fala).
- Naldo n21_03: a voz dizia "doce" no lugar de "doa-se"; regravada com a mesma voz.
- Regravadas antes (fora do tom das aprovadas): Zé Maria (cobra, piranha, linguiça), Tico (desc4, n21_01, enc_tico_expedito_3), Prefeito (tico_asp1), Genivaldo (enc_dirceu_genivaldo_2), Expedito (enc_tico_expedito_2).
- "Mas bah" aparece como "mas bate" na transcrição: é o sotaque, não erro.

## 22/12 (noite) — pendências da outra conversa, agora tocadas aqui
- Boteco passa a ser tocado só nesta conversa; o Fiado Só Amanhã fica na outra.
- **Vardeci nos 7 causos da obra:** falas gravadas com a voz aprovada (vox/vardeci/c_*.ogg).
- **Placa do Prefeito "ZÉ PROMESSA":** aparece na frente da casa no mapa quando o rolo da telha dá certo (assets/props/placa_prefeito.png, PixelLab + letra pixel).
- **Progressão gradual:** na primeira vez de cada minigame aparece um cartão "PRIMEIRA VEZ" com o gesto, o minigame vem mais fácil (handicap -0,6) e sem surpresa no meio (main.gd MG_PRIMEIRA).
- **Sargento Moreira andando de lado com pernas:** folha nova fuga_moreira_v2.png (PixelLab, a partir do sprite de frente); usada na pensão e na fuga.
- **Narrador com voz só nos momentos importantes** (decisão do André): locutor velho de rádio de madrugada (bira, myr2KtLM8aMa1qDlH4ji). Gravados: abertura, as 6 aberturas de capítulo, velório e pênaltis (vox/narrador). O resto da narração continua só em texto.
- **Casa do Adilson por dentro:** entra pela porta da casa no mapa. Três interiores do PixelLab conforme o nível: barraco (0-1), obra (2-3), pronta (4-5), com colchão/cama, goteira, fogão/geladeira e TV. Cenas de teste ?cena=casad0, casad2, casad4.
- Foto do time (ChatGPT, lote 04) conferida com os retratos e colocada na abertura da semifinal (ui/cenas/time_unidos.png).

## 22/12 (21h) — botões em relevo e letra legível (referências do André: Township)
- Só interface; história, arte e jogabilidade iguais. Regra: **tocável = alto-relevo colorido** (scripts/ui/relevo.gd, desenhado por vetor); **informação = plano e escuro**.
- Cor = função: verde avança, âmbar comum, azul menu/voltar, vermelho ação forte, creme com letra escura para texto comprido. Escolhas de diálogo são todas iguais (nunca entregam a "boa").
- Letra: Lilita One nos botões/números; Nunito ExtraBold (OFL) no texto corrido, inclusive minigames. Nada menor que 11 nos rótulos. Texto comprido no diálogo diminui para caber na caixa.
- Narrador nos 8 finais da semana (vox/narrador/final_*.ogg). No final CPF o valor em reais saiu da frase (a voz não tem como ler valor variável; ele aparece na tela seguinte).
- Zé Maria conferido: piadas de duplo sentido já reescritas e gravadas em 21/12.
