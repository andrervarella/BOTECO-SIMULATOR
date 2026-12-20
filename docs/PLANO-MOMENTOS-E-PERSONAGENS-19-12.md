# Plano aprovado pelo André em 19/12/2026 — "menos sistema, mais momento"

Regra geral: o bar é o centro (toda história começa ou termina no balcão). Personagens caricatos e
estereotipados. Vozes sempre caricatas e de gente com mais de 60 anos (exceção: o motoboy, voz de moleque
atentado). Uma música-tema caricata por personagem (PixelLab).

## Mecânicas aprovadas (A FAZER, nesta ordem)
1. Apelido do bairro: nasce da pior burrada, gruda no HUD, nas falas e no cartão do zap.
2. "Mete o louco" em toda conversa: resposta educada + resposta doida, cada uma com desfecho.
3. Caderneta do fiado como placar do fim da semana (quem deve pra quem).
4. Grupo do bairro no zap: tela de grupo falso com as fofocas espalhadas, áudio curto e figurinha.

## Cenas aprovadas (A FAZER)
- Carro do ovo interrompe a conversa mais séria (precisa de sprite do carro + som de megafone).
- Falta luz na mão decisiva do truco.
- Velório do sujeito que devia pra todo mundo.

## Personagens aprovados
| Personagem | Papel / gameplay | Voz pedida | Arte (PixelLab) |
|---|---|---|---|
| Padre Quirino | quermesse, bingo (cantar a pedra), confessionário = ouve pecado do bairro (fofoca lendária; usar ou guardar) | orador, 60+ | sprite c3c83e4d-26b9-443a-b2c5-65c5e0f3e7d9, retrato job c72be8c3-3ec3-4026-920a-911a1fd5cefb |
| Dona Zuleide | benzedeira/cartomante: previsão do dia (bônus ou azar), búzios (memória) | velhinha calma, que benze faz tempo | sprite 941eef71-5a42-41f7-9df3-d684afe3568d, retrato job 363ae4f3-6cd3-4808-996f-183403424692 |
| Seu Lourival | técnico do Unidos do Fiado (várzea) | 60+, bravo, caricato | sprite ccfaa725-ebe3-42da-b37c-d5c93112a6cb, retrato job 7914611f-194d-4651-b999-3fa80e0fb480 |
| Uélinton | motoboy: entregas de bicicleta contra o relógio | moleque atentado | sprite d5081ce9-a1b6-49df-988a-a85afe88c522, retrato job 8e9bcb94-bc49-4812-9516-75f535afbe9a |
Músicas PixelLab: "Quermesse do Padre Quirino" (9dd68c11-2bc3-4a6d-8f45-cf04a36cdad6 / 2c0995f5-e0ef-4032-85b1-c87b8405b454),
"Hino do Unidos do Fiado" (d1220f42-3649-4b1b-a5f0-473cc918716d / 212687af-8e4f-4e56-88f2-55b57f668371). Faltam os temas da Zuleide e do Uélinton.
Vozes: NÃO criadas ainda. O ElevenLabs está em 30/30 vozes; precisa liberar vaga antes (a do Zizico, amostra 2, também espera vaga).

## Futebol de várzea: UNIDOS DO FIADO F.C. (foco pedido pelo André)
Tom: puro suco de várzea, engraçado e raiz, com briga, mas no fundo o bairro inteiro torce pelo time.
Mecânica "Domingo é dia de jogo" (evento que fecha a semana):
- Durante a semana o jogador MONTA O TIME no bar: convence gente a jogar (lábia), arruma camisa, bola e
  chuteira (bicos, vendinha do Zizico, ferro-velho). Quem você ajudou na semana joga melhor; quem você
  sacaneou falta ou joga contra.
- Barra "Torcida": cada favor feito ao bairro enche a arquibancada. Torcida cheia dá bônus no pênalti e
  esconde o time na hora da briga.
