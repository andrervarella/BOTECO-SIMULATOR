# A Semana no Bairro (pacote de conteúdo pós-primeiro dia)

Hipóteses de balanceamento do protótipo. Todos os números são testáveis e podem mudar.

## Estrutura
- Depois do primeiro dia (~15–20 min), o botão **Começar a semana** abre 6 dias: terça a domingo.
- Cada dia tem 3 turnos, sempre com ponte narrativa (troca contextual, nunca por relógio):
  manhã do **Adilson** (rua), tarde do **Tonhão** (oficina), noite do **Seu Osvaldo** (bar).
- **3 ações por turno** = 54 ações na semana. Conversa sem escolha é grátis.
- Duração estimada: 54 ações × ~60–90 s ≈ **55–80 min**, mais o primeiro dia ≈ **1h10–1h40**.
- Sexta: "SEXTOU" (balcão, oficina e apostas rendem 1,5×).
- Domingo à noite: final da semana + tela "FIM DA SEMANA" + cartão "EU VIREI".

## Sistemas
| Sistema | Como funciona |
|---|---|
| Amizade Adilson × Tonhão | 0–100 (início 55, piso 10: nunca viram inimigos). Títulos: Cara Feia, Colegas de Fiado, Parceiros de Cerveja, Compadres, Irmãos de Graxa. Sobe com gelada, conserto de graça, honestidade; cai com chantagem, enrolação, fofoca sobre o outro. |
| Del Rey da semana | Em 75% das manhãs o Del Rey amanhece com um defeito cômico. Adilson tenta consertar rápido e barato (DUVIDO!, gelada, desconto de compadre, fofoca, "eu mesmo conserto"). Tonhão, à tarde, decide: enrolar, pedir empréstimo, pedir gelada ou consertar de graça. |
| Fofoca | 18 fofocas (algumas falsas). **Ouvir** com NPCs, na Bira FM ou na fila do pastel; **usar** para cobrar fiado, negociar, desconcentrar na sinuca ou cobrar caro na oficina; **espalhar** na Bira FM (verdade: +25 pontos de fofoca; mentira: vexame, −15 de Moral, +8). Medidor "Rei da Fofoca": Surdo de Boteco → Língua Mais Rápida que a Bira FM (0/20/50/90/140/200). Vícios só como aposta cômica (bicho, tigrinho, rinha de galo só comentada). |
| Apostas | Sinuca (nova, primeiro a 3) e truco (até 4 pontos) valendo R$ 5/10/20/30. Sem dinheiro: pendura no fiado. |
| Oficina | Cliente do dia (Beto, Gumercindo, Nelsinho, Genivaldo ou Firmino): honesto (minigame), enrolar, "junta do cabeçote" (55% cola) ou fofoca. |
| Bar | Balcão (minigame), cobrar fiado (educação, DUVIDO!, ameaça da Bira FM, fofoca, amanhã), chato do dia (moral, resenha, vassoura, taxa de chato), futebol na TV (Unidos da Várzea × Esporte Clube Fiado), política com o **Prefeito Zé Promessa** (fictício; sem partido real). |
| Praça do Coreto | Nova área no fim da rua (x 1800–2500): coreto, barraca de pastel (fofoca da fila, pastel de vento), mesa de truco ao ar livre. |

## Curvas
- Nível geral por personagem (1–10): 0, 60, 150, 260, 400, 560, 750, 980, 1250, 1600 XP.
- Fama de Malandro (jogador, 1–10): 0, 80, 200, 380, 600, 850, 1150, 1500, 1900, 2400.
- Teste automático com escolhas **aleatórias** (sementes 4–8): personagens terminam no nível 4–6 e Fama entre 900 e 1100 ("Mestre da Resenha"). Jogar com intenção deve levar ao nível 7–9 e ao topo da Fama. Isso ainda não foi medido com jogador humano.

## Finais da semana
Cada final tem uma pontuação; vence a maior acima de 1,0; senão sai "Mais um domingo no bairro".
- **Lenda do Bairro**: nível de Fama ÷ 8 (×0,8 se a amizade < 70).
- **Central de Notícias**: pontos de fofoca ÷ 150.
- **Irmãos de Graxa**: amizade ÷ 88.
- **CPF em Recuperação**: fiado do Adilson ÷ 220.
- **Osvaldo Prefeito**: lançou candidatura e Resenha ≥ 4.
- **Mal Falado Oficial**: soma da Moral dos três abaixo de 90.

## Sons de pastelão (PixelLab)
fracasso (trombone), risada (plateia), tumtss, vitoria, embaralhar, porta, tacada, cacapa, tombo (apito + bonk), ooh (reação de fofoca). O cartão de desfecho toca trombone quando o saldo é negativo, risada quando algo sobe de título ou o ganho é grande e tum-tss nos demais.
