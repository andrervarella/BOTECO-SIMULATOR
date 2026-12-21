# Aprendizados de game dev — recomendações para todos os jogos

> Skill de aprendizagem criada em 20/12/2026 a partir da análise de 40 vídeos do @devaiana.games (Instagram), filtrada para o nosso jeito de fazer jogo: 2D, celular primeiro, PixelLab/ChatGPT para arte, Claude/Codex no código.
> **Como usar:** toda conversa que for trabalhar neste jogo lê este arquivo antes, aplica o que couber na etapa atual e registra o que aplicou (ou por que não aplicou) no arquivo de decisões do jogo. Não aplicar tudo de uma vez: um item por entrega, testado.
> Ficou de fora de propósito: 3D, Unreal, Blender, iluminação 3D, IK de pé, grama/vegetação.

---

## 1. Sensação de jogo (game feel) — vale para todos

1. **Toque guardado (input buffer).** Se o jogador aperta um pouco antes da animação acabar, o jogo guarda o comando por ~100–150 ms e executa na hora certa. Sem isso o jogo parece "duro".
   - Luta/ação: golpe seguinte, pulo, esquiva.
   - Gestão (Fiado): toque na estação, no freguês e no "AGORA!" da briga.
2. **Nada muda de uma vez (Lerp).** Valores se aproximam aos poucos: botão cresce ao tocar, dinheiro sobe contando, barra enche deslizando, câmera segue suave.
3. **As 7 camadas do golpe/acerto:**
   1. resposta no mesmo quadro do toque;
   2. faísca/brilho no ponto de impacto (variando um pouco a cada vez);
   3. alvo pisca branco, treme e é empurrado (knockback);
   4. tela treme de leve e pausa curta no impacto (hit stop, 40–80 ms);
   5. marca no chão/cenário (sem sangue nos nossos jogos: poeira, cacos, marca);
   6. som em camadas e **nunca igual duas vezes** (2–3 versões + tom sorteado ±5–10%);
   7. o último golpe/acerto da luta é o maior de todos (mais tremor, mais pausa, som mais grave).
4. **Acertou? O jogo comemora.** Tremor + pausa + som grave quando o jogador faz a jogada boa.

## 2. Design

1. **Core loop primeiro.** O ciclo de 5 segundos (ex.: servir → receber; bater → esquivar) tem que ser gostoso sozinho, antes de qualquer conteúdo extra. Testar o loop antes de tudo.
2. **Dificuldade em escada, não em ladeira:** ensina → aperta → **respiro** → novidade. Não esquecer o respiro (uma fase/noite mais leve depois de um pico).
3. **Tutorial sem texto sempre que der** (primeira fase do Mario): o cenário e a situação ensinam. Texto só quando não houver outro jeito, e curto.
4. **Risco × recompensa:** toda escolha boa custa algo (tempo, dinheiro, chance de dar errado). Poder sem custo vira chato em 2 minutos.
5. **Ajuda honesta depois de perder.** Depois de 3 derrotas/noites ruins seguidas, a próxima vem um pouco mais leve (fregueses mais pacientes, inimigo mais lento). Nunca usar isso para empurrar compra.
6. **Plataforma/ação:** pulo com tolerância depois de sair da borda (coyote time, ~0,1 s) e pulo guardado antes de pousar (jump buffer).
7. **Movimento em 8 direções:** normalizar o vetor (senão anda ~41% mais rápido na diagonal). Godot: `Input.get_vector()` já resolve.
8. **Interface só com o necessário.** Elemento demais deixa o jogo confuso; cada informação na tela precisa justificar o lugar.
9. **Diferencial em uma frase:** ou a ideia é inusitada (tema que ninguém juntou) ou a execução é muito bem polida. Não precisa inventar mecânica nova: misturar duas conhecidas.

## 3. Pixel art e coesão visual

1. **Regra anti-borrão:** tudo montado em 1:1 (1 pixel do desenho = 1 pixel do arquivo), ampliado só por número inteiro (2x, 3x, 4x) e com filtro *nearest*. Nunca escalar sprite por número quebrado.
   - Godot: Texture Filter = Nearest; stretch mode com escala inteira.
   - Web/canvas: `imageSmoothingEnabled = false` e tamanhos inteiros.
2. **Sem "mixel":** todos os sprites da mesma tela com o mesmo tamanho de pixel. Cuidado ao misturar arte do ChatGPT com sprites do PixelLab: ajustar para a mesma densidade antes de usar.
3. **Coesão:** personagem, cenário e itens têm que parecer do mesmo jogo (mesma paleta, mesmo contorno, mesma luz). Jogo "com cara de barato" quase sempre é falta de coesão, não de código. Manter uma ficha de estilo por jogo e gerar tudo a partir dela.
4. **Sprite vivo barato (bounce):** cabeça desce primeiro, corpo segue 1 quadro depois, cabelo/orelha/acessório por último; mover só 1–2 pixels. Serve para personagem parado (idle) e fregueses.
5. **Paralaxe:** fundo em 3 camadas (céu, meio, frente) dá profundidade barata.

