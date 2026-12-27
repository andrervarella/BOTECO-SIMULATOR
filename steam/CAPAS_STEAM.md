# Capas da Steam — BOTECO SIMULATOR

**Pedido do dono (26/12/2026, vale para todos os jogos da AV Games):** deixar pronto tudo o que a Steam pede de imagem, para na hora de publicar só subir. Status: **MONTADO em 27/12/2026**, aguardando aprovação do dono (`steam/FINAL/` e `steam/ENTREGAS.md`).

## Método: arte em CAMADAS (para não refazer tudo a cada tamanho)
O ChatGPT não gera nos tamanhos exatos da Steam. Então:
1. **ChatGPT gera as CAMADAS** (pedido em `steam/PEDIDO_CHATGPT_CAPAS.md`):
   - **Camada A — Fundo largo**, sem personagens e sem texto, o mais largo possível (panorâmico).
   - **Camada B — Fundo em pé**, mesma cena, sem personagens e sem texto (para as imagens 4 e 6).
   - **Camada C — Personagens recortados** em PNG com fundo transparente, grandes e inteiros (cabeça aos pés).
   - **Camada D — Logo** em PNG transparente, alta resolução.
2. **Claude monta as 10 imagens** nos tamanhos exatos a partir das camadas, confere legibilidade, cortes e coerência, e entrega prontas para subir.

## As 10 imagens
| # | Imagem (nome na Steam) | Tamanho exato | Formato | O que vai nela |
|---|---|---|---|---|
| 1 | Header Capsule (cápsula do topo) | 920 × 430 | PNG | Adilson (de bicicleta), Tonhão e Seu Osvaldo na porta do boteco, cara de enrascada; LOGO à direita ou embaixo. |
| 2 | Small Capsule (cápsula pequena) | 462 × 174 | PNG | Só o LOGO quase enchendo a imagem, com um pedaço da arte atrás. Tem que ser legível bem pequeno (aparece em listas). |
| 3 | Main Capsule (vitrine da página inicial) | 1232 × 706 | PNG | O bairro inteiro em frente ao boteco: Adilson, Tonhão, Seu Osvaldo na frente e figurantes do bairro atrás (fofoqueira, Zé Maria, caramelo roubando espetinho); LOGO grande. |
| 4 | Vertical Capsule (cápsula em pé) | 748 × 896 | PNG | Em pé: Adilson com a bicicleta na frente, Tonhão e Osvaldo atrás, o boteco ao fundo; LOGO no terço de baixo. |
| 5 | Page Background (fundo da página) | 1438 × 810 | PNG | Só a rua do bairro com o boteco, discreta, sem personagem principal, sem texto. |
| 6 | Library Capsule (capa da biblioteca, "capa de caixa") | 600 × 900 | PNG | Capa de caixa em pé: os três protagonistas encarando o jogador na frente do boteco; LOGO bem legível. |
| 7 | Library Header (cabeçalho da biblioteca) | 920 × 430 | PNG | Mesma composição da imagem 1 (pode ser a mesma imagem). |
| 8 | Library Hero (fundão da biblioteca) | 3840 × 1240 | PNG | Panorama largo da rua do bairro (boteco, oficina, vendinha), os três protagonistas pequenos no miolo central, sem texto e sem logo. |
| 9 | Library Logo (logo da biblioteca) | 1280 de largura e/ou 720 de altura | PNG transparente | Só o LOGO, fundo 100% transparente. A Steam coloca ele por cima da imagem 8. |
| 10 | Event Cover (capa de evento/atualização) | 800 × 450 | PNG | Uma cena de enrascada engraçada (ex.: truco no bar) + LOGO; para anunciar demo e atualizações. |

## Regras da Steam que valem para todas
- Tamanhos de agosto/2024 (os antigos não são mais aceitos). Conferir a página oficial antes de subir: https://partner.steamgames.com/doc/store/assets
- Nas cápsulas, o ÚNICO texto permitido é o nome do jogo (logo). Nada de slogan, nota, prêmio, "compre já", preço, frase de efeito. **No Boteco:** o slogan "Puro suco do Brasil" fica FORA das cápsulas (regra da Steam); ele vai na descrição, no trailer e no Instagram. Se o dono quiser o slogan dentro do logo oficial, confirmar antes na regra da Steam.
- Imagens 1 e 2: não deixar o logo no canto superior esquerdo (a Steam põe faixa de "DEMO"/desconto ali).
- Imagem 8 (Hero): **sem texto e sem logo**. O miolo 860 × 380 no centro nunca é cortado: rosto/ação principal ali. Deixar o canto inferior esquerdo mais calmo (o logo entra ali por cima).
- Mesma identidade em todas: mesmo personagem, mesma roupa, mesmas cores, mesmo logo. Nada que contradiga o jogo (escala, roupa, arma, cenário).

## Extras (não são do ChatGPT)
- **Capturas de tela** 1920 × 1080, no mínimo 5: o Claude grava do jogo de verdade (a Steam exige gameplay real).
- **Ícone** da comunidade 184 × 184 e ícone do app: o Claude recorta do logo/personagem.

## Referências do jogo (usar sempre, não inventar)
- `game/assets/ui/logo.png` — LOGO do jogo
- `assets/referencias/personagens/01-adilson-tonhao-revisado.webp` — Adilson e Tonhão (ficha revisada)
- `assets/referencias/personagens/02-osvaldo-nelsinho-estudo.webp` — Seu Osvaldo e Nelsinho
- `game/assets/portraits/` — retratos de todos os personagens do bairro
- `assets/referencias/cenarios/` — cenários do bairro
