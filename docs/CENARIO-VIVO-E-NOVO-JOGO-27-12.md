# Cenário vivo, dança nova, jogar de novo e sorteios (27/12/2026)

Pedidos do dono em 26/12 à noite (print do tijolo do Vardeci + arquivo `pedidos-do-dono/2026-12-26_ideias_gamedev_juan.md`).

## REGRA NOVA (vale pra todo minigame e toda cena daqui pra frente)
**Nada nasce com cara de foto.** Quem fala mexe a boca e gesticula; quem está no fundo respira, reage e às vezes passa; pano, rede, luz e bicho se mexem.
Como fazer: `Vivo.fundo()` no lugar do desenho parado (zonas em `scripts/minigames/vivo.gd`, dicionário `Z`), `Vivo.gente()`, `passante()`, `fiado()`, `mosca()`, `fumaca()`, `poeira()`. Cena de diálogo usa `_fundo_cena` (já aplica) ou `_fundo_vivo`.

## Cenário vivo (feito)
- Tijolo e conversa da obra: Vardeci na rede balançando, falando, rindo e se assustando (`vardeci_rede.gd`), rádio tocando, pássaros, Fiado passando.
- Também: massa, bingo, sinuca, truco, balcão, moeda, chorar a carta, pensão, pneu, lupa, brasa, fuga, cobrador e grau (vizinhos na calçada), e todas as imagens de cena da semana.
- 36 falas novas do Vardeci, na voz aprovada e no jeito 2: tijolo (`tj_*`), janela da massa (`ma_jan*`) e desculpas `desc8` a `desc15`. Temas vistos em vídeos virais de pedreiro; o texto é original.

## Dança do flashback (refeita)
- Pista com povo, DJ e globo; 7 dançarinos com poses próprias; 16 ícones de pixel art do jogo.
- Quatro gestos, apresentados um de cada vez: tocar, segurar, deslizar pro lado (giro) e os dois dedos juntos (palma).

## Jogar de novo e final secreto (`scripts/semana/caramelo.gd`)
- Zerou a semana: "Jogar de novo" guarda título e conquistas; dinheiro, níveis e história recomeçam. No menu, "Novo jogo" pergunta: com meu título ou do zero. A fama que veio de antes não conta pro final LENDA DO BAIRRO.
- Pista plantada já na primeira semana: uma frase por dia ao falar com o Fiado na rua (chave na coleira, Beto tirando o boné, "pago" no caderno do Cícero...).
- Só jogando de novo: o Fiado mostra uma prova por dia (5). Com 4, aparece uma opção a mais na Noite da Lata, em posição sorteada e sem destaque.
- Final **O DONO DO BAIRRO**: o caramelo nunca roubou espetinho, cobrava aluguel. Cartão próprio "EU DESCOBRI O FINAL SECRETO DO BOTECO SIMULATOR", sem entregar qual é.
- Salvo fora do save: `user://boteco_meta.json`. Não existe na demo.
- Ver sem jogar a semana: `?cena=ngprova`, `?cena=ngnoite`, `?cena=ngshare`.

## Sorteios
- **Truco:** a cada partida sorteia o jeito do adversário (blefador, medroso, invocado, sono), que só dá pra desconfiar pela frase de abertura; e um palpiteiro na mesa, que pode ser amigo, enrolado ou sacana. Regras e valores do truco não mudaram.
- **Fofoca:** a verdade é sorteada por semana (65%; lendárias 80%). Quem conta deixa um sinal narrado, certo em 85% das vezes. Save em andamento: fofoca já guardada mantém a verdade antiga. Resultado na Bira FM tem 3 versões de cada.

## Valores que são hipótese
4 de 5 provas; 65/80/85%; chance do palpite 45% por mão; honestidade do palpiteiro 92/55/15%.

## Pendências
- Dono jogar no Android (só foi testado em emulação) e ouvir as falas (tom medido e texto conferido por transcrição; ninguém ouviu).
- Piadas da torcida no goleiro bêbado não aparecem na tela.
- Camadas da Steam: `steam/ENTREGAS.md` vazio.

## Revisão independente (27/12) e o que foi corrigido
- A dança já começava perdida se a música dela tocava no bar ou com o Rubão: agora reinicia a faixa.
- Quem zerou antes desta versão perdia título no "Jogar de novo": agora o save antigo também vale. Conquistas somam, nunca somem.
- Beto e Tonhão trocados na torcida (truco, dança, sinuca).
- Martelar a tela ganhava o baile: 10 toques à toa são de graça, depois descontam; soltar cedo não conta o passo.
- Aviso de passo novo não briga mais com o "MODO". Cartas velhas na mão nova do truco. Cícero e Dirceu vêm até o Fiado e voltam pro lugar.
- Pendência: desempenho em celular fraco só o aparelho real responde.