## 4. Trabalhar com IA (método)

1. **Teste de regressão por bug.** Cada bug corrigido ganha um teste automático que impede ele de voltar, com uma linha anotando a causa e a solução. Rodar todos antes de cada entrega.
2. **A IA não joga.** Ela não sente tédio nem frustração. Robôs de teste servem para balanceamento e para achar travamento; se está gostoso, quem decide é o André jogando no Android.
3. **IA como professor e estagiário:** explica, prototipa, faz a parte chata. Arquitetura e critério continuam sendo revisados (quem constrói não revisa).
4. **Contexto organizado:** pastas separadas (sprites, sons, docs) e arquivo de decisões sempre atualizado, para nenhuma conversa "esquecer" como as peças se ligam.
5. **Arte com IA em jogo comercial é risco:** consistência é difícil e a comunidade da Steam rejeita jogo "com cara de IA". Por isso: coesão (seção 3), ficha de estilo e revisão humana de toda arte.
6. **Bom uso de IA:** validar ideia, funções isoladas, balanceamento com robôs simulando partidas, tradução, conquistas da Steam.

## 5. Vender

1. **Não lançar "quando ficar pronto".** Abrir a página na Steam meses antes e juntar lista de desejos (referência citada: 7–12 mil para aparecer bem no lançamento). Taxa da Steam: US$ 100 por jogo. Precisa de artes da página (capa, cápsulas, logo, screenshots, trailer).
2. Trailers e vídeos curtos existem para levar gente para essa página.

## 6. Foco (o conselho que ele mais repete)

- **Jogo pequeno e terminado vence o jogo dos sonhos.** Muitos projetos abertos ao mesmo tempo é o que mais mata jogo indie.
- Recomendação para o estúdio: escolher **um** jogo para levar até a página da Steam antes de abrir frentes novas. Em 20/12/2026 o candidato mais próximo era o *Fiado Só Amanhã* (escopo curto, loop pronto).

## 7. Ferramentas citadas

- Gratuitas: **Godot**, **itch.io** (arte, música e efeitos grátis), **Krita** (desenho), **LibreSprite** (pixel art grátis), **Obsidian** (contexto do projeto), canal **Game Maker's Toolkit** (game design), **game jams** (treinar terminar jogo).
- Pagas/baratas: **Aseprite** (pixel art), **fal.ai + Nano Banana Pro** (sprites coesos com fundo transparente), repositório **Claude Code Game Studio** (agentes que rodam o jogo, gravam e conferem a gravação).

---

## 8. Segunda leva (mais 20 vídeos analisados em 20/12/2026)

### 8.1 Momentos de recompensa (o que faz o jogador sentir que ganhou)
1. **Level up em 5 passos:** bolinhas de XP voam até a barra → barra cheia segura um instante e brilha → rajada de luz/onda no chão → "LEVEL UP" grande com confete → atributos novos sobem contando um por um. Nunca só trocar o número.
2. **Revelação (baú, carta, item, manha, prêmio):** tremer cada vez mais rápido → subir como quem toma fôlego → abrir com pausa curta e tremida → brilho lento → anel de luz → estrelas grandes → faíscas que ficam no ar. Som: ronco grave + whoosh + boom.
3. **Raridade se vê, não se lê:** item comum cai cinza; quanto mais raro, mais forte a coluna de luz (cor por raridade), o anel em volta e o nome batendo na tela. Uma tabela de raridade escala tudo junto.
4. **A recompensa viaja até onde fica guardada:** dinheiro voa até o caixa, item voa até a mochila. O jogador vê o ganho chegar.
5. **Aviso antes da recompensa:** brilho/pontinhos dourados avisam que ali tem algo bom antes do jogador agir.

### 8.2 Impacto (completa a seção 1)
1. **Os 5 do acerto:** pisca branco poucos quadros, partículas na direção do golpe, som cravado no quadro exato, empurrão no alvo e recuo leve em quem bate, tremida com congelamento de poucos quadros. Sem o empurrão e o congelamento o golpe "bate como balão".
2. **Antecipação:** algo avisa antes do golpe chegar (rachadura correndo no chão, brilho, carga).
3. **Número de dano** flutuando e **atordoamento** visível no alvo.
4. **Crítico muda a forma, não só o número:** o golpe crítico tem um efeito diferente (no exemplo, o chão inteiro entra em erupção).
5. **O objeto atingido reage** (deforma, balança), não só quem bate.
6. **Texto de onomatopeia** ("POW!", "TUM!", "CRAU!") saltando no impacto. **Combina muito com o humor pastelão** do Boteco/Fiado.
7. **Ação repetida (minerar, cortar, virar espeto):** o dano aparece aos poucos (rachadura que cresce), lascas e poeira, som seco + estalo, tremida, e o final quebra e solta a recompensa voando.

