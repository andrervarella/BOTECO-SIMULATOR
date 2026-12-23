# Flow: missão limpa, vantagens de nível e Mutirão da Lata (22/12/2026)

Pedido do André: pegar o que os jogos de fazendinha (Township, Hay Day) fazem bem no flow e costurar na história. Ele deixou as escolhas com o Claude.
Valores são hipóteses testáveis.

## O que entrou
1. **Um objetivo por vez** no painel: desenho, frase curta, prêmio e bolinhas de ação que sobram. O parágrafo antigo foi pro MENU > Missão.
2. **Balão do objetivo** em cima de quem procurar; fora da tela encosta na beirada e aponta o caminho (inclusive a porta certa).
3. **Todo nível libera uma vantagem** (`semana/vantagens.gd`): chance em teste, desconto, minigame mais fácil, aposta de R$ 50, +1 ação, barriga, ressaca, caixa. Nunca tranca piada, personagem nem história. Cartão de comemoração mostra o que abriu e o que vem.
4. **Mutirão da Lata** (`semana/mutirao.gd`): o Osvaldo pendura um papelão ao lado da lata "Salve o Bar". De quarta a domingo, 1 bico para cada um (Adilson de manhã, Tonhão de tarde, Osvaldo de noite), usando ações que já existiam. Paga R$ 3, 5 e 7 na lata. Uma troca de papel por dia.
5. **Bar evoluindo**: os três cumpridos no mesmo dia = um vizinho doa uma melhoria que aparece no bar (varal da Cotinha, ventilador do Tonhão, TV do Nelsinho, jukebox do Bira, letreiro "BOTECO DO OSVARDO" do Vardeci). Cada uma rende +R$ 3 por noite.

## O que ficou de fora de propósito
Espera de horas, moeda premium, muitos ícones na tela, ranking.

## Cenas de teste (web)
`?cena=mutirao`, `mutirao2`, `nivelcard`, `melhoria`, `barcheio`, `ruamissao`

## Pendências
- Sentir o ritmo no Android: R$ 15 por dia na lata pode estar fácil ou difícil.
- Falas de voz dos vizinhos na entrega das melhorias (hoje só texto).
