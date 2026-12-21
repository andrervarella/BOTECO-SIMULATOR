# Análise profunda do Boteco Simulator — 21/12/2026

Feita pelo Claude a pedido do André: lacunas de história, de humor, de fluidez e propostas de jogo mais dinâmico **dentro do que já existe**. Tudo aqui é **proposta**; nada foi mudado no jogo por esta análise. Base: docs do repositório + código da branch `prototype/vertical-slice` (story.gd, semana/*.gd).

---

## 1. Diagnóstico em uma frase
O jogo tem conteúdo de sobra e personagens ótimos, mas **joga como um cardápio**: você anda até alguém, abre um menu, escolhe uma opção e lê um cartão de desfecho. O humor está nos textos; falta o humor **acontecer na tela**, e falta um fio que puxe o jogador até um grande final.

## 2. Problemas de fluidez (o que trava o divertimento)

| # | Problema | Onde aparece | Por que atrapalha |
|---|---|---|---|
| F1 | **Tudo aberto no segundo dia.** Na manhã de terça a rua já tem ~18 personagens interativos, latinhas, ferro-velho, praça, vendinha, Casa das Primas (quinta), Expedito, Prefeito, Padre, Zuleide, Lourival, Uélinton, Tico, Cícero, Dirceu... | `semana.gd` `layout()` | Contraria a regra do próprio André ("nunca tudo de uma vez"). Com só 3 ações, o jogador não sabe por onde começar e nenhum personagem ganha destaque. |
| F2 | **Parede de narração no começo de cada turno.** A abertura empilha capítulo do Adilson, aviso do despejo, Plantão do Expedito, bico do dia, evento do Bira, lembrete do Beto, tutorial, chato do dia, SEXTOU... | `semana.gd` `_abertura()` | O jogador toca "próximo" várias vezes antes de jogar. Quebra o ritmo justamente na hora de começar. |
| F3 | **Ação = menu.** 54 ações na semana, quase todas resolvidas por escolha em lista + cartão. Os minigames (45 chamadas) aparecem, mas a maior parte do tempo é leitura. | `_menu()` em semana, momentos, tiozada | Fica parecido com livro-jogo. Falta mão na massa entre uma conversa e outra. |
| F4 | **Tarde do Tonhão é fina.** O turno dele é basicamente "cliente do dia" + Del Rey do Adilson. | `layout()` oficina | O mecânico, que deveria ser o mais pastelão (prazo impossível, gambiarra, desculpa), tem o turno mais vazio. |
| F5 | **Rua sem vida própria.** Personagens ficam parados esperando o toque; o bairro não "acontece" sozinho enquanto você anda (exceto carro do ovo e Jurandir). | mapa da rua | Andar de um ponto a outro é tempo morto. |

## 3. Lacunas de história

| # | Lacuna | Situação hoje | Proposta |
|---|---|---|---|
| H1 | **Por que o Beto quer o bar?** | Ele "comprou a dívida do aluguel". Não há motivo pessoal nem cena de confronto. | Dar um rancor cômico: o Osvaldo deve ao Beto uma aposta de truco de 1998 (perdeu e nunca pagou "porque a carta tava marcada"). Revelar em pedaços (Firmino sabe, Zé Maria insinua, Expedito publica). Payoff no domingo. |
| H2 | **O domingo não tem clímax jogável.** | A lata é contada em narração (`_vaquinha_final`) e o final sai por pontuação. | **"A Noite da Lata"** (ver P5): cena de confronto com o Beto, com os três presentes, jogável. |
| H3 | **A família do Tonhão não existe no jogo.** | O documento de personagens diz "casado, cinco filhos". No código não há esposa nem filhos. | É ouro de humor: a esposa liga no meio do conserto ("Tonhão, cadê a mistura?"), um filho aparece na oficina pedindo dinheiro pra excursão, os cinco jantam no bar fiado. Dá ao Tonhão um motivo pra querer grana além da oficina. |
| H4 | **A ex-mulher do Adilson nunca aparece.** | "Divorciado" só como piada de fala. | Uma presença em off: ela manda áudio no grupo do bairro, aparece no velório, ou é a dona da pensão... Ligada ao arco da Sandra (ciúme cômico). |
| H5 | **A bicicleta emprestada não tem dono.** | O próprio jogo pergunta "essa bicicleta é roubada de quem?" e não responde. | Payoff no sábado: o dono aparece (o Uélinton? o Padre?) e cobra a bicicleta com juros. Setup já existe; falta o retorno. |
| H6 | **O Osvaldo só quer não perder o bar.** | Falta um sonho pessoal. | Um desejo próprio e engraçado (ex.: pendurar na parede a foto do time de 1982 que ele perdeu num truco; ou se aposentar e passar o bar pro Fiado). Vira o objetivo pessoal dele, como o Del Rey é o do Adilson. |
| H7 | **Os finais não fecham o Adilson.** | Final escolhido por pontuação (Lenda, Central de Notícias, etc.); Del Rey e Sandra não aparecem no texto final. | Final em duas partes: (1) o resultado do bar no confronto; (2) um epílogo por protagonista (Del Rey/Sandra, família do Tonhão, sonho do Osvaldo). |
| H8 | **O diferencial (trocar de protagonista e sentir a consequência) aparece pouco.** | Funciona com o Del Rey (Adilson cobra, Tonhão decide) e a amizade. | Formalizar o **Dominó do Dia** (P1): toda manhã uma escolha do Adilson vira problema do Tonhão à tarde e confusão do Osvaldo à noite. |

Inconsistência pequena: `PLANO-MOMENTOS-E-PERSONAGENS-19-12.md` diz que a guerra do disjuntor é sábado; o código e a Trilha fazem na quarta à noite. Corrigir o documento.

## 4. Lacunas de humor
- **Piada contada, não vista.** Quase tudo engraçado chega por texto em cartão. Os melhores momentos (carro do ovo, falta de luz no truco, Genivaldo defendendo com a cara) são justamente os que **acontecem na tela**. Proposta: cada turno ter pelo menos 1 gag visual na cena (o Fiado roubando o espeto na frente do jogador, o Del Rey soltando fumaça no meio da rua, o Firmino dormindo no balcão).
- **Pouca piada que volta (running gag).** O sistema de lembrança (`ECO`) é ótimo, mas só conecta missões. Criar 4–5 piadas recorrentes que crescem a semana inteira e explodem no domingo:
  1. O defeito diário do Del Rey (já existe) → no domingo ele funciona perfeito **na única hora em que não devia** (ou quebra na frente da Sandra).
  2. O Fiado (cachorro) rouba algo diferente por dia → no domingo aparece com a lata do bar na boca.
  3. A desculpa do Tonhão fica mais absurda a cada dia → o cliente acredita na mais absurda.
  4. O Genivaldo pendura "só mais uma" → no domingo a conta dele salva (ou afunda) a lata.
  5. O Zé Maria arma uma cilada por dia → no domingo ele cai na própria cilada.
- **Mete o louco** ainda falta nas conversas antigas (pendência conhecida). É a ferramenta de humor mais forte do jogo: priorizar o primeiro dia e os clientes da oficina.

## 5. Propostas de jogo mais dinâmico (em ordem de prioridade)

### P1. Dominó do Dia (história + diferencial) — médio
Cada dia tem **uma cadeia de 3 batidas** que passa pelos três protagonistas:
- **Manhã (Adilson)** toma uma decisão rápida (ex.: espalha que o Nelsinho ganhou no bicho).
- **Tarde (Tonhão)** recebe a consequência na oficina (o Nelsinho chega querendo trocar o motor "que agora ele pode pagar").
- **Noite (Osvaldo)** a confusão estoura no bar (o Nelsinho pendura rodada pra todo mundo; quem paga?).
A escolha de manhã muda a tarde e a noite. Reaproveita fofocas, clientes e chatos que já existem. É o que o resumo promete como diferencial e hoje aparece pouco.

### P2. Oficina do Tonhão = "Pit stop + Gerador de Desculpas" — médio
Tonhão ganha um loop próprio, curto e engraçado:
1. O carro chega com o defeito (minigame de conserto que já existe, agora com as camadas de impacto).
2. Se não der tempo, o Tonhão **monta uma desculpa com 3 cartas**: *culpado* (a peça / o fornecedor / o santo) + *motivo* (veio de São Paulo / caiu no rio / o Fiado comeu) + *prazo* (amanhã cedo / depois do jogo / quando chover). O cliente acredita conforme a Lábia e o absurdo; desculpa repetida o cliente lembra e cobra.
3. A esposa liga no meio (H3): atender ou não.
Resolve F4 e vira uma máquina de piada que gera combinações novas sozinha.

### P3. Bairro que acontece sozinho + rolê de bicicleta — médio
- Enquanto o jogador anda, **acontecimentos curtos na tela** (5–10 s, sem menu): o Fiado corre atrás do Uélinton, o carro do ovo passa, o Firmino cai da cadeira, o Jurandir corre pra pegar a latinha antes de você (corrida de verdade até a latinha).
- A Monark vira **movimento com graça**: mais rápida, pula buraco, o Fiado persegue, a buzina assusta o Dirceu. Andar deixa de ser tempo morto (F5).

### P4. Abertura gradual + uma novidade por dia — pequeno
- **Terça:** só os personagens da história principal (Nelsinho, Tonhão, Osvaldo, Firmino, Genivaldo, Beto, Bira) + latinhas.
- **Quarta:** Padre e Zuleide (com o disjuntor). **Quinta:** Uélinton, Zizico, Casa das Primas. **Sexta:** Lourival e o time. **Sábado:** Prefeito, Tiozada.
- Cada dia anuncia **uma** novidade com um toque visual (não texto).
- Cortar a parede de narração (F2): no máximo **1 narração + 1 aviso curto** por abertura de turno; o resto vira "!" no mapa ou fala do personagem quando você chega perto.

### P5. A Noite da Lata (clímax jogável de domingo) — médio
- O Beto entra no bar com o letreiro "BETO CELULARES" debaixo do braço. Os três estão lá.
- Se a lata bateu a meta: o Beto conta, faz cena, e o rancor de 1998 (H1) aparece → **o Beto desafia o Osvaldo pra um truco valendo o perdão da aposta antiga** (minigame de truco que já existe, com os gritos do Fiado Só Amanhã).
- Se faltou: **última chance**: o Beto aceita uma aposta (truco, sinuca ou queda de braço com o Tonhão) valendo a diferença. Perder = Beto Celulares, ganhar = bar salvo no grito.
- Depois, os epílogos por protagonista (H7). O final por pontuação continua existindo, como "título" de quem você virou.

### P6. Bar do Osvaldo com pico de movimento — pequeno/médio
Na noite do Osvaldo, um **"rush" de 30–40 s** (bar enche no intervalo do futebol): balcão rápido com os mesmos fregueses do bairro, o chato do dia atrapalhando no meio. Reaproveita o minigame de balcão; dá ao turno da noite um momento de ação garantido.

## 6. Ordem sugerida
1. **P4** (pequeno, melhora a primeira impressão na hora).
2. **P2** (dá alma ao Tonhão; máquina de piada).
3. **P1** (o diferencial do jogo).
4. **P5 + H1 + H7** (clímax e fechamento).
5. **P3 e P6** (vida e ação no meio).
6. Running gags (seção 4) entram aos poucos junto com cada etapa.

## 7. O que NÃO mexer
- Vozes aprovadas, personagens e artes canônicas, trilha do bairro, capítulos do Adilson e tudo que já foi aprovado: as propostas **reaproveitam** isso.
- Escala do jogo: nada aqui pede mapa novo; tudo cabe na rua, oficina e bar.

## 8. Pontos para o André decidir
- Aprova a ordem acima ou quer outra prioridade?
- O rancor do Beto (aposta de 1998) e o sonho do Osvaldo: aprova a ideia ou prefere outro motivo?
- Família do Tonhão: quantos filhos aparecem de verdade (sugestão: 2 com fala, 3 citados) e o nome da esposa?
