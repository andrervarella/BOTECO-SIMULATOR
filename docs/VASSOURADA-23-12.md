# Vassourada no Naldo (23/12/2026)

**2ª versão.** A 1ª (ilustração animada + tocar no ritmo) foi reprovada pelo André e saiu.

- **Código:** `game/scripts/minigames/vassourada.gd`. Fundo: `ui/minigames/vassourada_bg.png` (PixelLab 6decd814, 25 gerações). Bonecos e objetos: os que o jogo já tinha.
- **Como joga:** arrastar o dedo corre com o Osvaldo; perto do Naldo ele bate sozinho e o Naldo voa pro lado contrário (mais longe se vier embalado). Mandar ele pela porta 3 vezes antes de a música acabar (14 s cantando no microfone).
- **Uma novidade por rodada:** 1ª salão vazio; 2ª mesas (rebate e quebra a cerveja); 3ª o Fiado atravessa e faz tropeçar.
- **Onde entra:** "chato do bar" do Osvaldo, opção "Na vassoura!", só com o Naldo. Também no menu Minigames (teste).
- **Vozes:** só gravações oficiais existentes (naldo: escondido, coracao, disco; osvaldo: vassoura, v19_04).
- **Testes:** regressão com robô (parado perde; quem se posiciona ganha em ~16 s) e arrasto por toque no Chrome em tamanho de celular.

## Pendências
- Não testado em Android de verdade; velocidade, força e tempo da música são hipótese.
- Mesa quebrada ainda não desconta dinheiro na história.