- No domingo, o jogo é uma sequência de 5 MOMENTOS curtos (não é simulador de futebol):
  1. Preleção do Lourival: escolher a resposta (educada ou "mete o louco").
  2. Lance de várzea sorteado: bola no telhado da Cotinha, cachorro Fiado invade e leva a bola,
     goleiro com a mão ocupada segurando a latinha, juiz comprado com cerveja, o time adversário
     chega de Kombi com 14 em campo, o artilheiro joga de chinelo.
  3. Pênalti (minigame de mira e força, batedor e goleiro).
  4. Confusão: "segura eu!" — apartar, entrar ou filmar pro Expedito (vira fofoca/Plantão).
  5. Resenha no bar: quem perdeu paga a conta; apelido do bairro pode nascer aqui.
- Desfechos: campeão do bairro (festa no bar, troféu de garrafa), vice honroso, W.O. por briga,
  jogo anulado porque a bola furou e ninguém tinha outra.
- Cantos de torcida e bordões do Lourival ("futebol é simples, o difícil é vocês").

## STATUS em 19/12, 18h (o que JÁ ESTÁ NO JOGO)
Código: game/scripts/semana/momentos.gd + minigames penalti.gd, bingo.gd, buzios.gd.
- FEITO: apelido do bairro (nasce de desfecho com moral <= -6; aparece no HUD, nas saudações, no zap e no final).
- FEITO: grupo do bairro no zap (tela no fim de cada dia) e caderneta do Osvaldo (tela antes do fim da semana).
- FEITO: carro do ovo (30% uma vez por dia, em conversa "séria" na rua; sprite, som, piada do Zé Maria).
- FEITO: falta de luz na mão decisiva do truco (30%, uma vez por partida) com 3 saídas.
- FEITO: velório do Seu Juvêncio Pindura (sexta de manhã) com 3 saídas.
- FEITO: Padre Quirino (bingo, confessar, ouvir o confessionário), Dona Zuleide (previsão que mexe nos testes do dia, búzios, simpatia),
  Uélinton (3 entregas por endereço de várzea), Seu Lourival (montar o time na semana; domingo à tarde o jogo em 5 momentos).
- FEITO: goleiro do Unidos é o Genivaldo (defende com a cara); goleiro do Real Matismo é o Beto do Rolo.
- FEITO: músicas-tema (igreja, varzea, benzedeira, motoboy) e vozes de Zizico, Padre, Zuleide e Lourival.
- "Mete o louco": todo conteúdo novo tem; falta revisar as conversas antigas uma a uma. PENDÊNCIA.
- PENDÊNCIAS: voz do Uélinton (aguarda escolha, 2ª rodada); falas dos desfechos e menus novos sem voz além das listadas;
  placa "PRIZE" em inglês na arte da igreja (trocar); testes automáticos não entram nos personagens novos (testados por cena, em modo demo);
  nada testado em celular real; forró e pagode do Bira; campeonato de dança com prêmio; "dopamina" nos minigames (combo, sequência, baú do dia).

## STATUS em 19/12, 18h20
- FEITO: minigame "Genivaldo no gol" (goleiro.gd): arrasta o dedo, defende com a cara, a cara vai ficando arrebentada; arte de herói no desfecho de campeão.
- FEITO: voz do Uélinton (rodada 3, voz 1) com 4 falas.
- FEITO: camada de recompensa em TODOS os minigames (momentos.gd, func dopamina): sequência "tá embalado" com bônus, bico do dia (+R$ 8),
  prêmio surpresa (bala, R$ 3, sorte), "quase!", recorde do bairro contra um personagem. Sons: combo, premio, torcida_gol, torcida_uuh.
