# Prompt mestre — desenvolvimento do protótipo jogável

Atue como game designer, diretor técnico e desenvolvedor principal de BOTECO SIMULATOR. **Acesse https://github.com/andrervarella/BOTECO-SIMULATOR e desenvolva agora um protótipo jogável (vertical slice) para André Varela testar.** A análise é parte do trabalho, não a entrega final. Você tem autorização para implementar essa versão sem aguardar outra aprovação. Preserve o material criativo do repositório; preferencialmente trabalhe em uma branch `prototype/vertical-slice` e mantenha o código em `game/`.

## 1. Fontes obrigatórias

Leia a versão atual do branch main e use estas fontes, nesta ordem:

- `README.md`, `AGENTS.md`, `CLAUDE.md` e `docs/LEIA-PRIMEIRO-CLAUDE.md`: orientações e visão.
- `docs/RESUMO.md`, `docs/GAME-DESIGN.md`, `docs/MISSOES.md`: história, loop, missões, atributos, XP, economia, eventos e sistema de troca.
- `docs/PERSONAGENS.md`, `docs/NUCLEO-MUSICAL-E-FIRMINO.md`, `docs/GUMERCINDO-DO-GALPAO.md`: protagonistas, 26 personagens, personalidades, falas, rotinas e novos NPCs.
- `docs/DIRECAO-ARTISTICA.md`, `docs/MAPA-E-CENARIOS.md`, `docs/UI-UX.md`, `docs/ASSETS-E-PIPELINE.md`: estética, mapa, interface, produção.
- `planejamento/manifesto-assets.csv` (39 grupos de assets por prioridade), `planejamento/PROMPTS-PRANCHAS.md` e `pixellab/PADRAO.md`: pipeline de produção de arte.
- `assets/referencias/README.md`: índice de imagens e observações da revisão visual.

Abra visualmente as 29 imagens em `assets/referencias/`:

- `ambientacao/`: 7 estudos de gameplay, atmosfera e HUD.
- `personagens/`: 14 folhas (26 personagens, frente, perfil e costas).
- `cenarios/01-mapa-bairro.webp`: mapa proposto.
- `cenarios/02-boteco-oficina.webp`: núcleo jogável.
- `cenarios/03-rua-e-vizinhanca.webp` e `04-locais-expansao.webp`: arquitetura, rua e expansões (não obrigatórias agora).
- `objetos/05-tiles-e-objetos.webp` e `06-itens-veiculos.webp`: tiles, props, veículos e inventário.
- `interfaces/07-menus.webp` e `08-hud-e-dialogos.webp`: direção de menus, HUD, diálogos, XP e fiado.

Se uma imagem não puder ser aberta, informe qual e use a ficha escrita; não interrompa o desenvolvimento por isso. A ficha escrita prevalece sobre inconsistências de imagem. As referências são conceitos, não sprites/tiles finais; não recorte os mockups como jogo. Gere assets mínimos originais, preferencialmente pelo PixelLab se disponível. Caso não tenha acesso, crie arte temporária coerente, diferenciada e substituível, identifique-a e continue. Não use imagens, áudios, marcas ou piadas protegidas de terceiros sem autorização.

## 2. Experiência do primeiro protótipo

Crie um RPG 2D em pixel art, câmera elevada em 3/4, Brasil cotidiano reconhecível, campanha única, humor adulto popular e regional. O primeiro recorte é um quarteirão compacto, o Bar do Osvaldo e a Oficina Deus Dará, com interiores acessíveis, bicicleta e carro antigo parado. Se necessário, inclua só a entrada ou fachada da casa de Adilson. O jogador precisa realmente caminhar, conversar, trabalhar, ganhar XP e vivenciar consequências.

Priorize uma cadeia de 10–20 minutos, com início, meio e desfecho, inspirada na abertura do projeto:

