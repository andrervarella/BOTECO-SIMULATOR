# Letras maiores e primeiros 10 minutos (23/12/2026)

Pedido do André: letrinhas dos cartões maiores e com destaque; prender mais o jogador nos primeiros 10 minutos (humor, dinâmica, ação); usar PixelLab.

## Letras
- Nada abaixo de 13. Cartão de desfecho: texto 17 (era 13), a tirada final sai separada, 19 e amarela (`UiTheme.arremate`), pontos 15 em duas colunas. Texto comprido encolhe até caber.
- Também maiores: avisos, capítulo, troca de personagem, primeira vez, nível, jornal, zap, caderneta, menus e textos dentro dos minigames.
- Avisos que repetiam o cartão não aparecem mais; faixa de nível/fama não cobre o cartão.

## Primeiros 10 minutos
1. **Cueca da sorte** (`abre_cena.gd corre`, passo `a1_cueca`): o Fiado rouba, foge 3 vezes, a cueca cai no chapéu do Nelsinho e puxa a conversa. Volta com o Osvaldo no bar e na antena do Del Rey no fim do dia.
2. **Cerveja na cabeça** (`minigames/equilibra.gd`): troca as 3 viagens a pé. 1ª viagem só equilíbrio, 2ª buraco e Fiado, 3ª Genivaldo. Garrafa inteira dá +R$ 5, muito caco tira R$ 5. "Meter o louco" vira uma viagem só com três: agora é habilidade, não sorteio.
3. **Oficina**: o BUM explode na tela; desconfiômetro do Beto; revirar os cantos joga coisa pra fora (e baratas); instrução errada do conserto removida.
4. **Gancho**: o Beto de olho no bar ("bela loja de capinha") já na segunda.
5. Seta do primeiro dia aponta a porta certa. Menu "Minigames (teste)" joga qualquer minigame solto.

## Medição
Robô: ao acaso 6/12 semanas salvas, cuida 6/6, larga 0/6. Equilibra: largar o dedo 4/36, dedo sempre na tela 30/36.

## Revisão por outro agente
12 achados, todos corrigidos (mapa travava a perseguição; sair pro menu quebrava a abertura; dedo preso perdia o controle; valor falado x valor pago; Beto falando depois de ir embora, etc.).

## Pendências
- Nada testado em Android de verdade; vozes novas (16) conferidas só por medição. Dificuldade do equilibra é hipótese.
- Arte PixelLab: objeto b44e6b0a (fx_*), fundo a40b8929, Adilson 5b9f935f animação carrega_loop, música 03dc4abc.
