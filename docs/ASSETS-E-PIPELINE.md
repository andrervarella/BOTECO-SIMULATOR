# Catálogo de assets e pipeline de produção

Direção: pixel art original em 2D, adultos caricatos proporcionais e silhuetas diferentes. Estas pranchas são **referências conceituais**. Não recortar, misturar escala nem comprimir o concept art como sprite final; os assets produzidos no PixelLab e revisados deverão ser importáveis e animáveis.

## Referências
- [Tiles e objetos](../assets/referencias/objetos/05-tiles-e-objetos.webp).
- [Veículos e itens](../assets/referencias/objetos/06-itens-veiculos.webp).
- [Ambientes, personagens e interfaces](../assets/referencias/README.md).
- [Manifesto de produção (CSV)](../planejamento/manifesto-assets.csv).
- [Padrão PixelLab](../pixellab/PADRAO.md).

## Grupos e ordem

1. **P0 fundação:** prova de arte de Adilson, Tonhão e Osvaldo; estabelecer proporções, cor, direção de luz, silhueta, altura de portas e largura de caminho. Criar tile de chão, parede, caminho e porta; mapa blockout; HUD enxuto. Testar um sprite em cena real antes de escalar.
2. **P0 jogabilidade:** animações dos três protagonistas (idle, 4 direções de caminhada, interação/fala, um gesto de resenha/reação; ações específicas mínimas), bicicleta inicial e carro narrativo estacionado, 8–12 NPCs selecionados dentre 26 fichas, mesas/banquetas, balcão, freezer, TV, caderneta, oficina e ferramentas; UI, truco e sinuca em versão reduzida.
3. **P1 refinamento:** animais com escala própria, locutores/cantores e outros NPCs fora do slice, roupas alternativas, animações de corrida/sentar/pegar/arrastar/rir e profissão quando a ação pede, interiores extra, variantes de carros e som de bairro. Caso Fiado ou um NPC adicional entre em missão-chave P0, mover só o pacote necessário para P0.
4. **P2 expansão:** mapas adicionais, outros minigames, veículos progressivos, rádio/baile, novos efeitos/decoração e conteúdo opcional. Manter reuso por materiais e objetos, evitando personagens com corpos idênticos. Não criar asset só por constar no catálogo.

## Prova de escala (valores sugeridos, não definitivos)

Começar com tile lógico 32x32 e sprite adulto em célula 64x64 (altura visível variável, cerca de 42–60 px); avaliar uma variante 16/48 se a leitura e o desempenho forem melhores. Base 640x360 ou 960x540; escala inteira e filtros nearest quando apropriado. Célula maior para chapéus, acessórios, braços e poses, mantendo pivot do pé (personagem) ou centro de contato com chão (objeto). Veículos e mesas ocupam mais de um tile e precisam de footprint separado de sua imagem. Compartilhar escala de mundo; não igualar alturas reais. Vistas conceituais de frente/perfil/costas → sprites direcionais com ajuste da câmera; quatro direções no MVP, oito só com benefício comprovado.

## Regras de exportação

- PNG RGBA realmente transparente para sprites, ícones e efeitos, sem fundo xadrez desenhado, sem marcas nem sombras incorporadas que prejudiquem atlas. Base concept WebP arquivo separado. Fontes e áudio com licença rastreável. JPG/WebP conceitual não é formato obrigatório de runtime.
- Spritesheet com células iguais, origem e pivot consistentes, espaçamento/padding para evitar bleeding; primeiro frame de seed validado. Identidade e proporções não podem derivar em cada frame. Preview animado e leitura ampliada e em tamanho real.
- Tilemap com variantes, cantos e transições, collision polygons/rects separados; sort por pé e oclusão; evitar desenhar perspectiva inconsistente. Material atlas por categoria em atlas 512/1024/2048 conforme medição, não megatextura por padrão.
- Exemplo path final proposto: `assets/producao/characters/adilson/walk_s.png`, `assets/producao/world/boteco/tiles_base.png`, `assets/producao/props/bar/freezer.png`, `assets/producao/ui/icons/caderneta.png`, `assets/producao/audio/sfx/cadeira_arrastando.ogg`. Não criar placeholders vazios como se fossem assets entregues.
- IDs ASCII em snake_case. Planilha acompanha tamanho, frames, pivot, direção, estado, licença, versão/hash e origem. Cada novo asset referenciado por ID no jogo; variantes visuais não alteram estado narrativo.
- Fluxo: Claude pede lote enxuto de IDs ao ChatGPT/PixelLab com ficha + escala → gerar concept/seed → aprovar visual → produzir strip/tiles → validar → integrar Godot → renderizar frame e playtest. Não usar screenshots de Instagram, rostos, logos, falas, músicas ou assets de terceiros no jogo publicado sem autorização apropriada.

## Conteúdo funcional

| Tipo | Mínimo necessário |
|---|---|
| Ambiente | Asfalto, sarjeta, calçada quebrada, cimento, azulejo, terra/grama, paredes rebocadas, cantos, janelas com grades, portas, telha cerâmica, portão. |
| Bar | Balcão, freezer fechado/aberto, estufa, copo, garrafas genéricas, caixa, mesa, cadeiras, sinuca, cartas, TV ligada/desligada, caderneta, estoque. |
| Oficina | Bancada, ferramentas, chave 13, caixa de ferramentas, pneu, peça, macaco cenográfico, carro (capô aberto/fechado), portão/placa. |
| Rua | Casas modulares, poste, fiação, banco, vaso, lixeira, caixa-d'água, bicicleta, carro estacionado; portas identificáveis. |
| Inventário | Dinheiro/cédulas fictícias, chave do carro, item de missão, gelo, marmita, comprovante fictício, carta de baralho, dominó, bola, microfone; sprites de mundo quando manipuláveis. |
| Interatividade | Ícone de conversar, entrada/saída, missão, objetivo, atenção, bloqueado, DUVIDO!, ganho XP, sucesso/falha, relação; feedback textual além de cor. |
| Áudio | Som de rua, ventilador, freezer, conversa ambiente original, cadeira plástica arrastando, sinuca, baralho, motor antigo, bicicleta, cachorro, toque curto de XP e menu. Música original ambiente e jingles fictícios; sem músicas protegidas nem imitações exatas de voz. |

**Atenção:** referências a Del Rey, Monark e Mobilete são narrativas; modelos finais podem ser equivalentes fictícios sem logotipos, revisão de direitos antes do comercial. Os 26 turnarounds são conceito, não requisito para concluir todos os sprites no protótipo. Os quatro NPCs recentes (Naldo, Bira, Firmino, Gumercindo) têm fichas e são importantes na campanha; não remover por não aparecerem no slice.

## Verificação antes de integrar

1. Conferir referência e identidade, escala no mapa, perspectiva, luz, contorno e paleta.
2. Olhar sprites em 1x e zoom; pôr todos os NPCs lado a lado em preto e branco, frente/costas.
3. Andar em quatro direções, testar pivot, clipping e oclusão; verificar colisor e área de interação.
4. Testar UI com touch/teclado e sem mouse; benchmark tamanho, FPS e memória em Android intermediário antes de prometer specs.
5. Fontes/licenças e créditos rastreáveis; nenhum asset de referência é material final pronto.
