# Vida de peão — proposta do ciclo diário (18/12/2026)

Status: **proposta** do diretor (André) analisada pelo Claude. Ainda não implementada.

## A ideia em uma frase
Todo dia o protagonista precisa **ganhar dinheiro num bico** para **comer, dormir e se divertir**. Divertir-se tem preço (ingresso, bebida) e consequência (ressaca). É a vida do brasileiro comum, sempre com situação engraçada.

## Ciclo do dia
1. **Manhã: bico.** Escolhe um trampo com os minigames que já existem:
   - atender o balcão do Osvaldo;
   - brasa do Severino;
   - conserto na oficina;
   - truco e sinuca (aposta, arriscado);
   - novo: ajudar o pedreiro (ver abaixo).
   O resultado paga mais ou menos.
2. **Tarde: contas.**
   - **Comer:** marmita, PF, pastel, ou fiado.
   - **Dívidas:** pagar fiado, a peça do carro, o pedreiro.
3. **Noite: rolê, se tiver dinheiro.**
   - Ingresso do baile flashback.
   - Forró/vaneirão das tias.
   - Cerveja no bar.
   - Chavecar.
4. **Dormir.** Quanto bebeu decide como acorda:
   - **De boa:** dia normal.
   - **Ressaca leve:** o próximo bico fica mais difícil. Por exemplo: a janela de acerto aperta, a tela balança, a brasa queima mais rápido.
   - **Ressaca braba:** acorda atrasado e perde o bico da manhã, com cena engraçada (acordou no banco da praça, de terno do Nelsinho, com o Fiado dormindo junto).

## Barras novas (simples, 3 níveis cada, nada de micro-gestão)
- **Barriga:** cheio, beliscando, roncando. Barriga roncando também piora o bico.
- **Sono:** descansado, pescando, zumbi.
- **Ressaca:** nenhuma, leve, braba.

## Regras para não virar castigo (o risco desse tipo de mecânica)
- Sempre existe um bico de graça para recomeçar: varrer o bar em troca de PF. Nunca trava o jogador sem saída.
- **Fiado** é a rede de segurança, mas com custo de moral e cobrança engraçada do Osvaldo.
- Beber tem lado bom: abre evento, chaveco e fofoca. Não é só punição; é escolha.

## Eventos que puxam o jogador ("qual será a próxima?")
- Baile Flashback (ingresso pago), Forró/Vaneirão das tias (dança e chaveco com as senhoras do bairro).
- **Peça do carro:** junta o dinheiro, e o Tonhão enrola ("chegou a peça errada", "o fornecedor é de Taubaté").
- **Obra do pedreiro que nunca termina** (personagem novo).
- **Tiozão do duplo sentido** (personagem novo).
- Situações virais brasileiras: pesquisar sempre (gíria, situação real de bairro). Usar só como inspiração, escrevendo piadas originais.

## Personagem novo: Vardeci "Meia-Colher" (pedreiro)
- "Meia-colher" é como chamam o pedreiro meia-boca.
- Nunca entrega a obra, fala tudo meio errado e confiante:
  - "Isso aí é pobrema estrutural, patrão."
  - "Semana que vem eu bato a laje, se o cimento num molhar."
  - "O rejunte tá secando desde 2019."
- Pede adiantamento, some e volta com material errado.
- O bico com ele vira minigame (assentar tijolo no prumo).

## Personagem novo: tiozão do duplo sentido
- Personagem original, só inspirado no tipo "tiozão do pavê".
- **Mecânica "Corta o tiozão":** ele joga a deixa de duplo sentido e você escolhe:
  - **Corta:** malandragem sobe.
  - **Cai na pegadinha:** o bar inteiro ri de você e a moral cai.
  - **Devolve outra melhor:** malandragem sobe muito.
- Piadas sempre escritas por nós. Dá para estudar o estilo de um humorista (ritmo, tipo de deixa), sem copiar as piadas dele.

## Mais ideias do diretor (18/12, noite)

**Dia do pagode com feijoada (sábado).**
- Música própria: "Feijoada no Fiado".
- O prato de feijoada custa dinheiro, ou vai pro fiado.
- Roda de samba com o minigame de ritmo do baile (no ritmo do pagode).
- Tem chaveco e fofoca.

**Música de cada região.** Feito em 18/12: ao conversar com alguém, toca o som da terra dele.
- Gumercindo: vaneirão.
- Nelsinho: samba malandro ("Olha o Malandro").
- Tonhão e Severino: forró.
- Firmino e Beto: modão ("Copo Americano").
- Naldo: brega.
- Genivaldo: sofrência.
- Cotinha: pagode.
- Bira: flashback.
- O Rádio do Boteco, se escolhido, manda mais.
- As músicas viraram OGG leve: a pasta caiu de 82 MB para menos de 10 MB.

**Casa das Primas.**
- Ele gasta dinheiro para "arranjar uma namorada". Tudo sugerido, fora de cena, sem nudez nem cena sexual.
- **Conquista na conversa sem pagar:** sobe namorador/paquera.
- **Paga:** perde dinheiro, ganha moral com a turma.
- **Sem dinheiro:** escolhe entre sair de fininho (malandragem, se der certo) ou ser posto pra fora pelo segurança. Ser posto pra fora é pastelão, sem sangue: perde moral e fica uns dias barrado na porta.

