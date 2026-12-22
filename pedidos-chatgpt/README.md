# Pedidos de imagem para o ChatGPT

Esta pasta é a ponte de imagens do BOTECO SIMULATOR.

**Como funciona**
1. O Claude escreve aqui os pedidos que faltam, com prompts prontos e os caminhos das referências no repositório.
2. O André pede ao ChatGPT: "leia a pasta `pedidos-chatgpt` do repositório BOTECO-SIMULATOR e gere o lote pendente".
3. O ChatGPT gera **um pedido por vez**, salva cada imagem no Google Drive, na pasta `BOTECO SIMULATOR / imagens do ChatGPT / lote-01`, com o **nome exato** pedido, e marca o pedido como feito na tabela abaixo.
4. O André avisa o Claude, que confere a coerência (rosto, roupa, escala) e integra no jogo.

**Instruções para o ChatGPT**
- Siga cada prompt como está. Não troque rosto, idade, roupa nem cores dos personagens.
- Se uma referência não abrir, pare e avise o André em vez de inventar.
- Não escreva texto dentro das imagens, a não ser que o pedido mande.

## Status

| Lote | Arquivo | Itens | Status |
|---|---|---|---|
| 04 | README.md (abaixo) | foto do time Unidos do Fiado (1 imagem) | entregue no Drive em 22/12/2026; no jogo desde 22/12 |
| 03 | PEDIDOS-LOTE-03.md | retratos + cenas + 2 finais | resolvido pelo Claude no PixelLab em 20/12 (finais e pagode novos; Primas e obra já tinham arte; vaneirão guardado em marketing/artes-extras). Não precisa gerar no ChatGPT. |
| 02 | PEDIDOS-LOTE-02.md | 12 ilustrações de desfecho e finais da semana | concluído em 18/12 (2 pelo ChatGPT, 10 pelo Claude no PixelLab); já no jogo |
| 01 | PEDIDOS-LOTE-01.md | 11 retratos + 9 ilustrações de desfecho + 2 cartões | entregue 22/22; integrado no jogo em 18/12 pelo Claude (marcas removidas: louros da camisa do Beto e emblema do Del Rey; boneco do Beto recolorido para polo verde e boné bege, conforme a ficha) |


**Entrega:** [ENTREGA-LOTE-01.md](ENTREGA-LOTE-01.md) — links do Drive, ZIP e mapeamento dos arquivos para o Godot.

## Lote 04 (20/12) — foto do time (entregue)

**Entrega do lote 04:** [ENTREGA-LOTE-04.md](ENTREGA-LOTE-04.md)

**Contexto:** aparece na abertura do jogo de domingo, semifinal da Copa do Buracão, enquanto o narrador apresenta o Unidos do Fiado.

**Referências no repo:** `game/assets/ui/cenas/campo_varzea.png` (campo e estilo), `game/assets/portraits/lourival.png`, `genivaldo.png`, `adilson.png`, `tonhao.png`, `osvaldo.png`, `firmino.png`.

```
Pixel art, 688x384, mesmo estilo e paleta de game/assets/ui/cenas/campo_varzea.png. Foto posada de time de futebol de várzea brasileiro no campo de terra: duas fileiras (cinco em pé, quatro agachados), uniforme amarelo desbotado sem escudo e sem marca, cada um com meião diferente. Na fileira de trás o técnico Seu Lourival de agasalho verde e apito; o Tonhão de boné; o Seu Osvaldo de avental por cima da camisa. Agachados: o Adilson magro de bigode, o Seu Firmino de boné vermelho, e o Genivaldo de luva de goleiro na mão errada segurando uma latinha, olhando pro lado errado. Um vira-lata caramelo deitado na frente com a bola. Fim de tarde, muro de tijolo ao fundo. Sem texto, sem logotipos, sem marcas.
```
Nome do arquivo: `time_unidos.png` (688x384). Salvar no Drive em `BOTECO SIMULATOR / imagens do ChatGPT / lote-04`; o Claude coloca em `game/assets/ui/cenas/time_unidos.png`.

**Parte de dentro da casa do Adilson (22/12):** não precisa do ChatGPT. É mapa de cima, igual ao bar e à oficina, e o Claude faz no PixelLab.