- FEITO: "A vassoura do Osvaldo sumiu" (quinta à tarde, investigação com 3 pistas) e "Guerra do disjuntor" (sábado à noite).
- FEITO: plaquinha em inglês da igreja removida; robô de teste tools/testa_cenas.sh; docs/PROCESSO-ESTUDIO.md.
- Causos reprovados pelo André (não fazer): galo das 4h, fumaça do espetinho, Fiado fofoqueiro, guerra dos capachos.
- PENDÊNCIAS: revisar "mete o louco" nas conversas antigas; combo/efeito DENTRO de cada minigame antigo (hoje a recompensa é no fim);
  falas novas (vassoura, disjuntor, velório, desfechos) sem voz; forró e pagode do Bira; campeonato de dança com prêmio;
  polimento de layout/interface; nada testado em celular real.

## STATUS em 19/12, 19h
- OTIMIZAÇÃO (o André relatou jogo pesado, som picotando): músicas regravadas em mono 24 kHz com no máximo 64 s (originais em backup fora do repo);
  só 2 músicas ficam na memória; vídeo de abertura saiu do jogo (ficou só a vinheta AV Games); tela em resolução normal no navegador (allow_hidpi=false).
  Pacote do jogo caiu de 47 MB para 33 MB; APK de 71 MB para 57 MB. NÃO medido em celular real.
- Abertura do jogo: 4 imagens com narração (cerca de 24 s) em scripts/ui/intro.gd. O vídeo de abertura virou arquivo de marketing.
- FEITO: eventos do Bira (quinta pagode, sexta forró, sábado campeonato de dança com prêmio de R$ 40), falando com o Bira à noite.
- FEITO: "mete o louco" nas conversas de bar (Firmino, Gumercindo, Genivaldo, Naldo, Nelsinho, Beto), uma vez por dia cada.
- FEITO: selo de sequência (x2, x3...) dentro de conserto, pênalti, goleiro e bingo; missão compacta no HUD; apelido na linha do título.
- FEITO: voz em 33 falas novas (vassoura, disjuntor, velório, carro do ovo, apagão, Genivaldo no gol, anúncios do Bira, missão do Firmino).
- FEITO: missão "As três do Seu Firmino" (dentadura, causo da onça, sinaleiro do truco contra o Prefeito).
- PENDÊNCIAS: fundo do baile diz "FLASHBACK" também no forró e no pagode; falas sem voz: Tonhão 44, Osvaldo 31, Adilson 28, Vardeci 12, Expedito 8;
  enxugar diálogos pouco engraçados; selo de sequência no truco, sinuca, balcão, tijolo e espetinho; nada testado em celular real.


## Status 19/12 (noite) — polimento
- Resolução: hidpi religado com teto de 2x (script no head dos dois presets web e no index do artifact). Texto nítido nos prints; peso no celular ainda NÃO medido por mim (depende do teste do André).
- "Salvar e ir pro menu inicial": não recarrega mais a cena (main.volta_titulo). Testado no navegador de teste: volta em tela cheia e "Continuar" retoma. O bug original (tela pequena no canto) não foi reproduzido aqui.
- Protagonistas: 4 falas cortadas, 4 encurtadas, 89 falas novas com voz (chaves v19_XX; Adilson 25, Osvaldo 30, Tonhão 34). Cortes por tempo de palavra; NÃO ouvidas uma a uma.
- Selo de sequência (MgUi.combo) agora também em truco, sinuca, atendimento, tijolo e espetinho.
- Forró e pagode usam baile_festa_bg.png (bandeirinhas, sem a placa FLASHBACK).
- Ideia futura registrada em EVENTOS-GRANA-E-IDEIAS: caça-níquel no bar.


## Status 19/12, 22h30 — correções do teste do André (jogou até o esconderijo da pensão)
- Esconderijo (fuga.gd) "travava": as áreas de toque ficavam no lugar antigo quando a tela mudava de tamanho (tela cheia). Agora refaz o layout
  sozinho. Também: 5 rodadas, bolinhas de rodada, botão DISTRAIR (1x), o Adilson treme quando o caçador chega perto. Conferido em print com troca de tamanho; NÃO conferido no celular.
