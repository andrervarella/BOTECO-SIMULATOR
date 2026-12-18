# Mapa e fichas de cenário — proposta de produção

**Status:** layout proposto para validação do diretor e do Claude; conceito visual, não mapa final de colisão. A cidade é fictícia e não representa um bairro específico. O recorte inicial deve caber em um quarteirão pequeno, com bar e oficina como polos da história. O nome "Santa Rita do Brejo" continua apenas candidato.

## Geografia, acesso e legibilidade

- Câmera 2D elevada em 3/4, pouco vertical; ruas com eixos legíveis, fachadas visíveis e profundidade por ordenação no eixo Y. Evitar perspectiva isométrica diamante se ela dificultar leitura e controles.
- A rua principal conecta diretamente bar, oficina, casa alugada, praça e mercearia. Bar e oficina estão do mesmo lado da rua, próximos o bastante para Osvaldo chamar Tonhão ou Adilson a pé. Atravessar em pontos claros. Entradas evidentes; placa e silhueta diferentes por comércio.
- MVP: rua, bar e oficina com interiores jogáveis. Casa, praça e mercearia em versão compacta, se necessárias à abertura e ao loop; caso contrário, fachadas e portas fechadas até a próxima fase. Demais áreas na periferia são backlog, sem prometer que estarão acessíveis na versão inicial.
- Transição interior/exterior por portas e pontos de entrada; não criar labirintos ou longos deslocamentos. A câmera para em limites de mapa, e interiores não escondem o personagem atrás de paredes. Techo/parede frontal pode ocultar-se por zona ou o interior carregar como cena.
- Minimap deriva da topologia real de navegação, não do desenho conceitual; só locais descobertos, objetivo ativo e posição do jogador. Não exibir missão inacessível sem explicar.
- Topologia de referência (norte para cima; posições aproximadas):

```
             FUTURO: RÁDIO / CLUBE / OUTROS
                       |
     [Bar Osvaldo]-----+-----[Oficina Deus Dará]
                      entradas
================ RUA PRINCIPAL =================
 [Casa Adilson]     [Praça]         [Mercearia]
                       |
               Rua lateral (futura)
           [Espetinho]     [Campo Areião]
```

### Referência visual
- [01 Mapa ilustrado do bairro](../assets/referencias/cenarios/01-mapa-bairro.webp) — visão de orientação; dimensões e rotas são ilustrativas.
- [02 Bar e oficina](../assets/referencias/cenarios/02-boteco-oficina.webp) — layout interno, objetos, atmosfera.
- [03 Rua, casa, praça e mercearia](../assets/referencias/cenarios/03-rua-e-vizinhanca.webp).
- [04 Locais de expansão](../assets/referencias/cenarios/04-locais-expansao.webp).

## Fichas dos locais