**Mapa do bairro e missões em ordem.** Feito em 18/12:
- O painel de missão pisca de leve, com "(!) MISSÃO". Tocar nele abre o mapa do bairro.
- No mapa, tocar num lugar leva até lá, e o "!" pulando marca onde é a missão.
- Lugares ainda sem cena têm cadeado: casa do Adilson, mercearia, campinho.
- Próximo passo: missões em sequência que puxam a história e mudam conforme as escolhas.

**Imagens polidas:** pedidas ao ChatGPT no `pedidos-chatgpt/PEDIDOS-LOTE-03.md`.

## Ordem sugerida de implementação
1. Barras e ciclo do dia: bico, contas, rolê, dormir e ressaca, usando os minigames atuais.
2. Ingressos dos eventos, mais o forró/vaneirão das tias.
3. Vardeci Meia-Colher e o minigame da obra.
4. Tiozão e o "Corta o tiozão".
5. Pagode com feijoada (sábado) e Casa das Primas.
6. Missões em sequência ligadas ao mapa.

## Casa das Primas — implementada (19/12/2026)
- Abre no mapa na quinta-feira (aviso "NOVO LUGAR NO MAPA"). Qualquer um dos três pode ir, em qualquer turno.
- Porta: Paredão (segurança sonolento). Entrada R$ 10 ou de penetra (teste de malandragem/gambiarra/negociação). Falhou: barrado 1 dia, moral -6.
- Dentro: Tia Neide (dona) e Kátia. Opções: pagar a rodada (R$ 30, +conquista), conquistar no papo (paquera/lábia/resenha; bebida ajuda um pouco, bêbado demais atrapalha; falhou = fora + Paredão, barrado 2 dias, moral -8), tomar umas e sair à francesa (falhou = expulso, barrado 3 dias, moral -12; deu certo = a conta vai pro Zé Maria), pedir fiado (zoeira, moral -3).
- Música: brega romântico instrumental (brega2). Artes PixelLab: fachada (com placa) e salão; retratos da Tia Neide, Kátia e Paredão. Nada explícito.
- 19/12: Kátia e Paredão envelhecidos para combinar com as vozes (Kátia ~65, coroa vaidosa de mecha grisalha; Paredão ~60, barba grisalha); a Kátia do salão também. 23 falas gravadas (vox/paredao, vox/neide, vox/katia).

## Obra do Vardeci "Meia-Colher" — implementada (19/12/2026)
- No mapa: "Obra da casa do Adilson" (abre na semana). Fundo próprio (PixelLab, placa "OBRA DO VARDECI") e retrato do Vardeci. Música: sofrência (o radinho da obra).
- A obra começa em 35% e avança com o que o jogador faz. Uma ação por turno ("tô no horário do almoço").
- **Bico de servente:** minigame novo "Assentar tijolo no prumo" (estilo empilhar: o tijolo vai e volta, o que sobra pra fora da fiada cai; encaixe perfeito não perde nada; 3 tijolos caídos e a fiada desaba). Paga R$ 3 por tijolo (+ bônus no prumo), e o Vardeci fica com metade de "comissão do mestre". Aspecto: Coragem (Adilson), Gambiarra (Tonhão), Paciência (Osvaldo).
- **Cobrar:** o Vardeci solta uma desculpa (8, em ordem). Aceitar (moral +1) ou dar prensa (Coragem/Marra/Pulso): colou = obra +12; não colou = ele se ofende, vai pro bar e pendura a cerveja no teu nome.
- **Adiantamento (R$ 20):** obra +10 e, na próxima visita, ele volta com material errado (azulejo de piscina com golfinho, porta de geladeira...).
- **Obra 100%:** entrega "do jeito dele" (janela do banheiro dá pra sala, escada termina no teto), conquista "A obra acabou (mais ou menos)" e moral +15.
- Valores (hipótese, testar): nos autotestes a obra às vezes termina dentro da semana jogando bastante nela.
- Voz: o Vardeci ainda fala só por texto. Falta escolher a voz dele (mandar amostras ao André).

## Meta da semana "Salve o bar" (19/12/2026)
- Terça cedo: aviso de despejo. O Beto do Rolo comprou o aluguel atrasado. Meta: R$ 250 na lata até domingo (hipótese; jogando aleatório o teste automático junta ~R$ 180).
- O Osvaldo decide toda noite quanto do caixa vai pra lata; o Adilson e o Tonhão botam pelo Seu Osvaldo (não gasta ação). Lembrete diário de manhã e "Lata do bar" no objetivo.
- Domingo: "O BAR FICOU!" (segue o final normal da semana) ou "DESPEJADOS!" com final próprio "BETO CELULARES & CAPINHAS". Artes dos dois: pedidos 07 e 08 do lote 03.
- Vozes do Beto (aprovada): aviso, medindo, fica, capinhas.

## O bairro lembra (19/12/2026)
- A pior burrada do dia (desfecho com moral negativa) vira "Plantão do Expedito" na manhã seguinte.
- O Zé Maria zoa, uma vez, quem caiu na cilada dele num dia anterior (com voz e plateia).
- Coleção visível das ciladas foi retirada (pedido do André).

## Manda no zap (19/12/2026)
- Depois de cair ou quebrar o Zé Maria: "Manda no zap!" gera um cartão 1080x1350 (pergunta, resposta, desfecho, logo). No navegador do celular abre o compartilhar do sistema (WhatsApp); se não der, baixa a imagem. No APK salva em Imagens.