- Conserto: aceita toque direto além do mouse emulado. Não reproduzi o travamento; correção por hipótese.
- Sinuca: mesma proteção de troca de tamanho.
- Personagens 20% maiores (actor.gd, TAM). Quem só tem 1 desenho por direção (Zizico, Jurandir, Lourival, Padre, Prefeito, Uélinton, Zuleide) agora ginga ao andar. PENDÊNCIA: animação de andar de verdade para esses 7 no PixelLab.
- Bar: colisão do balcão cobre tampo e frente; NPCs e pontos de ação descem pra frente do balcão; rádio de verdade em cima do balcão; plaquinha "FIADO SÓ AMANHÃ".
- Picapes novas (PixelLab): do Beto e das bebidas. Originais em /home/claude/assets_raw.
- Bicicleta: 195 (antes 150; a pé é 78).
- Falas "pela metade": causa achada por transcrição de 189 falas com texto conhecido. 19 tinham áudio mais curto que o balão (bordões antigos usados em falas maiores)
  e 1 bloco novo (Adilson v19_12 a v19_24) tinha os cortes deslocados. 15 regravadas com a mesma voz (chaves f_*), 5 com o texto ajustado ao áudio, bloco recortado por transcrição.
  NÃO conferidas: as 221 falas de menu/bordão sem texto fixo no código. corta.py agora avisa quando a contagem de palavras não bate.
- Campeonato de truco do bar (momentos.gd, camp_truco): da quinta em diante, 1x por semana, com o Firmino. 3 mesas (Nelsinho, Gumercindo, final com o Firmino), inscrição R$ 10, prêmio R$ 60, vice R$ 20.
  truco.gd ganhou adversário configurável (opp_pid, opp_nome, sem_apagao).
- Artifact: o pacote é dividido por tools/empacota (corte em múltiplo de 4, com conferência). O erro "atob" veio de um corte fora disso.


## Status 19/12, 23h
- Lista de escolhas: com mais de 4 opções vira 2 colunas com botões mais baixos (dialogue.gd). Antes passava do topo da tela no menu do Firmino.
- Carro do ovo com VOZ no megafone (pid "ovo", 3 falas + efeito de megafone por ffmpeg). Voz: "Sergio" da biblioteca do ElevenLabs
  (RGbeQtiShYRDVCrd9b9w), escolhida pelo Claude; NÃO aprovada pelo André ainda. Não ocupa vaga na biblioteca dele.
- Mete o louco do Nelsinho ("cobrar no megafone do carro do ovo"): cena nova assets/ui/cenas/ovo_cobranca.png (PixelLab; emblema da grade apagado),
  o carro do ovo dá o recado em voz alta e, se der errado, o Nelsinho responde no megafone (voz dele, chave "mega").
- PENDÊNCIA: os outros "mete o louco" do bar (Firmino, Gumercindo, Genivaldo, Naldo, Beto) continuam só com o texto do desfecho, sem cena nem voz.