| ID, prioridade | Visual / composição | Objetos interativos e gameplay | Eventos / personagens |
|---|---|---|---|
| rua_principal, P0 | Asfalto reparado, calçada, sarjeta, fios, reboco, grades, portões, telhado cerâmico, caixa-d'água e placas pintadas. Fachadas variadas; luz quente sem exagerar sujeira. | Entradas, poste/placa, bicicleta, carro estacionado, pontos de conversa e bicos. Travessias e caminhos sem bloqueio. | Adilson a pé/bicicleta, Fiado, encontro de vizinhos, pneu furado, apagão, fofoca. |
| bar_osvaldo, P0 | Boteco de esquina, balcão de azulejo, freezer, estufa, copos, garrafas sem marcas, caderneta, TV, ventilador, mesas plásticas, sinuca e depósito compacto. Cor ocre, azulejo creme/azul. | Balcão (atender/fiado), freezer (estoque/reparo), TV (jogo), mesa de truco, sinuca, porta depósito/saída. Separar espaço atrás do balcão e circulação dos fregueses. | Osvaldo trabalha; Nelsinho, Firmino, Gumercindo e demais frequentadores discutem e jogam. Saideira, cobranças, clássico, boato, pane. |
| oficina_deus_dara, P0 | Portão de enrolar, piso de cimento marcado, bancada, quadro de ferramentas, carro antigo parado, caixas e pneus, ventilação natural. Azul frio/metal, ferrugem e iluminação de garagem. | Del Rey narrativo, ferramentas, peças, macaco/elevador como cenário seguro, mesa de pedidos, fila de cliente, saída para teste. | Tonhão, Adilson cobrando, entrega atrasada, chave 13, peça rara, gambiarra e reparo honesto. |
| casa_adilson, P1 | Casa alugada simples: sofá usado, TV, mesa, cama e cozinha pequena, portão e bicicleta. Cores domésticas neutras. | Dormir/salvar se aprovado, telefone, guardar objetos e trocar roupa; ponto de início. | Chegada ao bairro, ligação da ex, roupa, conta, descanso. |
| praca, P1 | Praça pequena com banco, sombra, árvores, mesa de dominó, chão gasto sem monumentos turísticos. | Sentar, conversar, dominó futuro, ponto de boatos e encontro. | Geraldo, Gumercindo, Clóvis, cachorro, causos e conversas. |
| mercearia, P1 | Loja familiar, balcão, prateleiras baixas, caixas e frutas; placa informal. | Comprar itens de missão, emprego/bico, recado, negociar. | Geraldo e moradores, troca de serviço, entrega e abastecimento. |
| espetinho_nice, P2 | Barraca de bairro, churrasqueira, cooler, mesas e iluminação de fim de tarde. | Pedir porção, entrega, churrasco (futuro), recuperar comida. | Nice, Severino, Valdir; disputa da brasa, cachorro e espetinho. |
| campo_areiao, P2 | Campo de várzea de terra, trave, muros baixos, arquibancada improvisada. | Pênalti/falta, conversa antes/depois. | Partida de bairro, mentira de craque, narração do Bira. |
| radio_bairro_fm, P2 | Estúdio improvisado: gravador, mesa de som, microfone, discos, cartazes fictícios. | Dedicatória/recado, seleção de áudio original. | Bira FM, Naldo; rádio repercute boatos e campanhas. |
| clube_flashback, P2 | Salão de associação simples, palco, iluminação colorida, caixas de som, pista ampla. | Dança/ritmo e serenata original; entrada e saída. | Sandra, Cláudio, Naldo e Bira; baile e desencontros. |

**P0** faz parte do primeiro slice; **P1** opcional após validar o loop; **P2** fase posterior. Backlog adicional: depósito da Patrícia, pensão, ferro-velho, borracharia, feira, posto, academia, zona rural; reaproveitar módulos antes de desenhar bairros novos.

## Estados visuais e técnicos

- Base comum de chão, parede, calçada, bordas, cantos, porta e telhado. Variações de textura em poucos tiles; sem colar o concept art inteiro como mapa.
- Camadas propostas: terreno, decalques, objetos baixos, colisão, personagens/objetos altos (Y-sort), tetos/oclusão, iluminação, triggers e navegação. Cada entrada tem ID e ponto de spawn seguro.
- Dia/fim de tarde/noite por cor/iluminação de cena e luzes de postes/lojas; preservar contraste de NPCs e caminho. Chuva pode ser FX local e paletas de piso; não redesenhar todos os tiles.
- Visual de gameplay usa as folhas individuais de personagem aprovadas para roupa e silhueta. Pessoas que aparecem em moodboards não substituem modelos oficiais.
- Definir uma escala e um ponto de ancoragem no chão antes de produzir tiles, veículos ou sprites. Teste de circulação em porta, movimento em corredor, aproximação do balcão, interação por alcance, salvamento no retorno e colisão de bicicleta.
- Dimensões, direção exata de luz e paleta de cada cenário são propostas. O Claude deve entregar blockout simples e rota medida em tempo antes de pedir artes finais.

### Cadeia de teste do mapa
Adilson chega à rua → pega bicicleta perto de casa/entrada → cruza para oficina → cobra o carro → troca contextual para Tonhão na oficina → busca ferramenta/peça e tenta resolver → Osvaldo cobra dívida no boteco → troca para Osvaldo → resolução no bar e truco/sinuca. A mudança de perspectiva compartilha o mesmo estado de veículo, fiado, horário e reputação; não teleporta o jogador no meio de um minigame.
