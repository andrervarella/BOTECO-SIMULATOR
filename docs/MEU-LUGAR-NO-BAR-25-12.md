# Meu Lugar no Bar (25/12/2026)
Pedido do André: status por tempo de jogo, engraçado, sem prêmio em dinheiro.

- **O que é:** quanto mais tempo de boteco, melhor o lugar cativo do jogador no bar (engradado, banquinho, cadeira remendada... até a estátua). O móvel aparece no bar e troca sozinho.
- **Níveis (hipótese testável):** 10 min, 30 min, 1h, 2h, 3h, 5h, 8h, 12h, 16h, 20h. Tabela em `game/scripts/semana/lugar.gd`.
- **Só status:** não dá dinheiro, XP nem vantagem.
- **Conta só jogando:** 45 s sem toque e o relógio para; tela de título não conta; cenas e minigames contam.
- **Não se perde:** fica em arquivo próprio, jogo novo não apaga, nunca cai de nível.
- **Onde aparece:** cartão ao subir (espera a cena acabar), móvel no bar (ação "Meu lugar"), topo da Ficha e cartão "EU VIREI".
- **Pausa saudável:** com 2 h direto, o Osvaldo manda a pessoa jantar.
- **Pendências:** falas com voz comentando o lugar (créditos do ElevenLabs voltam em 11/01); teste em celular de verdade.
- Arte: PixelLab. Teste visual: `?cena=lugar&min=65`, `lugarcard`, `lugarficha`.
