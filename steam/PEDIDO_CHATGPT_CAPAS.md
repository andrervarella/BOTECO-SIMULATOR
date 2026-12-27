# Pedido para o ChatGPT — camadas das capas da Steam (BOTECO SIMULATOR)

Repositório `andrervarella/BOTECO-SIMULATOR`, branch `prototype/vertical-slice`. Especificação completa: `steam/CAPAS_STEAM.md`.

**Status: ENTREGUE em 27/12/2026** (5 camadas recebidas e aproveitadas).

## Prompt curto que o André cola no ChatGPT
```
Leia steam/PEDIDO_CHATGPT_CAPAS.md no repositório andrervarella/BOTECO-SIMULATOR (branch prototype/vertical-slice) e gere as 5 imagens pedidas lá, uma por vez, na maior resolução possível, usando as referências indicadas. Salve no Google Drive em GAMES_IA/BOTECO SIMULATOR/STEAM/ com os nomes indicados e registre os links em steam/ENTREGAS.md.
```

## O que gerar (5 imagens, uma de cada vez)
Estilo geral: o mesmo traço das artes do jogo (pixel art/ilustração do Boteco Simulator), bairro do interior do Brasil de verdade, fim de tarde, humor pastelão, cores quentes.

1. **`bs_steam_A_fundo_largo.png`** — Panorama bem largo da rua do bairro do interior com o boteco, a oficina e a vendinha, fim de tarde, sem personagens e sem texto; lado esquerdo mais calmo.
2. **`bs_steam_B_fundo_em_pe.png`** — Fachada do boteco em pé (vertical), sem personagens e sem texto; terço de baixo mais calmo.
3. **`bs_steam_C1_trio_recortado.png`** — Adilson (37 anos, com a bicicleta), Tonhão e Seu Osvaldo juntos, de corpo inteiro, cara de quem vai aprontar; fundo transparente.
4. **`bs_steam_C2_bairro_recortado.png`** — Figurantes do bairro (fofoqueira, Zé Maria, Seu Firmino, caramelo com espetinho na boca), de corpo inteiro; fundo transparente.
5. **`bs_steam_D_logo.png`** — O LOGO do jogo (game/assets/ui/logo.png) em alta resolução, fundo transparente, sem mudar o desenho.

## Regras
- Usar as referências do repositório como base (rosto, roupa, cores, proporção): `game/assets/ui/logo.png`, `assets/referencias/personagens/01-adilson-tonhao-revisado.webp`, `assets/referencias/personagens/02-osvaldo-nelsinho-estudo.webp`, `game/assets/portraits/`, `assets/referencias/cenarios/`.
- Sem nenhum texto nas imagens, exceto a de logo. Sem marca d'água, sem moldura.
- Personagens recortados com fundo **transparente de verdade** (PNG com canal alfa), inteiros, com margem em volta.
- Fundos com espaço livre: um lado mais calmo onde o logo e o personagem vão ser colocados depois.
- Nada que contradiga o jogo (roupa, arma, escala, cenário de outro lugar).
- Depois de gerar, registrar em `steam/ENTREGAS.md` o nome e o link de cada arquivo. O Claude monta as 10 imagens finais a partir delas.