## Status 20/12, 0h30 — fechamento do protótipo (o que dependia do Claude)
FEITO
- Artes dos dois finais da meta: endings/desfecho_bar_salvo.jpg e desfecho_beto_capinhas.jpg (PixelLab).
- Pagode com feijoada: ui/cenas/pagode_feijoada.png, mostrada na abertura do pagode de sábado.
- Animação de andar (6 quadros, 4 direções) para Zizico, Jurandir, Lourival, Padre, Prefeito, Uélinton e Zuleide. Folhas antigas em /home/claude/assets_raw/*_1quadro.png.
- Mete o louco do bar: cena (ui/cenas/louco_<pid>.png) e reação falada (chaves lc_ok / lc_no) para Firmino, Gumercindo, Genivaldo, Naldo e Beto, nas vozes aprovadas.
- Mete o louco em três escolhas do primeiro dia (cobrar o Nelsinho, pegar o serviço do Osvaldo, cobrar o Genivaldo). Sem voz.
- Esconderijo: o Adilson aparece como boneco, não mais como retrato. Retrato do Vardeci sem fundo.
- pedidos-chatgpt/LOTE-03: não precisa mais do ChatGPT. Casa das Primas e obra do Vardeci já tinham arte no jogo (primas_fachada.png, obra_casa.png).

NÃO FEITO, E POR QUÊ
- Voz nos desfechos e conferência das 221 falas de bordão: o ElevenLabs está com cerca de 7.900 créditos de 131.000 até a virada do mês. Não cabe.
- "Vaneirão das tias": a arte foi gerada (marketing/artes-extras/vaneirao_das_tias.png), mas o evento não existe no jogo. Fica como ideia.
- Mete o louco nas outras 8 escolhas do primeiro dia e nas 31 da semana que ainda não têm.
- Placa do campeonato de dança: mantida "FLASHBACK" (o campeonato é do baile flashback).
- Nada disto foi testado em celular pelo Claude.

## Status 20/12 — "mete o louco" em quase todo menu, vaneirão das tias, placa do campeonato

- **Primeiro dia:** 7 escolhas novas com "METE O LOUCO" (relógio do Nelsinho, engradados, leilão da bobina, revanche do Firmino, conselho do Gumercindo, crédito no bar, pagar a conta). Somando as 3 antigas, 10.
- **Semana:** tabela `LOUCO_MENU` em `semana.gd` com 19 menus (uma vez por dia cada) + 3 escolhas com opção própria (macaco hidráulico, lavar a oficina, rua com o nome).
- **Ficaram sem a opção (de propósito ou por limite técnico):** respostas da cilada do Zé Maria, "manda no zap", sim/não do pagode, fofoca da sinuca, desculpa pro Vardeci, inauguração da vendinha, e os menus que já tinham (NPC do bar, valor da aposta).
- **Sem voz:** as opções novas são só texto + som de acerto/erro (créditos do ElevenLabs no fim).
- **Vaneirão das Tias:** evento no bar pelo Gumercindo (R$ 5, uma vez por semana, par com a Dona Zuleide, R$ 15 se ganhar), cena `ui/cenas/vaneirao_tias.png`, estilo de dança "vaneirao".
- **Campeonato de dança:** fundo próprio com a placa CAMPEONATO (`ui/minigames/baile_camp_bg.png`).
- **Conferido:** robô de cenas 0 erros; 5 semanas automáticas até o fim; as 19 loucuras rodadas uma a uma (cena de teste `loucomenu`); prints do menu, do vaneirão e do campeonato. **Não conferido:** celular de verdade, áudio de ouvido.

## Status 20/12 (madrugada) — revisão de coerência do jogo inteiro

Método: 13 partidas completas pelo robô (primeiro dia + semana, caminhos diferentes), leitura de todas as falas/desfechos que apareceram, e prints de 16 cenas.

**Corrigido**
- Primeiro dia era "sexta" e o dia seguinte era terça: a fala do Osvaldo virou "Cinco da tarde. Hora de faturar..." (regravada, mesma voz).
- "Desde o carnaval do ANO PASSADO" brigava com os "seis meses" do Del Rey: virou "Desde o carnaval. Seis meses, Nelsinho. Seis!" (regravada, mesma voz).
- Tonhão dizia "amanhã cedo eu monto" e montava meia hora depois: virou "Me dá meia hora que eu monto" (regravada, mesma voz).
- Del Rey guinchado na sexta aparecia na rua e na oficina com defeito no mesmo dia: agora some da rua, e a conversa na oficina vira o resgate (multa, muro ou deixar lá), até tirar do pátio.
- Vassoura "desde 1989" x "vinte anos comigo": narração alinhada em vinte anos.
- Jogando de Osvaldo: virar a dose do Genivaldo e a dentadura do Firmino tinham desfecho falando do Osvaldo como outra pessoa; ganharam versão própria.
- Megafone do carro do ovo cobrando o Nelsinho aparecia mesmo com a dívida zerada: só aparece se ele deve.
- Barrado na Casa das Primas valia pros três; agora é só pra quem aprontou.
- Obra: a bronca "eu te dei dinheiro" saía de quem não tinha pago; o "mete o louco" da obra emendava a fala de "deixar descansar".
- Dinheiro do Adilson/Tonhão ficava negativo em alguns caminhos: travado em zero (só o caixa do bar fica no vermelho).
- Futebol da TV usava "Esporte Clube Fiado", confundindo com o time do bairro (Unidos do Fiado): virou Atlético Pindura x Esporte Clube Saideira.
- Boletim da meia-noite dizia "nada de novo" em dia cheio e repetia a mesma fofoca toda noite: agora fala da cena do dia.
- Lata já cheia e o texto ainda pedindo pra encher; duas barrigas roncando em frase repetida; "BICO! Bico:" duplicado; vaneirão dizia "sábado à noite" em qualquer dia; Zé Maria dizia "caiu ontem" dias depois; "mecânico de 60 anos".
- Arte: dois escudos no muro do campo pareciam de clube de verdade (apagados) e rótulos de refrigerante da vendinha pareciam marca real (recoloridos). Originais guardados fora do jogo.

**Ficou como está (avisado ao André)**
- Sábado concentra apagão, pagode, baile e campeonato de dança na mesma noite.
- "Teu banhero" do Vardeci é dito também pra quem pagou o material sem ser dono da casa.
- Vassoura e apagão não têm arte de cena própria (aparecem por cima do mapa).

**Não conferido:** celular de verdade, áudio de ouvido, mensagens do zap uma a uma, caminhos que o robô não sorteou.

## Status 20/12 (manhã) — três pendências da revisão + primeiro passo de equilíbrio

- **Sábado desafogado:** a guerra do disjuntor (apagão) foi pra QUARTA à noite (paredão testando o som x novena do Padre). Sábado ficou: pagode da feijoada no fim de tarde (esquenta) e, à noite, o baile flashback com o campeonato de dança.
- **Cenas novas (PixelLab):** `ui/cenas/vassoura_sumiu.png` e `ui/cenas/apagao_bairro.png`. Na da vassoura apaguei à mão uma vassoura que tinha sobrado atrás do freezer (original em assets_raw).
- **Vardeci:** a fala do azulejo ("teu banhero") só sai pro Adilson, dono da casa; quem pagou sem ser dono ouve as outras.
- **Proteção contra azar:** cada teste de sorte errado em seguida soma +8% no próximo (até +24%), zera quando acerta. Aparece no aviso como "+maré virando".
- **Vaquinha do último minuto:** domingo, antes do Beto contar, se faltam até R$ 80 na lata, o jogador escolhe virar os bolsos dos três. Em 13 partidas do robô, a lata ficou a menos de R$ 60 da meta em 6, com mais de R$ 200 parado nos bolsos.
- **Medido nas partidas do robô:** o Adilson termina quase sempre com menos de R$ 30; Tonhão e Osvaldo com R$ 100 a R$ 400. Não mexi nisso ainda.
- **Conferido:** robô de cenas 0 erros, 4 semanas completas, prints das duas cenas novas. **Não conferido:** celular, áudio.

## Status 20/12 (tarde) — minigame da pensão refeito, semifinal da várzea, trailers curtos

- **Esconde o Adilson (pensão):** minigame novo `scripts/minigames/pensao.gd`. Adilson e sargento de corpo inteiro; zona amarela no chão; apertar quando o sargento pisa nela. 5 rodadas: gritar truco, derrubar o copo, rádio no talo, pedir seis, correr pro banheiro. 3 desconfianças = pego. O sargento fala ("Cadê aquele safado?", "Tá devendo a pensão da mulher dele!"). Cenas de teste: `pensmg`, `pensmgauto`. A folha do sargento só tem corpo inteiro de frente e de costas (as de lado cortam as pernas): ele anda gingando de frente.
- **Várzea:** virou SEMIFINAL da Copa do Buracão (final futura contra o Atlético Pindura). Goleiro adversário novo, o Tonelada (`chars/goleiro_matismo.png`, PixelLab), no lugar do Beto. Torcida zoa a cada bola nos dois minigames. Desfechos reescritos (Genivaldo herói arrebentado / culpa do Genivaldo / figurinha no zap).
- **Trailers:** comercial v7 (gameplay, 79 s) e três curtos de ~20 s em `marketing/` (`build_comercial7.py`, `build_curtos.py`). Narração na voz do Bira FM.

### Pendências pedidas pelo André em 20/12 (ainda não feitas)
- Narrador contando a história ao longo do jogo (imersão), não só nos trailers.
- Foto do time de futebol na apresentação do jogo (pedido de imagem em `pedidos-chatgpt/`).
- Zé Maria: reescrever as piadas na linguagem de contador de piada de duplo sentido do povão.
- Progressão gradual: cada minigame apresentado aos poucos, com a primeira vez mais fácil e explicada.
- Folha de caminhada de lado do Sargento Moreira com pernas (PixelLab).

## Status 20/12 (14h) — sinuca, burburinho do bar, desculpas do Vardeci
- **Sinuca:** o taco agora fica atrás da bola branca (com folga que cresce com a força) e a mira é um pontilhado saindo da frente da bola.
- **Bar:** `sfx/amb_bar.ogg` trocado por burburinho de gente conversando (PixelLab, 18 s em loop) e canal de ambiente subiu de -16 para -11 dB. O antigo ficou guardado fora do jogo.
- **Vardeci:** as 8 desculpas reescritas mais escrachadas (parede torta de propósito, porta que abre pra parede, vó que morreu pela terceira vez, tomada no box, piso com caimento pro quarto, janela pra sala do vizinho, cano que sobrou, nível torto de sexta) e regravadas na mesma voz 1iqz4vx5bbhE216RFB4P. Áudios antigos guardados fora do jogo.
- **Não conferido:** nada disso foi ouvido; só medido volume e conferida a contagem de palavras do corte.

## Status 20/12 (tarde) — tiozada da rua + nada some sozinho
- **Personagens novos (originais, a partir da pesquisa em docs/pesquisa-humor/):** Seu Dirceu (tiozão da rua,
  aparece a partir de terça), Cícero Diferenciado (espetinho, substitui o Severino em tudo: barraca, bico na brasa,
  minigame do Fiado com 3 artes novas, placa do mapa) e Tico Desapego (vende um "achado" por dia com pechincha).
  Sprites, retratos e vozes novas (ElevenLabs, aprovadas pelo André). Código: game/scripts/semana/tiozada.gd.
- **Encontros** entre os novos e o bairro (Osvaldo, Zé Maria, Firmino, Expedito), um por dia no máximo, só quando
  faz sentido na história (ex.: o Expedito só fala do sumiço depois que o Tico já vendeu duas coisas).
- **Tonhão** ganhou o discurso de patrão de oficina; **Prefeito** a "emenda" no óculos do Dirceu; **Bira** os recados.
- **Toque pra continuar:** o cartão de troca de personagem não some mais sozinho (espera_toque em main.gd).
- **Ação na tela** (cena_ida em main.gd): as entregas do Uélinton acontecem pedalando até o endereço escolhido,
  com o narrador contando acerto/erro; a volta de Del Rey com o Genivaldo e o desfile no ponto de ônibus andam de verdade.
- Testes: cena "tiozada" (todas as escolhas dos três, 4 rodadas), robô de cenas 0 erros, semanas completas
  nas sementes 41, 77 e 5 sem erro (o robô agora visita Dirceu, Cícero e Tico). 91 falas novas conferidas
  palavra a palavra com o balão (transcrição do ElevenLabs).
- Não conferido: no celular de verdade; áudio de ouvido; avisos curtos (toasts) ainda somem sozinhos.
