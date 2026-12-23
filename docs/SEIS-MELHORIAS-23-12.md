# As seis melhorias (23/12/2026)

Pedido do André ("Faça 1, 2, 3, 4, 5 e 6") a partir da análise de 22/12. Valores são hipóteses testáveis.

1. **Cena no lugar de texto** (`semana/palco.gd`, `cenas_louco.gd`): os 6 "mete o louco" do bar (Firmino, Gumercindo, Genivaldo, Naldo, Beto, Nelsinho), "fogo!", caderneta na mesa, lata cantada, vassourada, corrida com o Jurandir, gol imaginário, Hércules dos engradados e sacudir o Nelsinho acontecem na tela, com final bom e ruim diferentes. O cartão depois ficou curto. No robô (`M.auto`) as cenas não rodam: os números não mudam.
2. **Primeiros minutos** (`semana/abre_cena.gd`): ônibus cospe o Adilson e a mala; o Fiado "batiza" a mala; primeira ação do jogador é buscar a mala (passo novo `a1_mala`) e ganhar R$ 2 e um recado da ex. Conversa do Nelsinho de 10 para 6 falas. Terça: o Beto cola o aviso e o Osvaldo corre com ele no chinelo, ao vivo.
3. **Escolhas que voltam** (`semana/volta.gd`): 12 retornos, no máximo 1 por turno, com faixa "LEMBRA DISSO?". A bicicleta não é da Dona Jurema (ela nem sabe andar): prepara o Uélinton cobrar no domingo. 8 falas gravadas nas vozes aprovadas (`vl_*`).
4. **Dinheiro**: antes, 16 de 20 semanas ao acaso salvavam o bar. Agora: boleto da noite (metade do que passa de R$ 40 no caixa do Osvaldo), mutirão R$ 2/3/5, vaquinha só se faltar até R$ 40, e sexta o Fiado foge com a lata (dá pra recuperar). Ver medição abaixo.
5. **Bairro vivo** (`semana/luzes.gd`, `vida.gd`): poste (um com mau contato), letreiro, vitrine, TV, jukebox e varal brilhando à noite; trigêmeos do Tonhão jogando bola (e a bolada pega em você), pombos que voam, frases curtas do povo, Dona Jurema atrás do Nelsinho.
6. **Peso**: o que baixa antes de abrir caiu de 54 MB para 20,5 MB. Vozes e músicas (32 MB) vêm em segundo plano (`tools/pacote_sons.gd`, `audio.gd`); se não chegarem, o jogo segue sem elas.

**Defeito antigo corrigido:** tocar em cima da caixa de diálogo não avançava a fala (só fora dela).

## Medição do dinheiro (robô)
`--autotest=N` (acaso), `--jeito=cuida`, `--jeito=larga`. Com boleto de 0,45: acaso 13/24, cuida 24/24, larga 0/24. Com 0,6: acaso 10/24, cuida 24/24. Valor usado: 0,5 (acaso 4/12 na conferência final).

## Pendências
- Não testado em Android de verdade; fluidez das luzes e das cenas precisa ser sentida lá.
- 8 falas novas conferidas só por timbre, não ouvidas nem transcritas.
- (Feito em 22/12 à noite: Dona Jurema e trigêmeos com voz derivada, ver VOZES-IDS.txt.) Quem volta com "*" (cliente, chato) fala só por texto.
- Desfechos antigos fora desta lista ainda são só cartão.
- Exportar o preset "Web"/"Android" continua com tudo num pacote só.
