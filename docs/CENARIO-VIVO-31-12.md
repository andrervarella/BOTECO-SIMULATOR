# Cenário vivo: truques de 3D em pixel art (31/12/2026, pedido do André)

Ramo `cenario/vivo`, a partir de `prototype/vertical-slice` (`ed6e7b1`). A versão guardada e a de venda não foram tocadas.

| Pedido | O que já existia | O que entrou |
|---|---|---|
| 1. Sombra de contato | oval única e clara | dois tons, largura pelo pé de cada um, fica no chão quando a pessoa pula (`cenario/contato.gd`) |
| 2. Fregueses por peças | nenhum figurante sem nome (33 sprites, todos personagens) | 3 cabeças x 3 corpos x 3 camisas = 27 pessoas, de frente, de lado sentado e de costas; bebem, riem, gesticulam. Um atlas de 63 KB (`cenario/freguesia.gd`, `arte-fonte/figurantes.py`) |
| 3. Coisas que balançam | só o varal de luzinha | toalha xadrez, cortina de fita na porta, 5 roupas no varal, 3 cordões de bandeirinha (`cenario/panos.gd`) |
| 4. Luz do balcão | brilho das lâmpadas (fora do lugar: corrigido) | lâmpada amarela no balcão e neon GELADA. Só ali |
| 5. Tom de cor | por hora, mas o bar ficava frio à noite | bar quente à noite; `M.clima("tensao")` esfria no aviso de despejo, sargento, Brutão e carnê, e volta sozinho |

**Regras dos fregueses:** são só cenário, sem colisão nem conversa. Quem tem nome tem a vez: se chega no lugar ou ficaria tapado, o figurante sai. Chegam aos poucos: 2 de manhã, 4 à tarde, 8 à noite.

**Peso:** com `PointLight2D` o bar perdia cerca de um terço dos quadros no teste em navegador sem placa de vídeo. Trocado por brilho somado: ficou igual a antes, dentro da variação da medida. Não usar luz calculada.

**Também corrigido:** vassoura da Dona Jurema tinha cerda nas duas pontas (aviso do André). Agora cerda só em cima, como no retrato (`arte-fonte/vassoura_jurema.py`).

**Ver em qualquer hora:** `?cena=cenario&mapa=bar|rua&min=1200&x=192&y=300&clima=tensao`.

**Link de teste:** https://boteco-simulator-teste.vercel.app (projeto `boteco-simulator-teste`, ramo `teste-publico`). Contador por visita: `/` abriu, `/carregou`, `/jogou`, `/lugar-rua`, `/lugar-bar`, `/lugar-oficina`, `/lugar-casa`. Com `?semconta` não conta. Atualizar: exportar `WebArtifact`, `pacote_sons.gd`, `tools_teste/monta_vercel_teste.py`, enviar pro ramo.

## Pendências
- Testar em Android de verdade (peso e legibilidade).
- De lado, a cerda da vassoura da Jurema ainda passa na frente do rosto em alguns passos (já era assim).
- Figurante fica meio transparente quando o jogador para no mesmo lugar.
- Juntar este ramo ao jogo principal e à versão de venda depois da aprovação.
