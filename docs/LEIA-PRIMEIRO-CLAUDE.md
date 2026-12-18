# BOTECO SIMULATOR — passagem criativa ao Claude

**Repositório central:** https://github.com/andrervarella/BOTECO-SIMULATOR
**Estado:** pré-produção. Não é jogo implementado. O diretor é André Varela; ChatGPT organiza conceito, pesquisa, roteiro, fichas e referências visuais; Claude analisa e, depois da aprovação, implementa em colaboração; PixelLab produz sprites e animações quando solicitado.

## O que o diretor já estabeleceu
- Um RPG 2D de comédia e vida de bairro brasileiro, com pixel art caricato e expressivo. Um Brasil reconhecível pelos brasileiros, sem clichês turísticos. Arquitetura popular, relações sociais, profissões, carros antigos, bar, oficina, rua.
- Uma única campanha interligada, três protagonistas (Adilson, Tonhão e Seu Osvaldo); o controle muda involuntariamente em momentos narrativos, respeitando transições e atividades em curso. Nada de escolher três campanhas na tela inicial.
- Missões, profissões, progressão individual de XP e atributos, consequências cruzadas, fofoca, relações, humor adulto popular e regional; comandos DUVIDO!, BOTA PILHA e METE O LOUCO nos contextos adequados. O fracasso pode abrir cenas engraçadas.
- Personagens de diversas origens convivem no mesmo bairro. Cada identidade física, roupa, postura, humor e voz deve ser distinta. 26 personagens com 14 pranchas (24 humanos, 2 animais), incluindo os quatro NPCs novos Naldo Serenata, Bira FM, Seu Firmino do Boné e Gumercindo do Galpão. Nenhum substitui os protagonistas.
- Direção criativa das imagens aprovada como conceito, não como aprovação final de todos os detalhes. Toda semelhança com pessoas reais é referência para criação ficcional; não copiar falas, perfis, gravações ou imagens originais.

## Ordem de leitura (use a versão atual do branch main)

| Passo | Documento / pasta | Para quê |
|---|---|---|
| 1 | [AGENTS.md](../AGENTS.md), [CLAUDE.md](../CLAUDE.md), [Resumo](RESUMO.md) | Regras, escopo, intenção |
| 2 | [Game design](GAME-DESIGN.md), [Missões](MISSOES.md) | Loop, progressão, atributos, trocas, mundo compartilhado |
| 3 | [Personagens](PERSONAGENS.md), [Núcleo musical e Firmino](NUCLEO-MUSICAL-E-FIRMINO.md), [Gumercindo](GUMERCINDO-DO-GALPAO.md) | Elenco, fichas, linguagem, rotinas, novos NPCs |
| 4 | [Direção artística](DIRECAO-ARTISTICA.md), [Índice de referências visual](../assets/referencias/README.md) | Inspecionar de fato todas as imagens, incluindo 14 folhas e 7 referências antigas |
| 5 | [Mapa e cenários](MAPA-E-CENARIOS.md) | Topologia proposta, fichas e 4 pranchas de cenários |
| 6 | [UI/UX](UI-UX.md) | Layout menus, HUD, diálogo, controles, telas funcionais; 2 pranchas |
| 7 | [Assets e pipeline](ASSETS-E-PIPELINE.md), [manifesto CSV](../planejamento/manifesto-assets.csv), [PixelLab](../pixellab/PADRAO.md) | Tiles, props, veículos, ícones, animações, SFX; 2 pranchas |
| 8 | [Prompt de análise](PROMPT-CLAUDE.md) | Entrega solicitada a você |

## Antes de qualquer implementação
1. Leia os arquivos e abra as imagens, incluindo as notas de revisão visual no índice; se não puder abrir uma, identifique o arquivo e não finja que viu.
2. Explique o que entendeu e proponha ajustes com motivo, incluindo semelhanças indevidas no elenco, incompatibilidades de escala e coisas caras ou desnecessárias. O documento de texto é a autoridade para identidades e regras, não um rótulo gerado na imagem.
3. Proponha um vertical slice testável P0 de rua, boteco e oficina: uma história curta com as três perspectivas, um pequeno grupo de NPCs, progressão e duas atividades/minigames proporcionais ao escopo. Aproveitar o restante no momento certo.
4. Separe aprovado do provisório (Godot 4/Android e Steam são direção inicial; orçamento técnico, níveis, XP, duração, UI exata, posição dos locais, dimensões de tiles, assets finais e expansões aguardam avaliação). Não vincule gameplay à IA online nem a serviços pagos sem aprovação.
5. Entregue opinião crítica, prioridades, arquitetura proposta, blockout, backlog por risco e perguntas que realmente precisam de decisão. Aguarde André aprovar antes de codificar ou modificar o GitHub.

## Regra de precedência
Direção do usuário e decisões aprovadas > fichas e regras escritas > conceitos visuais mais novos > imagens anteriores. Todos os assets de referência são para análise e produção posterior, não para recorte e publicação automática. O manifesto é backlog estimado de grupos, não inventário de assets acabados.
