# Relatório do protótipo — vertical slice (versão de teste)

Branch: `prototype/vertical-slice` • Código: `game/` • Data: 18/12/2026

## Onde jogar
- Web: https://claude.ai/artifact/2eoytSjURq6QSUQYi5g9Dh (link privado; a mesma build está na branch `gh-pages`)
- APK de teste: https://github.com/andrervarella/BOTECO-SIMULATOR/raw/gh-pages/BotecoSimulator-teste.apk

## 1. Análise crítica inicial (o que mudou no plano e por quê)
- **Referências antigas incoerentes:** nas imagens de `ambientacao/`, o Adilson aparece gordo e de bigode grosso, diferente da ficha revisada (alto e magro). Usei só as fichas revisadas.
- **Nomes reais em mockups:** as imagens de ambientação e de HUD trazem nomes de pessoas reais ("Joaquim Teixeira", "Leno Brega") e marcas de cerveja. Nada disso entrou no jogo; os NPCs são os das fichas, e as garrafas e letreiros não têm marca.
- **Placas dos mockups:** "Boteco Simulator" e "Oficina do Tonhão" foram trocadas por **Bar do Osvaldo** e **Oficina Deus Dará**, como pede o índice de referências.
- **Carro vermelho na fachada da oficina:** a arte gerada mostrava um carro vermelho dentro da oficina, o que confundiria com o Del Rey (bege). Pintei esse trecho de escuro.
- **Escala:** o PixelLab desenha todo mundo com a mesma altura. Corrigi a escala no jogo seguindo as fichas: Adilson 1,00; Genivaldo 1,06; Tonhão 0,86; Gumercindo 0,87; Firmino 0,88.
- **Escopo:** 2 minigames, conforme o GAME-DESIGN. O truco está completo e é o desafio final. O conserto e o atendimento são as atividades de profissão. A sinuca ficou para a próxima versão (a mesa existe, mas só tem uma fala).

## 2. O que foi implementado
- **Mapas:** rua principal (bar, oficina, mercearia, casa, praça, ponto de ônibus), interior do bar e interior da oficina.
- **História (cerca de 15 a 20 min):**
  1. *Adilson* chega de ônibus. O Nelsinho empresta a bicicleta. Adilson carrega engradados (bico) para o Osvaldo e cobra o Tonhão.
  2. *Tonhão* (troca automática) atende o Beto do Rolo: escolhe desculpas, verdade ou "leva assim mesmo". Depois procura a chave 13 (que pode estar com o Fiado) e abre o distribuidor do Del Rey. Descobre que a bobina está penhorada no bar.
  3. *Seu Osvaldo* (troca automática) atende os fregueses, decide a dívida do Tonhão (receber, trocar pelo conserto do freezer, jogar na conta do Adilson ou segurar a bobina) e cobra os caloteiros.
  4. *Adilson* volta à noite. Truco contra o Seu Firmino, Del Rey ligando, tela de resumo e **modo livre** (dirigir o Del Rey, revanche no truco).
- **Consequências cruzadas (exemplos):** o METE O LOUCO do Adilson faz o Fiado fugir com a chave, e o Tonhão precisa trocá-la pelo pão com mortadela. Cobrar com DUVIDO! faz o Tonhão prometer o carro "pra hoje". A dedicatória na rádio volta no final. O BOTA PILHA do Osvaldo põe R$ 85 na conta do Adilson. Segurar a bobina faz dela o prêmio do truco.
- **Sistemas:** XP e níveis por protagonista, atributo que sobe com o nível e muda o jogo (Lábia → chance do DUVIDO!, Gambiarra → faixa do conserto, Paciência → tempo do freguês), dinheiro, reputação, inventário, caderneta de fiado, conquistas, relógio com luz de tarde e noite, save automático, diário de decisões.
- **Interface:** título, HUD compacto, diálogo com retrato e escolhas coloridas, cartão "Agora: ...", pausa (Missão, Habilidades, Inventário, Caderneta, Opções) e tela final. Controles de toque: analógico à esquerda e dois botões à direita.
- **Arte e áudio (gerados nesta sessão):** 10 personagens + Fiado no PixelLab, com caminhada em 4 direções. Bar e oficina como salas do PixelLab; fachadas, Del Rey, picapes, bicicleta e objetos do PixelLab. 4 músicas (rua, bar, oficina, truco) e 18 efeitos no PixelLab. **Vozes caricatas**: 10 vozes novas desenhadas no ElevenLabs (com a idade de cada ficha), 3 a 6 falas curtas por personagem. Os diálogos continuam escritos.