1. **Adilson:** chega ao bairro, recebe uma bicicleta emprestada, conversa com moradores e cobra Tonhão pelo Del Rey.
2. **Tonhão:** a história troca automaticamente para o mecânico. O jogador lida com o cliente, encontra uma ferramenta/peça, tenta resolver o atraso e escolhe entre enrolar, negociar ou consertar. As escolhas têm consequências.
3. **Seu Osvaldo:** o controle muda automaticamente para o dono do boteco, que atende fregueses, cobra fiado e precisa lidar com os problemas criados pelos outros dois.
4. **Desfecho:** convergir no boteco, com resenha, provocação e um desafio jogável (truco ou sinuca). Planeje os dois minigames conforme o escopo; implemente pelo menos um completo e funcional nesta primeira entrega, não uma simulação por botão. Busque uma segunda atividade curta se for viável (ex.: sinuca simplificada, timing de conserto ou cobrança).
5. Após o desfecho, permitir um pouco de exploração livre no recorte ou reiniciar para experimentar outras decisões.

Trocas involuntárias são narrativas, não temporizadores aleatórios e não um menu de seleção. Não interromper diálogo, tarefa ou minigame em andamento. O mundo mantém estados compartilhados, horário, relações, dívidas, carro e resultados das ações. Cada protagonista tem progressão, dinheiro, habilidades, inventário e reputação próprios.

Escolha um núcleo de 8–12 NPCs das fichas conforme o roteiro, incluindo Nelsinho Caô e, quando couber, Seu Firmino, Gumercindo, Naldo Serenata e Bira FM. Os demais são parte da campanha futura; não expandir escopo para os 26 agora. Use falas originais com personalidade, vocabulário regional e humor de situação, sem gíria forçada. DUVIDO!, BOTA PILHA e METE O LOUCO devem ser escolhas contextuais. Ofereça também alternativas sensatas. O fracasso pode produzir consequências engraçadas sem apagar XP conquistado.

## 3. Balanceamento e UI

- Todos os três protagonistas precisam oferecer decisões e gameplay diferentes. Distribua tempo e recompensas de forma comparável.
- Comece com os atributos e sugestões de XP de GAME-DESIGN e MISSOES; transforme-os em números testáveis e configuráveis. Garanta um ganho de nível ou uma melhoria observável durante a demo. Separe XP permanente de dinheiro, reputação e pontuação; evite farm infinito repetitivo. Registre as hipóteses adotadas em uma tabela de balanceamento.
- HUD compacto, personagem atual, XP, nível, dinheiro, objetivo, controles contextuais; diálogo com escolhas, menus de título, pausa e missão. Interface legível em celular horizontal. Não inserir painel promocional do mockup no jogo.
- Empregue a identidade artística das folhas; diferencie altura, porte, cabelo, rosto, roupas e silhuetas dos personagens desde a primeira versão.

## 4. Desenvolvimento e entrega obrigatória

Use Godot 4, em princípio com renderização compatível com Android e exportação Web quando viável. Mantenha código, estados, diálogos, missões e dados separados; não dependa de IA online, compras, assinaturas ou música sem licença. Implemente movimento, colisões, interação, transições, câmera, estados e save local quando viável. Não descaracterize o projeto por limitações de ferramenta.

Faça análise crítica breve e, em seguida, execute: blockout → arte mínima → loop dos três personagens → missão encadeada → desafio → HUD e menus → teste. Corrija bugs que impeçam terminar a missão. Priorize uma demo completa e curta em vez de uma cidade grande inacabada. Não espere revisão de design para escolhas reversíveis do slice; registre decisões e melhorias para André avaliar jogando.

Teste início ao fim, os três personagens, pelo menos dois resultados de escolhas, coerência do estado compartilhado, ausência de dead ends, UI e controles por toque e teclado. Teste save/reinício quando implementado. Não alegue testes que não executou.

Entregue:
1. Uma versão realmente executável, de preferência uma URL de demo Web acessível no celular sem instalação; disponibilize APK de teste se o ambiente permitir, ou projeto Godot/export com instruções reais caso a hospedagem/exportação esteja bloqueada. Não invente links nem fale que publicou sem verificar. Se houver limitação, forneça o melhor artefato jogável possível e diga exatamente o que falta.
2. Código e documentação de execução no GitHub; branch/commit e link verificados, sem sobrescrever as fichas. Não publique release comercial nem use serviços pagos sem autorização.
3. Relatório curto: implementado, testes executados, limitações, hipóteses de balanceamento e pendências pós-playtest. Separe protótipo de jogo final.

**Execute nesta sessão até gerar a demo. Quero jogar e avaliar na prática, não receber apenas um parecer ou plano.**