### 8.3 Chefes: a entrada vale tanto quanto a luta
Sete passos: trancar a saída da arena → arena vazia com ronco grave (espera) → revelar o chefe devagar, dos pés ao rosto → nome enorme na tela → barra de vida enchendo do zero ao máximo → tambores graves e lentos, câmera baixa, cada passo treme o chão → rugido, explosão e o cenário reage.

### 8.4 Efeitos baratos e leves
1. **Fogo procedural (Doom do PlayStation):** grade de números de "calor" + paleta de cores; a linha de baixo é o combustível; cada célula copia a de baixo, perde 0–2 e desliza para o lado. Cerca de 3 linhas de lógica, leve no celular. Muda a paleta = outro fogo; muda a perda = vela. Serve para carvão da chapa, vela, incêndio, fogo cyberpunk.
2. **Luz 2D viva (vaga-lume, lâmpada, neon):** sprite simples + luz pontual + movimento sorteado dentro de um raio + brilho que sobe e desce. Cada um começa num ponto diferente do ciclo para não piscarem juntos.
3. **Banco de efeitos de pixel art grátis no navegador:** o vídeo mostra um catálogo de 244 efeitos (fogo, raio, explosão) feitos em código, com troca de cor e exportação em sprite sheet, sem chave de API. O nome da ferramenta não foi dito no vídeo: procurar antes de desenhar efeito do zero. Efeito de personagem precisa ser adaptado ao nosso sprite.

### 8.5 Interação e bugs clássicos
1. **Zona de interação:** área invisível em volta do objeto (entrou, aparece o botão) + checagem de para onde o personagem olha. Quando o botão some na hora errada, o problema está numa das duas. Útil no Boteco Simulator e em qualquer jogo com "interagir".
2. **Barra nunca passa do limite:** vida, paciência, bebedeira, resenha, gasolina etc. sempre presas entre 0 e o máximo antes de desenhar e antes de checar fim de jogo (o bug clássico do "-20 de vida").

### 8.6 Método com IA (completa a seção 4)
1. **Nada de "cria um jogo".** Passo a passo: base mínima jogável → um sistema por vez → revisar cada minijogo/sistema num pedido próprio → jogar e anotar bugs → corrigir.
2. **Quando a IA diz "pronto", quem decide é quem olha.** Toda entrega com captura/vídeo conferido antes de dizer que está pronto (no exemplo, a IA jurou que estava certo e o personagem estava retorcido).
3. **A IA não ouve.** Som e música escolhidos pela IA são chute: toda trilha, efeito e voz passa pelo ouvido do André antes de ficar no jogo.
4. **Desempenho se mede no celular.** Cenário bonito demais pode derrubar o jogo para 18 quadros por segundo. Medir FPS no Android a cada marco.
5. **Ferramenta de teste dentro do jogo:** modo de teste/editor (atalho escondido) para pular para a fase/noite X, mudar dinheiro, soltar um evento. Acelera teste e conserto.
6. **Stack que funciona para jogo web rápido:** Vite + TypeScript + Phaser (usada no exemplo do clone de Among Us feito em 1h30 com dois pedidos e muito teste).

### 8.7 Cutscene e trailer
- **Storyboard antes de animar:** desenhar cada tomada e escolher o movimento de câmera antes de produzir (recuo, dolly zoom, câmera alta, lança/aproximação rápida). O estúdio do exemplo planeja todo filme assim.

### 8.8 Para estudar ou remixar
- **PixelPlays:** 5 minijogos de pixel em JavaScript puro (canvas 360×280), código MIT no GitHub. A música tem licença separada e não pode ser usada. O nome do repositório foi dito no vídeo como `amirmushichge/pixel-plays`: conferir no GitHub antes de usar.

---

## Checklist rápido para cada entrega

- [ ] O toque é guardado e responde no mesmo quadro?
- [ ] Os números/barras/botões mudam suave?
- [ ] O acerto tem as camadas de impacto e som que não se repete?
- [ ] A dificuldade desta parte tem respiro?
- [ ] Dá pra entender sem ler texto?
- [ ] Todos os sprites desta tela têm o mesmo tamanho de pixel e escala inteira?
- [ ] O bug corrigido ganhou teste de regressão?
- [ ] Ganhar alguma coisa tem momento de recompensa (voa, brilha, conta)?
- [ ] Nenhuma barra passa de 0 ou do máximo?
- [ ] Som novo foi ouvido pelo André?
- [ ] FPS conferido no celular?
- [ ] O André jogou no Android?
