# Vassourada no Naldo (23/12/2026)

Minigame novo: o Osvaldo expulsa o Naldo do bar. A ilustração `endings/desfecho_vassoura.jpg` é a própria tela.

- **Código:** `game/scripts/minigames/vassourada.gd`; a cena se mexe pelo shader `game/assets/shaders/vassourada.gdshader` (sem vídeo pesado).
- **Como joga:** tocar quando o anel encosta na tampinha. 1º só o Naldo; depois do 3º acerto aparecem Fiado e mesa (não bater); depois do 7º acelera. 10 acertos ganha, 4 erros perde.
- **Onde entra:** "chato do bar" do Osvaldo, opção "Na vassoura!", só quando o chato é o Naldo. Também no menu Minigames (teste).
- **Vozes:** só gravações oficiais que já existiam (naldo: escondido, coracao, disco; osvaldo: vassoura, v19_04). Nada gerado.
- **Vídeo opcional:** se existir `game/assets/video/vassourada_fim.ogv`, ele toca na vitória no lugar da cena em código.
- **Testes:** regressão com 3 jogadores robô (parado perde, no ritmo ganha, martelando o dedo perde).

## Pendências
- Não testado em Android de verdade; tolerância do toque (0,17 s) é hipótese.
- Vídeo do vidIQ ainda não foi conferido nem colocado.
