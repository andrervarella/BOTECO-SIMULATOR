# Estado atual do Boteco Simulator (19/12/2026, fim da tarde)

Resumo para quem for analisar o jogo inteiro antes da próxima rodada. Branch `prototype/vertical-slice`, código em `game/` (Godot 4.4.1).

## Onde jogar
- Web (versão de teste): gh-pages do repositório.
- APK de teste: `BotecoSimulator-teste.apk` no gh-pages (63 MB, só 64 bits).
- Trailer atual: `marketing/Boteco Simulator - trailer gameplay v3.mp4` (gravado com o jogo rodando em modo demo).

## Estrutura do jogo
- **Primeiro dia** (`scripts/story.gd`): Adilson chega de ônibus, Nelsinho empresta a bicicleta, Tonhão e o Del Rey, Osvaldo e o balcão, truco com o Firmino.
- **Semana no bairro** (`scripts/semana/semana.gd`): terça a domingo, manhã do Adilson, tarde do Tonhão, noite do Osvaldo, 3 ações por turno. Meta coletiva: salvar o bar do despejo do Beto (R$ 250, `despejo.gd`).
- **Arco do Adilson em capítulos** (`scripts/semana/arco.gd`, novo): um capítulo por dia, cartão com arte (`assets/ui/capitulos/`), meta curta e desfecho bom ou ruim.
  1. Largado com a mala (1º bico) · 2. Bico é bico (R$ 30) · 3. A pensão bateu na porta (R$ 60 ou se esconder) · 4. Cadê o Del Rey? (guincho) · 5. Coração de segunda mão (Sandra Furacão) · 6. Recomeço (resultado no final).
- **Sistemas**: fofoca (ouvir, usar, espalhar), Expedito (plantão e pauta), Zé Maria (ciladas de duplo sentido), Casa das Primas, obra do Vardeci, apostas (sinuca, truco), bebida/fome/ressaca, amizade Adilson × Tonhão, Fama de Malandro, finais da semana.
- **Atributos**: 4 por personagem (Adilson: Lábia e Malandragem, Paquera, Coragem, Moral; Tonhão: Gambiarra, Lábia, Marra, Moral; Osvaldo: Pulso e Negociação, Resenha, Paciência, Moral).
- **Minigames** (`scripts/minigames/`): balcão, truco, sinuca, conserto, tijolo, espetinho (Fiado ataca), brasa, baile flashback, caminho de casa, fuga/esconderijo. Agora com dificuldade que sobe a cada vez, surpresa no meio e recorde.
- **Vozes**: ElevenLabs, voz fixa por personagem (`docs/VOZES-IDS.txt`); texto do balão = texto falado.
- **Abertura**: vinheta oficial AV Games → vídeo de abertura (57 s) → tela de START.

## Aprovado pelo André, ainda não feito
- **Fofoca com raridade (o "farm")**: comum, bomba, lendária; precisa de um jeito no jogo de conseguir cada uma.
- **Peças pro Del Rey no ferro-velho (drop)**: tunar o carro de um jeito engraçado.
- **Latinha pelo bairro (drop diário)**: o Adilson vira concorrente do mendigo do bairro.
- Personagens novos pedidos antes: dono da vendinha, mendigo (com missão), político (Prefeito Zé Promessa).
- Bicos jogáveis no centro do jogo (bar, espetinho, oficina) com desfechos engraçados.
- Causos de bairro pesquisados para virar eventos: `docs/CAUSOS-DO-BAIRRO.md`.

## Pendências conhecidas
- Não testado em celular de verdade nesta rodada (só teste automático da semana inteira e prints da versão web).
- O minigame de esconderijo ainda mostra o Adilson como um ícone com retrato.
- Arte mistura estilo pintado (cenas/desfechos) com pixel art (mapa e sprites).
- Muito texto em alguns trechos do primeiro dia.

## Atualização 19/12, 16h30
- **Feito:** latinhas pela rua (8 por dia) + Jurandir Latinha, o catador concorrente (leva latinhas a cada turno; trato do pastel, disputa no papo, notícia lendária) + ferro-velho do galpão do Gumercindo (vende latinha, compra peça) + 7 peças pro Del Rey (compra ou acha no lixo; melhoram corrida e desfile) + fofoca com raridade (comum em qualquer conversa; BOMBA com a Dona Cotinha ou bilhete no lixo; LENDÁRIA com o Jurandir ou sorte grande no lixo; valem 1x/2x/4x na Bira FM e no Plantão). Código em `game/scripts/semana/catacao.gd` e no fim de `semana.gd`.
- **Pendente:** voz do Jurandir (hoje só texto), dono da vendinha, político, bicos jogáveis novos, causos de bairro como eventos.
- Trailer atual: `marketing/Boteco Simulator - trailer v4.mp4`.
