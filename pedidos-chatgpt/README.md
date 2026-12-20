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
| 03 | PEDIDOS-LOTE-03.md | retratos (Vardeci e Zé Maria já feitos no PixelLab) + cenas (pagode com feijoada, vaneirão das tias, Casa das Primas, obra que nunca termina) + 2 finais da meta "Salve o bar" (07 bar salvo, 08 Beto Celulares & Capinhas) | **pendente** |
| 02 | PEDIDOS-LOTE-02.md | 12 ilustrações de desfecho e finais da semana | concluído em 18/12 (2 pelo ChatGPT, 10 pelo Claude no PixelLab); já no jogo |
| 01 | PEDIDOS-LOTE-01.md | 11 retratos + 9 ilustrações de desfecho + 2 cartões | entregue 22/22; integrado no jogo em 18/12 pelo Claude (marcas removidas: louros da camisa do Beto e emblema do Del Rey; boneco do Beto recolorido para polo verde e boné bege, conforme a ficha) |


**Entrega:** [ENTREGA-LOTE-01.md](ENTREGA-LOTE-01.md) — links do Drive, ZIP e mapeamento dos arquivos para o Godot.
