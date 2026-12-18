# BOTECO SIMULATOR — protótipo jogável (vertical slice)

**Versão de teste.** Godot 4.4.1, renderizador Compatibility (Web/Android). Código em `scripts/`, arte em `assets/`.

## Jogar
- **Web (celular ou PC):** link de teste no Claude: https://claude.ai/artifact/2eoytSjURq6QSUQYi5g9Dh (privado do dono; jogue na horizontal). A branch `gh-pages` tem a mesma build pronta para o GitHub Pages (ativar em Settings → Pages → branch `gh-pages`).
- **APK de teste:** https://github.com/andrervarella/BOTECO-SIMULATOR/raw/gh-pages/BotecoSimulator-teste.apk — assinado com chave de teste (instalação manual, "fontes desconhecidas"). Não testado em aparelho real.
- **Godot:** abra a pasta `game/` no Godot 4.4 e aperte F5.

## Controles
- Celular: analógico à esquerda; **AÇÃO** (vermelho) e **BIKE/SAIR** (azul) à direita; **II** pausa.
- Teclado: WASD/setas, **E** ou Espaço = ação, **B** = bicicleta, **Esc** = pausa.

## O que tem
- Rua principal, Bar do Osvaldo e Oficina Deus Dará com interiores.
- Campanha única com troca automática: **Adilson → Tonhão → Seu Osvaldo → final com Adilson**.
- 10 NPCs + o cachorro Fiado: Nelsinho Caô, Seu Firmino, Gumercindo, Genivaldo 51, Beto do Rolo, Bira FM, Naldo Serenata (além dos 3 protagonistas).
- Escolhas DUVIDO!, BOTA PILHA e METE O LOUCO com consequências cruzadas entre os protagonistas.
- Minigames: **truco paulista completo** (mano a mano contra o Firmino), **conserto por timing**, **atendimento no balcão** e **desculpas ao cliente** (desconfiança com memória).
- XP, níveis, atributos, dinheiro, reputação, fiado, conquistas, horário do dia, save automático.

## Testes
- Teste automático de ponta a ponta (história inteira com escolhas aleatórias e minigames jogados por IA):
  `godot --headless --path game -- --autotest=SEMENTE`
- Atalhos visuais na versão Web (só para teste): `index.html?cena=bar|oficina|truco|atender|conserto|livre|troca|escolha`.

## Arquivos principais
| Arquivo | Função |
|---|---|
| `scripts/main.gd` | Cena principal, câmera, mapas, diálogo, troca de protagonista |
| `scripts/story.gd` | Roteiro, missões, escolhas e consequências |
| `scripts/game_state.gd` | Estado compartilhado, XP/níveis, fiado, save |
| `scripts/maps.gd` | Montagem da rua, bar e oficina |
| `scripts/minigames/*.gd` | Truco, conserto, atendimento |
| `scripts/ui/*.gd` | HUD, diálogo, toque, menus |
| `tools/sign_apk_v2.py` | Assinatura v2 do APK de teste sem Android SDK |
