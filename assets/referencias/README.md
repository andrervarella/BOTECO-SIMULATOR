# Referências visuais
As 7 imagens de gameplay em `ambientacao/` mostram a direção de cenário e HUD aprovada conceitualmente: cotidiano do Brasil, boteco, oficina, rua e diferentes tarefas. Algumas artes antigas têm protagonistas semelhantes; não copiar essa limitação.

## Turnarounds
As 14 imagens em `personagens/` reúnem 26 folhas individuais (12 duplas e duas individuais), com frente, perfil e costas — 24 personagens humanos e dois animais.
1. Adilson e Tonhão — correção visual, com contraste de altura, volume, roupa e rosto.
2. Seu Osvaldo e Nelsinho Caô — estudo inicial.
3. Zé Enxada e Beto do Rolo.
4. Seu Geraldo e Valdir Bagual.
5. Tião Brangus e Dirceu do Frete.
6. Severino do Espetinho e Tio Clóvis.
7. Genivaldo 51 e Zé Mentira.
8. Ademir Último a Saber e Cláudio Eventos.
9. Sandra Furacão e Nice do Espetinho.
10. Dito Pedreiro e Patrícia do Depósito.
11. Fiado e Louro Fofoqueiro.
12. Naldo Serenata e Bira FM — núcleo musical, rádio e baile.
13. Seu Firmino do Boné — aposentado provocador, folha individual.
14. Gumercindo do Galpão — filósofo bagual, folha individual.

## Revisão obrigatória antes da produção
Todas são **referências conceituais, não artes finais aprovadas nem sprites prontos**. A folha de Adilson/Tonhão anterior foi descartada e substituída. Os estudos diferenciam corpos, roupas, cabeças, cabelo e acessórios, mas o Claude deve comparar todo o elenco em escala única, sem roupas/cores na silhueta, principalmente formas faciais de Adilson, Zé Enxada, Ademir, Tião e Genivaldo; e volumes de Tonhão, Osvaldo, Clóvis e Dirceu. Diferenciar expressões, queixo, nariz e proporções antes da aprovação. As alturas escritas nos conceitos são propostas e não devem ser tratadas como definitivas; conferir escala relativa. Conferir continuidade de vestuário/acessórios em cada vista e remover marcas/logos semelhantes a terceiros. Nos novos estudos, distinguir também o volume capilar e o porte de Naldo e Bira em escala de gameplay, mantendo bigode/joias do primeiro e rosto barbeado/microfone do segundo; preservar bigode branco e boné vermelho liso de Firmino. Revisar direitos e originalidade antes do uso comercial de semelhanças reconhecíveis. Gumercindo deve manter barba cheia grisalha, chapéu largo marrom e lenço vermelho longo, diferenciando o porte e rosto de Valdir Bagual, Tião Brangus e Firmino. Os animais precisam de escala coerente no mundo, não necessariamente a escala de exibição da folha. As imagens foram convertidas em WebP de alta qualidade para navegação. Consulte `docs/PERSONAGENS.md` na raiz e as instruções PixelLab; personagens do backlog ainda não possuem folhas.

## Novas pranchas de pré-produção
As oito pranchas propostas complementam as sete imagens de ambientação e as 14 fichas de elenco. Não são níveis, tileset, menus implementados ou sprites prontos; servirão ao blockout, à revisão criativa e à produção modular.

| Prancha | Conteúdo | Documento |
|---|---|---|
| [01 Mapa](cenarios/01-mapa-bairro.webp) | Bairro e conectividade | [Mapa](../../docs/MAPA-E-CENARIOS.md) |
| [02 Boteco e oficina](cenarios/02-boteco-oficina.webp) | Interiores do núcleo | [Mapa](../../docs/MAPA-E-CENARIOS.md) |
| [03 Rua e vizinhança](cenarios/03-rua-e-vizinhanca.webp) | Residência, rua, praça/mercearia | [Mapa](../../docs/MAPA-E-CENARIOS.md) |
| [04 Locais de expansão](cenarios/04-locais-expansao.webp) | Espetinho, campo, rádio, flashback | [Mapa](../../docs/MAPA-E-CENARIOS.md) |
| [05 Tiles e objetos](objetos/05-tiles-e-objetos.webp) | Mundo modular e props | [Assets](../../docs/ASSETS-E-PIPELINE.md) |
| [06 Itens e veículos](objetos/06-itens-veiculos.webp) | Ícones e veículos | [Assets](../../docs/ASSETS-E-PIPELINE.md) |
| [07 Menus](interfaces/07-menus.webp) | Título, pausa, missões, inventário e habilidades | [UI](../../docs/UI-UX.md) |
| [08 HUD e diálogos](interfaces/08-hud-e-dialogos.webp) | Gameplay, troca, diálogo, fiado, feedback | [UI](../../docs/UI-UX.md) |

Pranchas de UI podem apresentar personagens provisórios e textos imperfeitos; as fichas escritas prevalecem. UI final renderiza texto na engine. Os [prompts](../../planejamento/PROMPTS-PRANCHAS.md) permitem regeneração ou refinamento.

### Notas da revisão visual das oito novas pranchas
- Mapa (01): o contorno ilustrado engloba também Espetinho e Campinho; não indica que esses locais pertencem ao MVP. A prioridade escrita P0/P1/P2 prevalece e o mapa navegável deve ser reconstruído.
- Ambientes (02–04): perspectivas frontais/oblíquas e proporções são de estudo de materiais e composição; blockout precisa uniformizar a câmera 3/4 e espaços de circulação. A placa "Boteco Simulator" na rua 03 e "Oficina do Tonhão" na UI 08 são rótulos de mockup; no gameplay usar Bar do Osvaldo e Oficina Deus Dará. A fachada da casa não precisa de placa com o nome do morador. Variantes do carro/bicicleta não são identidade final.
- Objetos (05–06): amostras têm escala e poses ilustrativas, não tiles e atlas alinhados; gerar cada elemento, footprint e estados no PixelLab após prova de arte. Veículos em duas vistas não são sprites direcionais completos.
- Interfaces (07–08): o material é painel de apresentação, não uma única tela. Remover a coluna promocional de 08 do HUD jogável, aplicar retratos a partir das fichas oficiais e incluir Habilidades na pausa se aprovado. A interface deve ser funcional em formato horizontal; textos, stats e valores devem vir da engine. Logotipo de título é estudo, não marca final aprovada.
