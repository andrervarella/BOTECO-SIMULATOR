# Gameplay para o reel da AV Games (26/12/2026)

Gravado direto do Boteco Simulator (Godot 4.4.1, branch `prototype/vertical-slice`, commit e5986c8). 1280x720, 30 fps, H.264 + AAC 48 kHz. Áudio: vozes e efeitos do jogo, **sem música**.
Os textos abaixo são exatamente o que se ouve. O tempo é o segundo do clipe em que a fala começa. "Só escrito" aparece na tela, mas não tem voz.

| Arquivo | Duração | O que acontece |
|---|---|---|
| `penalti_bebado.mp4` | 8,4 s | Genivaldo reclama, defende com a cara e a torcida comemora |
| `penalti_bebado_gol.mp4` (extra) | 9,0 s | Defende com a cara, leva o gol seguinte e cai; torcida com a mão na cabeça |
| `esconder_pensao.mp4` | 10,3 s | Adilson vira santo no altar, o sargento encosta, o Firmino grita truco e o sargento vira de costas |
| `pedreiro.mp4` | 8,6 s | Um tijolo no prumo e um que despenca, com o Vardeci na rede |
| `truco.mp4` | 10,0 s | Adilson pede truco, Firmino pede seis, Adilson paga e joga o zap |
| `mecanico.mp4` | 9,6 s | Tonhão força o motor do Del Rey, KABUM, tapa os furos e remenda |
| `mecanico_desculpa.mp4` (extra) | 9,1 s | O freguês cobra o carro e o Tonhão enrola |
| `carro_do_ovo.mp4` | 14,0 s | O carro do ovo cobra o Nelsinho no megafone |
| `mete_o_louco.mp4` | 11,4 s | Escolha METE O LOUCO com o Naldo, o Fiado uiva e sai o cartão do desfecho |
| `caramelo_espetinho.mp4` | 9,4 s | O Fiado rouba o espetinho, se esconde no isopor e foge; o Cícero procura |

## Falas

**penalti_bebado.mp4**
- 0,0 s, Genivaldo: "Goleiro, eu. Eu só vim buscar uma gelada, daí."
- 5,5 s, Genivaldo: "Peguei. Peguei com o nariz, daí."

**penalti_bebado_gol.mp4**
- 1,7 s, Genivaldo: "Peguei. Peguei com o nariz, daí."
- 6,2 s, Genivaldo: "Essa eu deixei. A bola tava com pressa."

**esconder_pensao.mp4**
- 0,2 s, Adilson: "Eu sou um santo. Eu sou um santo."
- 2,7 s, Sargento Moreira: "Bar arrumadinho. Tudo no lugar."
- 5,7 s, Firmino: "TRUCO, marreco! Corre não, sô!"
- 8,2 s, Sargento Moreira: "Hã? Que gritaria é essa aí?"

**pedreiro.mp4**
- 0,8 s, Vardeci: "Mestre de obra! Nóis vai te pagá... semana que vem."
- 5,5 s, Vardeci: "Caiu! Os tijolo pediu as conta!"

**truco.mp4**
- 0,2 s, Adilson: "TRUCO, ladrão! Desce!"
- 2,2 s, Firmino: "SEIS, seu reboque de igreja velha!"
- 4,9 s, Adilson: "Pode descer, uai! Eu pago pra ver!"
- 7,5 s, Adilson: "Olha o zap! Chora, véio!"

**mecanico.mp4**
- 1,0 s, Tonhão: "Vixe Maria. Corre que vai estourar."
- 4,0 s, Tonhão: "Tapa os furo, véi. Com as duas mão."
- 6,8 s, Tonhão: "Tava nos plano. Tudo calculado."

**mecanico_desculpa.mp4**
- 0,0 s, Beto: "Tonhão, cadê o meu carro?"
- 2,2 s, Tonhão: "Ô, então... sobre o seu carro..."
- 6,2 s, Tonhão: "Foi culpa do horóscopo."
- Só escrito, Beto: "Aham. E aí?"

**carro_do_ovo.mp4**
- 0,4 s, Carro do Ovo (no megafone): "Atenção, bairro! Recado do Bar do Osvaldo: o Nelsinho Caô tá devendo desde a Copa! Paga o homem, Nelsinho! Quem deve no fiado não come ovo! E olha o ovo: trinta por dez real!"

**mete_o_louco.mp4**
- Só escrito, Naldo: "Tô bem, uai. Só choro em dó menor."
- Só escrito, opção escolhida: "METE O LOUCO! Tomar o microfone e cantar por cima dele"
- 2,3 s, Naldo: "A próxima vai pro rapaz que não nasceu pra isso."
- Só escrito, cartão: "Vaiado pelo Fiado. O Fiado uivou mais afinado que você. O Naldo quer contratar o Fiado."

**caramelo_espetinho.mp4**
- 5,5 s, Cícero: "Eita, chama! Cadê o espetinho que tava aqui, papai?!"

## O que foi ajustado só na gravação (o jogo não mudou)
- Palavras automáticas ("TUM!", "BOING!") desligadas, porque caíam em cima do texto dos balões.
- Música zerada e volume geral um pouco mais baixo, pra não estourar.
- Jogadas preparadas (cartas do truco, altura do muro, temperatura do motor) pra caber numa jogada curta.
- No carro do ovo, 0,8 s de respiro antes da fala.
- No mete o louco, o aviso "O bairro te batizou" não aparece (ficava cortado atrás do cartão).

`gravacao/` guarda o roteiro usado (`grava.gd.txt`, `rec.sh`), pra regravar depois. Ele roda numa cópia do jogo, fora deste repositório.
