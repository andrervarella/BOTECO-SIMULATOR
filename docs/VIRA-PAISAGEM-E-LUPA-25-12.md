# Lupa do Tico e Vira paisagem (25/12/2026)

Pedidos do André. Valores são hipóteses testáveis.

## Lupa do Tico (`scripts/minigames/lupa.gd`)
- Inspiração: Probably Stolen (conferir a mercadoria com a lupa antes de pagar).
- Entra na pechincha como a escolha "Conferir com a lupa" (uma vez por bagulho). Não gasta rodada da pechincha.
- 7 bagulhos, cada um com 3 papéis que desmentem o Tico e 2 que estão certos. Cada furo derruba o preço para 75%. Apontar coisa certa tira 5 s de paciência; no segundo erro ele guarda o bagulho.
- Recusar depois de achar 2 furos ou mais: vira fofoca (+6 de fofoca). Se ele oferecer o mesmo bagulho de novo, o preço já começa baixo.
- "Pago cinquentão" some do menu quando ele já pede menos de cinquenta.
- 31 falas do Tico na voz aprovada (`vox/tico/lp_*`). Arte: PixelLab (`assets/ui/minigames/lupa/`).

## Vira paisagem (`scripts/minigames/pensao.gd`, substitui o esconde-esconde do sargento)
- 1ª volta: só o disfarce + mosca (não dá para perder). 2ª: lugar + espirro + grito de truco. 3ª: pose + caramelo + copo quebrado.
- 5,2 s por escolha (8 s na primeira). Acabou o tempo, pega o que tinha.
- Desconfiança inicial: 6 combinando, 52 sem combinar, +20 com pose errada. Coceira perdida +36, tocar fora da hora +22, segurar -8, distração -28.
- Deu certo: quepe pendurado em você. Deu errado: vela no santo (ou senta na cadeira, puxa a cordinha, mexe na camisa) e o disfarce grita. O texto final muda conforme o disfarce.
- 18 falas novas: `vox/moreira/pz_*` (mesma receita de voz do sargento) e `vox/adilson/pz_*`. Arte: PixelLab (`assets/ui/minigames/paisagem/`).
- Saíram as falas do engradado (`adilson/pe00`, `moreira/sg5`), que não têm mais cena.
