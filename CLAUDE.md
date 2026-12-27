# Diretrizes de desenvolvimento — BOTECO SIMULATOR
- Leia README e todos os documentos antes de propor mudanças. Preserve distinção entre decisões aprovadas e hipóteses.
- A direção é uma campanha única com três protagonistas; trocas involuntárias contextuais, nunca aleatórias por tempo. Não retorne ao modelo de três campanhas independentes.
- Ambientação: Brasil real reconhecível por brasileiros, bairros e comércio cotidiano; nada de Brasil genérico turístico.
- Humor adulto e popular com fala regional autêntica. Use palavras naturais, palavrões no contexto, interrupções e subtexto. Personagens devem ter personalidade, responsabilidades e contradições; não reduzir regiões a bordões.
- Todos os personagens precisam ser visualmente distintos, inclusive em silhueta, rosto, postura e vistas traseiras. Não padronizar corpos nem apenas trocar roupas/cores. Fichas revisadas prevalecem sobre concept art antiga.
- O usuário aprova direção criativa; ChatGPT consolida pesquisa, roteiro, game design e referências; Claude analisa e desenvolve; PixelLab gera sprites e animações. Godot 4 e Android/Steam são direção inicial, não compromisso de escopo.
- **Decisão atual do diretor: implementação do primeiro protótipo jogável autorizada.** Leia docs/PROMPT-CLAUDE.md, faça análise breve e desenvolva o vertical slice nesta sessão. Não aguarde outra aprovação para decisões reversíveis do slice. XP, curva, escopo e duração são hipóteses testáveis; registre valores. Não expandir para o jogo completo nem publicar lançamento comercial.
- Não copie personagens reais, assets de jogos alheios, músicas, letras ou piadas completas; referências culturais servem para criar personagens originais.

- Comece por docs/LEIA-PRIMEIRO-CLAUDE.md. Inspecione as imagens de todas as pastas de assets/referencias e leia MAPA-E-CENARIOS, UI-UX, ASSETS-E-PIPELINE e manifesto-assets.csv. Mapa, UI e escala são propostas. Primeiro protótipo com rua, bar e oficina; não produzir todo o catálogo antes do slice.

- Priorize uma demo testável em Android/celular via Web, quando exportação e hospedagem forem viáveis; entregue build ou projeto executável com instruções se houver impedimento. Registre testes reais. Preferir branch prototype/vertical-slice, código em game/ e preservar documentos e imagens do main.


## Pedidos pendentes do dono (26/12/2026)
`pedidos-do-dono/2026-12-26_ideias_gamedev_juan.md`: FEITO em 27/12. Capas da Steam em camadas: `steam/CAPAS_STEAM.md` (o ChatGPT gera as camadas; esta conversa monta as 10 imagens).

## Aprendizados de game dev (ler antes de trabalhar)
Antes de mexer neste jogo, ler `aprendizados/RECOMENDACOES-DESTE-JOGO.md` (o que aplicar aqui, em ordem de prioridade) e `aprendizados/APRENDIZADOS-GAME-DEV.md` (base completa de 20/12/2026: sensação de jogo, design, pixel art, chefes, recompensas, método com IA e venda). Aplicar uma recomendação por entrega, testada no Android, e registrar no arquivo de decisões do jogo o que foi aplicado ou por que não.

## Nada com cara de foto (27/12/2026, regra do dono)
Todo minigame e toda cena nasce com personagem e cenário vivos: quem fala mexe a boca e gesticula, o fundo tem gente, bicho, pano e luz se mexendo. Usar `Vivo` (`game/scripts/minigames/vivo.gd`). Ver `docs/CENARIO-VIVO-E-NOVO-JOGO-27-12.md`.

## Dona Zuleide congelada (27/12/2026, regra do dono)
A voz dela foi apagada do ElevenLabs. **Nada novo com a Zuleide:** nem fala, cena, missão, minigame ou papel na história. Não recriar a voz nem usar outra no lugar.
O que já existe continua como está (previsão do dia, búzios, balcão, vaneirão das tias e citações de outros personagens), com os áudios já gravados. Não apagar nem trocar esses arquivos: não dá para gravar de novo.
Se uma ideia antiga pedir algo novo dela, cancelar ou passar para outro personagem com voz ativa. Detalhes no fim de `docs/VOZES-IDS.txt`.
