# Pacote de melhorias (27/12/2026)

Pedido do André: vassourada no jogo, Fiado igual ao retrato, versão de PC, acabamentos, menos cartão de texto, narrador durante o jogo e minigames da Cotinha, do Cícero e do Rubão. Sem versão em inglês. Nome, logo e capas não mudam até ele aprovar.

## Entrou
- **Olho na janela (Dona Cotinha, de quarta em diante, uma vez por dia).** Segurar abre a cortina, binóculo em quem fala, soltar quando olham. O que não se ouve ela inventa. 9 pedaços, ganha com 6. Três desfechos.
  - Atualizado às 21h: o que se perde a Cotinha ENTENDE ERRADO (telefone sem fio, soa parecido); o certo aparece riscado. 9 conversas. Ouvir uma conversa inteira dá uma fofoca verdadeira garantida pra usar na rádio.
  - Regra do André (22h54): o errado tem que soar parecido e ser fofoca de bairro que PODERIA ser verdade, só mais absurda. Sem devaneio (NASA, múmia).
  - 23h: ela lê o bilhete em voz alta. As 72 misturas possíveis estão gravadas.
- **Laço do Cícero (bico, uma vez por dia).** Girar carrega, soltar joga, deslizar puxa. R$ 2,50 por bicho (hipótese). Laçar o Fiado conta contra.
- **Passinho do Rubão.** Memória com 5 gestos, no lugar da dança do Rubão. A dança do flashback do Naldo continua como era.
- **Narrador** nas viradas de turno (terça a domingo) e nas trocas de personagem.
- **Teatrinho** (`scripts/ui/teatrinho.gd`): cartão de desfecho sem ilustração ganha ceninha animada, montada a partir do próprio texto.
- **Mutirão:** o vizinho fala antes de entregar a melhoria. **Goleiro:** a torcida zoa junto com o Genivaldo.
- **Osvaldo raspado, Nalva e Rosimeire** com sprite inteiro no mapa. **Fiado** igual ao retrato.
- **Versão de PC** (`scripts/pc.gd`): liga sozinha fora da web; na web só com `?pc=1`. Troca instruções, some com o analógico e mostra as teclas. F11 tela cheia. Presets `Windows` e `Linux`.

## Testado
Regressão automática, emulação de celular no navegador, mouse e teclado no navegador e o executável de Linux. **Não testado:** celular de verdade, Windows de verdade, vozes de ouvido.

## Pendências
- André ouvir as vozes novas (lista em `VOZES-IDS.txt`), principalmente a da Nalva.
- RESOLVIDO: no PC o narrador (balcão) e o Vardeci têm gravação própria, com mouse.

## Revisão independente (27/12) e o que mudou
- Laço: soltar com o aro em cima agora acerta (antes a galinha rápida andava e o laço errava). Aro só fica verde se for pegar galinha, nunca o Fiado.
- Passinho: segurar não conta antes de ser ensinado, deslize curto vale, sair do app não tira vida, Rubão não repete a mesma fala.
- Janela: pular o bilhete cala a Cotinha; a cortina fecha se o app perde o foco.
- Teatrinho: palavra inteira, ignora frase negada, sem festa em velório, finais com cena fixa, sem a Dona Zuleide.
- Regressão com 0 falhas e duas semanas inteiras jogadas pelo robô com 0 erros.
- RESOLVIDO: as três trocas de personagem da demo têm voz do narrador.

## Cotinha em tamanho certo e animada (28/12/2026, pedido do André)
Ela estava pequena (132 px) e era o retrato balançando. Agora ocupa 78% da altura, na esquerda da janela, com folha própria `assets/ui/minigames/janela/cotinha.png` (8 colunas de 256): parada, falando, escutando com a mão na orelha, susto, assobio de disfarce e gargalhada (só visual, sem risada gravada). Feita no PixelLab (`animate_image_pixminimax`) a partir do retrato aprovado; a 2ª metade do susto foi descartada (terceiro braço).
Quem conversa na rua veio pro centro, os balões passam por cima da moldura e o bilhete se ajusta à largura da tela.
PENDÊNCIA: a captura 11 da Steam mostra a Cotinha antiga; refazer. PixelLab: gerações do plano acabaram, renovam em 16/01/2027 (sobram bônus diário e US$ 4,11).
