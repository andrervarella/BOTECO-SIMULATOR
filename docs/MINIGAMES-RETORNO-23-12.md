# Minigames: retorno do André jogando no celular (23/12/2026)

## Espetinho
- Carinha de coitado enche a barra; aí o Genivaldo oferece e o jogador TOCA na faixa verde pro Fiado dar o bote. Animação nova do Fiado roubando, correndo e comendo.
- Mais fácil: Cícero fica 3 a 4,6 s de costas, avisa ~0,9 s antes de virar, e cachorro parado não é visto. Errar o bote não custa chance.

## Cerveja na cabeça
- Buraco preso na calçada desde o começo da viagem (com graveto e pano vermelho); o tranco acontece quando o pé chega nele.
- Tombo em 15 quadros, de barriga ou de costas conforme a pilha pendeu; engradados voam, quicam e quebram; estrelas; levanta.

## Truco
- Regra conferida (truco paulista): mão em melhor de 3 rodadas; fez as duas primeiras, acabou; 1 a 1, a 3ª decide. Empate na 1ª: vale a próxima. Empate na 2ª ou 3ª: vale quem fez a 1ª. O jogo já contava assim, só não mostrava. Agora tem painel das 3 rodadas com as cartas.
- As três empatadas: as fontes divergem (ninguém pontua x ponto de quem deu as cartas). Ficou "ninguém pontua".
- Manilhas com apelido (Zap, Copeta, Espadilha, Pica-fumo), gritos em balão de efeito colorido, falas de zoeira de mesa de bar, sem as ofensivas.
- Corrigido: ao pedir truco tocava a gravação de vitória da partida.

## Geral
- MgUi.balao (balão redondo) e MgUi.estouro / Estouro (onomatopeia colorida) valem pro jogo todo.

# Segunda leva (23/12, noite)
Tudo com sprite de corpo inteiro (PixelLab), pé no chão e dois polegares quando faz sentido.

## Conserto do Del Rey
- Motor grande, Tonhão de costas mexendo nele. Polegar esquerdo segura (ponteiro no verde), direito puxa a chave. Fora do verde esquenta, estoura (KABUM) e abre dois furos: tampar com os dois dedos conserta. No fim, dar a partida. Motor animado e com barulho.

## Goleiro
- Bola pequena girando em sprite, luvas de goleiro, 11 falas de bêbado do Genivaldo (gl00 a gl10).

## Fuga do Brutão
- Adilson corre de verdade pro dedo; pega mala, chapéu e chinelo e sai pela esquerda. Esconderijos: atrás do freezer, DEITADO embaixo da mesa de sinuca, atrás dos engradados, dentro do banheiro. O Brutão anda com lanterna, desconfia ("!"), corre atrás e revista esconderijo avisando antes.

## Apartar
- Salão com os três no chão. Segurar acalma e cansa o braço; tocar quando o anel fecha derruba o brigão sentado; cadeira voando se pega com um toque. A raiva dos dois tem que zerar.
- Simulação: quem não faz nada perde; quem só segura quase sempre perde; quem acerta o tempo ganha em ~18 s.

## Desculpa do Tonhão
- Na oficina, com cliente em cena (Beto, Gumercindo, Nelsinho, Genivaldo, Firmino). Tocou na opção, o Tonhão FALA (balão + voz). Olho da desconfiança se aperta; gotas de suor pra enxugar. As opções não mostram mais "absurda" nem "já usou".

## Churrasquinho
- Um dedo segura o espeto, o outro vira; no ponto, arrasta pro prato. Fiado de frente, com as patas na beirada da churrasqueira; espeto queimado vira lanche dele.

## Bico no bar
- Dinâmica do Fiado Só Amanhã, deitada e sem upgrades. Preços menores porque agora há pedido duplo e caixinha (hipótese, medir jogando). O fiado anotado no turno ainda não entra na caderneta da história (pendência).

# Terceira leva (23/12, 19h)
## Bico no bar
- Braço de verdade do Osvaldo (desenho do Fiado 0.18: 3 poses, gira com a garrafa; pinça; bandeja pra levar o pedido; mão apontando). Acabou o braço "articulado".
- Todo balão de freguês é falado: 14 pessoas, 70 falas novas (bc_*), piada e sotaque de cada um. Uma voz por vez, em fila. Sem gravação, não tem balão. Cada um só pede o que sabe falar (V_PEDE / DUPLA).
## Goleiro e pênalti
- Mesmo cenário vivo (scripts/minigames/campo.gd): fundo sem gente parada, 6 torcedores do bairro animados (torcem, ficam tensos, comemoram, mão na cabeça), 6 em cima do muro, bandeiras, papel picado e o Fiado correndo.
- Goleiros com ~3/4 da altura do gol; na pancada a câmera chega perto da cara do Genivaldo.
- Pênalti: Tonelada provoca, voa no canto, pula, desaba ou tira onda. Bola de verdade girando, com rastro, sombra e rede estufando.
## Correções da revisão independente (23/12, 20h)
- Pinga: a mão começa na mira do copinho (x0 0.44). Pinça não fecha só de encostar (0,7 s).
- Vozes do balcão: ordem fiado > pedido > comentário, sem cortar ninguém; pedido já servido não é falado. No robô, 9% dos fregueses ficavam sem falar; agora 3,7% (o robô serve antes da fala).
- Balão estreito quando tem vizinho. Pênalti: soltar o dedo dentro do gol manda a bola ali; a isolada some no alto. Goleiro: dedo certo durante o zoom, nariz no ponto da defesa.

# Quarta leva (23/12, 20h)
## Caminho de casa
- Carros que passam refeitos no mesmo ângulo e tamanho do carro parado (100x160 px do cenário): Gol bege, Kombi, Fusca. Um por vez, sem atravessar o outro. Só bate quando encosta.
- Os trigêmeos do Tonhão em 3 pontos da calçada: zoam, chutam a bola (círculo vermelho mostra onde cai), comemoram. Bolada empurra o Genivaldo; desvio dá OLÉ. Falas gravadas (cg1-4, cm00-11).
## Esconde do sargento (pensao.gd refeito)
- Bar sem estranhos pintados; Osvaldo, Firmino, Gumercindo e Genivaldo animados fazem a distração com a própria voz. Sargento novo (andar, virar de costas, revistar, apontar) com voz.
- Adilson fica escondido de verdade: embaixo da mesa, atrás do balcão, atrás dos engradados, no banheiro. Corre pelas costas do sargento. Um toque só (antes segurar e soltar).
- Errou a hora: ele revista, desconfia e volta a tentar; 3 desconfianças perde.
## Búzios (buzios.gd refeito)
- Visão do Adilson sentado: sala da Dona Zuleide, ela animada do outro lado (joga, fala, comemora, lamenta), peneira, conchas com cor e nota própria, mãos do Adilson.
## Correções da revisão independente (23/12, 20h45)
- Caminho: o toque valia em dobro no celular (corrigido, força 1.7 por toque); o carro para no para-choque e o Genivaldo cai pro lado da sarjeta; fim limpo.
- Sargento: estouros acima dos balões, botão nunca cobre a zona, Adilson mais escondido nos engradados. Búzios: balão sai da boca dela.