## 3. Testes realizados (reais)
- **Teste automático de ponta a ponta** (`--autotest`): 19 sementes rodadas, todas do início ao modo livre, **0 erros de script**, nenhum beco sem saída. As escolhas são aleatórias. Os caminhos cobertos incluem as 4 decisões do Osvaldo, as 3 do Tonhão com o Beto, cobranças com sucesso e falha, truco ganho e perdido, e os desvios da chave com o Fiado.
- **Build Web no Chrome** (headless, viewport de celular 844×390, toque): título, abertura, rua, bar, oficina, truco (jogar carta e pedir TRUCO por toque, IA respondendo), atendimento (toque nos itens), conserto, escolhas e modo livre com o Del Rey. Os bugs encontrados foram corrigidos e testados de novo: layout da interface com tamanho zero, símbolos ★/▼ sem fonte, Gumercindo escondido atrás do banco, interiores fora de centro, retrato do Firmino em branco no truco e cartas sobrepostas na mesa.
- **APK:** exportado e assinado (assinatura v2 verificada com `apksigtool verify`). **Não foi instalado em aparelho real** (não há emulador aqui).
- **Não testado:** desempenho em Android intermediário real, áudio no navegador do celular, teclado físico no Android.

## 4. Balanceamento (hipóteses para playtest)
| Item | Valor |
|---|---|
| Curva de níveis (XP acumulado) | Nv2 100 • Nv3 250 • Nv4 450 • Nv5 700 • Nv6 1000 |
| Adilson | bicicleta 20–30, engradado 15 ×3, bico 30, cobrança 20–50, conselho 20–35, rádio 15–30, truco 120 (vitória) / 60 (derrota), Del Rey 100 → **chega ao nível 3** |
| Tonhão | Beto 20–70, chave 40, distribuidor 50–80, freezer 30 → **nível 2** |
| Osvaldo | atendimento 15 por acerto (+30 se 5/5), dívida 25–45, cobrança 15–30 → **nível 2** |
| DUVIDO! | chance = 35% + 10% × Lábia (começa em 55%) |
| Desculpas | desconfiança inicial 20 (35 se houve o BUM); nova desculpa +16–26; repetir o tipo +45; marra reduz; 100 = cliente vai embora |
| Conserto | faixa verde = 12% + 3% × Gambiarra; 3 acertos em 6 tentativas |
| Atendimento | tempo = 5 s + 0,6 s × Paciência; 5 pedidos em gíria |
| Truco | partida até 6 pontos (no jogo real é 12; reduzido para caber no slice); IA blefa 10% (25% se provocada com BOTA PILHA) |

## 5. Limitações conhecidas
- Truco sem "mão de onze" e sem carta coberta. Partida até 6 pontos.
- Sinuca: só a mesa no cenário.
- O Fiado (cachorro) não tem animação de caminhada, só giro de direção.
- Mapa e minimapa completos ainda não existem (o objetivo aparece no HUD).
- O link Web carrega cerca de 50 MB na primeira vez (o motor Godot na Web é pesado). No celular, use Wi-Fi.
- APK de teste assinado com chave própria de teste. O Android pede para permitir "fontes desconhecidas".
- As vozes foram escolhidas por análise de grave e rouquidão, sem audição humana. Vale você ouvir e me dizer quais trocar.

## 6. Pendências e sugestões para a próxima versão
Atualização 18/12/2026 (noite):
- Feito: item 1 (vozes aprovadas e fixas, ver VOZES-IDS.txt), item 2 (sinuca), item 3 (truco até 12 com mão de onze), parte do item 4 (Fiado com caminhada animada), 3 minigames novos do cotidiano (baile, brasa, caminho de casa) com cenário próprio do PixelLab.
- Continua pendente: casa do Adilson (5), minimapa e diário de missões (6), Diretor de Resenha completo (7), teste em Android real feito por pessoa (8).

1. Ouvir as vozes e trocar as que não combinarem (as vozes ficam salvas no ElevenLabs com o nome "BOTECO - …").
2. Sinuca simplificada (mira e força) como 3º minigame, com a Patrícia do Depósito.
3. Truco até 12 pontos com mão de onze, como opção.
4. Animação de caminhada do Fiado e animações de ação: conserto, servir e bater na mesa.
5. Casa do Adilson (P1) com o telefonema da ex e o ponto de save.
6. Minimapa e diário de missões com os três protagonistas.
7. Sistema "Diretor de Resenha": fofoca da rádio repercutindo em mais missões.
8. Teste em aparelho Android real: tamanho dos botões, desempenho, áudio.
