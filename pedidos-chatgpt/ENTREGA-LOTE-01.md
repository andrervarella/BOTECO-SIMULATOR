# Entrega confirmada — lote 01

**Status: 22/22 imagens entregues; aguardando integração e teste pelo Claude.**

- [Pasta no Google Drive](https://drive.google.com/drive/folders/1LXgxmJcab7FpI4VQZ2Q90wkW5GF8byLj)
- [BOTECO-SIMULATOR-LOTE-01.zip](https://drive.google.com/file/d/1lyAAHFJAhSwz_zogWLnhHGLfIfTgzxf6/view?usp=drivesdk) — 25.786.397 bytes, com 22 PNGs, manifesto CSV (SHA-256 por arquivo) e guia de integração. ZIP validado integralmente.
- SHA-256 do ZIP: `b0cbb91efe2157e21e32a7c96b9a75041129ee2f03198e668c1e009b668a6af4`.
- Pasta e arquivos também conferidos no Drive: 22 PNGs individuais + 1 ZIP, sem duplicatas, tamanhos correspondentes aos arquivos locais. Acesso do Claude não foi verificado: conectar o Drive da conta do André ou pedir que ele anexe o ZIP. Não foram alteradas permissões de compartilhamento.


Data: 18/12/2026. Referências e pedidos: `pedidos-chatgpt/PEDIDOS-LOTE-01.md` na branch `prototype/vertical-slice`.

## Instruções para Claude

1. Baixe o ZIP ou os PNGs da pasta [lote-01 no Google Drive](https://drive.google.com/drive/folders/1LXgxmJcab7FpI4VQZ2Q90wkW5GF8byLj). Se o seu conector não tiver acesso, solicite ao André o ZIP como anexo. Não use placeholders se os arquivos já foram entregues.
2. Integre cada PNG pelo mapeamento abaixo. Preserve os nomes internos chamados pelo Godot. Use os retratos novos sem alterar as fichas originais, IDs ou sprites de mundo.
3. Retratos: o código já carrega `res://assets/portraits/%s.png` (dialogue.gd, hud.gd e main.gd). Substitua os 11 PNGs atuais por seus equivalentes sem o prefixo `retrato_`, mantendo a proporção e transparência. Verifique a leitura em celular e PC, filtro de pixel e escala.
4. Desfechos: crie `game/assets/endings/` e associe os nove arquivos ao título retornado pelas missões em `game/scripts/story.gd`, conforme tabela. Integre a apresentação em `desfecho()` de `game/scripts/main.gd`, com imagem em proporção 16:9, texto da consequência em overlay ou área separada; fallback textual se não houver imagem. Preserve XP, dinheiro, reputação, rotas, condições de vitória/derrota.
5. Cartões: crie `game/assets/ui/share/`. Use os dois fundos conforme proporção; desenhe título e estatísticas existentes a partir de `GS.fama_title()` e dados do jogo. Veja `open_ending()` em `game/scripts/ui/menus.gd`. Nunca grave textos fixos ou invente estatísticas. Se houver exportação, preserve legibilidade e teste os PNGs finais nos formatos story e feed.
6. Rode o Godot e teste todas as falas, os nove desfechos (inclusive ambas as situações do truco) e os dois cartões. Verifique erros de recursos, escalonamento, layout, carregamento, desempenho e ausência de regressão. Não modifique a branch gh-pages até validar o protótipo.

## Mapeamento de arquivos

| ID | Arte / título de missão | PNG entregue | Destino no repositório | Dimensões |
|---|---|---|---|---|
| A01 | Adilson | `retrato_adilson.png` | `game/assets/portraits/adilson.png` | 512 × 512 RGBA |
| A02 | Tonhão | `retrato_tonhao.png` | `game/assets/portraits/tonhao.png` | 512 × 512 RGBA |
| A03 | Seu Osvaldo | `retrato_osvaldo.png` | `game/assets/portraits/osvaldo.png` | 512 × 512 RGBA |
| A04 | Nelsinho Caô | `retrato_nelsinho.png` | `game/assets/portraits/nelsinho.png` | 512 × 512 RGBA |
| A05 | Seu Firmino | `retrato_firmino.png` | `game/assets/portraits/firmino.png` | 512 × 512 RGBA |
| A06 | Gumercindo do Galpão | `retrato_gumercindo.png` | `game/assets/portraits/gumercindo.png` | 512 × 512 RGBA |
| A07 | Genivaldo 51 | `retrato_genivaldo.png` | `game/assets/portraits/genivaldo.png` | 512 × 512 RGBA |
| A08 | Beto do Rolo | `retrato_beto.png` | `game/assets/portraits/beto.png` | 512 × 512 RGBA |
| A09 | Bira FM | `retrato_bira.png` | `game/assets/portraits/bira.png` | 512 × 512 RGBA |
| A10 | Naldo Serenata | `retrato_naldo.png` | `game/assets/portraits/naldo.png` | 512 × 512 RGBA |
| A11 | Fiado | `retrato_fiado.png` | `game/assets/portraits/fiado.png` | 512 × 512 RGBA |
| B01 | BUM! | `desfecho_bum.png` | `game/assets/endings/desfecho_bum.png` | 1280 × 720 |
| B02 | Garantia até a esquina | `desfecho_procissao.png` | `game/assets/endings/desfecho_procissao.png` | 1280 × 720 |
| B03 | Perdeu pro caramelo | `desfecho_caramelo.png` | `game/assets/endings/desfecho_caramelo.png` | 1280 × 720 |
| B04a | Rei da mesa (por hoje) | `desfecho_truco_vitoria.png` | `game/assets/endings/desfecho_truco_vitoria.png` | 1280 × 720 |
| B04b | Pé de Chinelo | `desfecho_truco_derrota.png` | `game/assets/endings/desfecho_truco_derrota.png` | 1280 × 720 |
| B05 | SEIS MESES! | `desfecho_seis_meses.png` | `game/assets/endings/desfecho_seis_meses.png` | 1280 × 720 |
| B06 | Show de cobrança | `desfecho_show_cobranca.png` | `game/assets/endings/desfecho_show_cobranca.png` | 1280 × 720 |
| B07 | Dedicatória no ar | `desfecho_dedicatoria.png` | `game/assets/endings/desfecho_dedicatoria.png` | 1280 × 720 |
| B08 | Cerveja estupidamente gelada | `desfecho_freezer.png` | `game/assets/endings/desfecho_freezer.png` | 1280 × 720 |
| C01 | Cartão Story | `card_eu_virei_story.png` | `game/assets/ui/share/card_eu_virei_story.png` | 1080 × 1920 |
| C02 | Cartão Feed | `card_eu_virei_feed.png` | `game/assets/ui/share/card_eu_virei_feed.png` | 1080 × 1350 |

## Direção de arte e revisão

As fichas visuais do repositório prevaleceram sobre os retratos antigos e divergências textuais (por exemplo, Tonhão e Osvaldo com bigode sem barba cheia, Beto sem barba). Retratos transparentes; ilustrações narrativas e cartões sem textos; normalização técnica de dimensões para os formatos pedidos. As artes narrativas são mais detalhadas e expressivas que os sprites de mundo, por se destinarem aos desfechos. Conferir coerência final em execução. Nenhuma lógica ou build alterada neste lote.

Observações da revisão visual: o Fiado tem pequenas variações de pelagem entre retrato e cenas; em B01 a fumaça sai perto da dianteira do veículo; em B04 o número de cartas desenhadas é ilustrativo, não estado real do minijogo. O Del Rey de B05 tem emblema discreto de carro; se o lançamento exigir arte sem marcas reconhecíveis, revisar esse detalhe. São cenas de comédia, não informações de estado da partida. Ajustar apenas se a validação em jogo indicar necessidade.

## Downloads individuais

- A01: [retrato_adilson.png](https://drive.google.com/file/d/1mB-CXk8sITTg_PAkdcNyXSD4vAPa0fwe/view?usp=drivesdk)
- A02: [retrato_tonhao.png](https://drive.google.com/file/d/1y6qmr3bkYT_hJgZfEXp-0Uj1rGP9tLss/view?usp=drivesdk)
- A03: [retrato_osvaldo.png](https://drive.google.com/file/d/1dSz259s3gAyEEHcJ6bev5adARxevRrqb/view?usp=drivesdk)
- A04: [retrato_nelsinho.png](https://drive.google.com/file/d/1IgbMqnPczi3rNupLp1tlZkiCJ_hOxn2N/view?usp=drivesdk)
- A05: [retrato_firmino.png](https://drive.google.com/file/d/1UX67pbb1lvylwh-_MZmf3sJAPRwzSav3/view?usp=drivesdk)
- A06: [retrato_gumercindo.png](https://drive.google.com/file/d/1MpzH6069XEJXNPPq6m3CE5npg2B-p6z1/view?usp=drivesdk)
- A07: [retrato_genivaldo.png](https://drive.google.com/file/d/1XkAytU5n7Bg-I59c8ddqQ7pt2IQ_5Lns/view?usp=drivesdk)
- A08: [retrato_beto.png](https://drive.google.com/file/d/1sT9sEgVtqEtubGV3Bb9mIhLrCPaFFaOp/view?usp=drivesdk)
- A09: [retrato_bira.png](https://drive.google.com/file/d/1wNiBjlt8krRn6Id39uoLZBa60JjlrrjN/view?usp=drivesdk)
- A10: [retrato_naldo.png](https://drive.google.com/file/d/1IirBxOlw5F80kiPj4WP1aGw7Zk-q3629/view?usp=drivesdk)
- A11: [retrato_fiado.png](https://drive.google.com/file/d/1Rsl3Hh4GyJNQf08k1RXNUV0OUcV3Nzzk/view?usp=drivesdk)
- B01: [desfecho_bum.png](https://drive.google.com/file/d/1ZH43CXrQc8iZ3YPe4lPZsIt0lQRIQuuD/view?usp=drivesdk)
- B02: [desfecho_procissao.png](https://drive.google.com/file/d/1auW8QLOOKu5RtBxrr5VrI9zdXL_920fI/view?usp=drivesdk)
- B03: [desfecho_caramelo.png](https://drive.google.com/file/d/1DE0zC7mmF9l-6WahdZbZsnKjc2_gCQgj/view?usp=drivesdk)
- B04a: [desfecho_truco_vitoria.png](https://drive.google.com/file/d/160s2mCxycCLTH1fFQw7SHTtus1QjBhMR/view?usp=drivesdk)
- B04b: [desfecho_truco_derrota.png](https://drive.google.com/file/d/1ZhTRKUT13BgXGn8J5Z_-cOI8A1v8rus3/view?usp=drivesdk)
- B05: [desfecho_seis_meses.png](https://drive.google.com/file/d/1CM_rFv8v0eaAhHXhd0HXYSfsOBCh6wGi/view?usp=drivesdk)
- B06: [desfecho_show_cobranca.png](https://drive.google.com/file/d/1qqmYAWcurqgobdQnIH6n2IRVd_m_-gxT/view?usp=drivesdk)
- B07: [desfecho_dedicatoria.png](https://drive.google.com/file/d/1E5Ym1zrou6ScupPe623-uz0cwkfcN6sa/view?usp=drivesdk)
- B08: [desfecho_freezer.png](https://drive.google.com/file/d/1rM4RQZN3sHYfEoVJyZ0R8faIfJZ425Gg/view?usp=drivesdk)
- C01: [card_eu_virei_story.png](https://drive.google.com/file/d/16U67c-HEKZsNNeYeHSwco4gx-yRTPME-/view?usp=drivesdk)
- C02: [card_eu_virei_feed.png](https://drive.google.com/file/d/1OJLBcaGEGfFnN2CrzJnDAHvT-E12diWQ/view?usp=drivesdk)
