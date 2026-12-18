# Interfaces, menus e HUD — proposta

Objetivo: parecer jogo de bairro brasileiro, não aplicativo de administração. Referências: [prancha menus](../assets/referencias/interfaces/07-menus.webp), [prancha HUD e diálogos](../assets/referencias/interfaces/08-hud-e-dialogos.webp). Visuais ilustrativos; nomes, stats e números nos mockups não substituem GAME-DESIGN ou PERSONAGENS.

## Identidade visual

- Painéis pequenos em carvão/café escuro, borda creme sutil, seleção amarelo quente, recompensas em verde, alerta vermelho e XP azul discreto. Paleta inicial (ajustável): fundo #211C19, creme #F4E6CB, amarelo #F2B840, verde #71BC75, vermelho #D95C48, azul #54A8CE.
- Título com personalidade de letreiro de boteco pintado à mão; texto funcional com fonte legível que suporte PT-BR, acentos, cifras e teclado. Evitar fonte pixelada em tudo, bordas grossas e etiquetas demais. Usar fonte original ou com licença compatível.
- Prioridade: reconhecimento de personagem, objetivo, resposta de interação, consequência. Nada no centro durante exploração, salvo evento acionado. Abrir menus interrompe input de movimento com segurança.
- Não diferenciar estado só por cor; usar ícone e/ou texto. Opções de tamanho de texto, redução de tremor/animação, áudio separado, toque e teclado/mouse. Não usar texto produzido por IA como textura final: renderizar na engine e revisar ortografia.

## Fluxo e telas

| Tela | Componentes | Regras |
|---|---|---|
| Principal | Logo, cena de boteco ao anoitecer, Continuar, Novo jogo, Opções, Créditos | Sem seletor de personagem: campanha única; Continuar desativado se não houver save; confirmar ao substituir slot. |
| Gameplay | Retrato/símbolo + nome do atual, nível e XP compacto; dinheiro, horário e mini-mapa se útil; um objetivo resumido; prompt contextual; controles se touch | Priorizar área jogável; inicialmente testar 70% livre, sem grandes listas fixas; HUD de profissão só quando necessário. |
| Diálogo | Nome, retrato opcional, texto curto, escolhas ou avançar, feedback de consequência | Mostrar 1–3 respostas; desativar movimento; palavrão contextual, não em toda fala. Opções DUVIDO!, BOTA PILHA e METE O LOUCO só quando válidas. Não pintar a escolha de sucesso antecipadamente. |
| Troca de protagonista | Cartão curto "Agora: Tonhão" (ou atual), retrato, objetivo contextual, continuidade de horário/local | Acontece automaticamente em pontos narrativos; não mostrar menu de troca livre. Se minigame ativo, aguardar final do estado. Opção de reduzir transição visual. |
| Pausa | Voltar, Missões, Mapa, Inventário, Habilidades, Opções, Sair | Voltar direto ao ponto seguro; navegação teclado/controle e botão voltar Android; confirmar saída quando necessário. |
| Diário de missões | Ativa, pendentes, concluídas, nome, objetivo, contador e localização quando conhecida | Ordenar por relevância; toggle rastrear (apenas uma). Mostrar o protagonista que realizou/realizará tarefa sem antecipar spoilers. |
| Mapa | Mapa atual, posição, objetivo, nome do local, marcações descobertas | Áreas futuras bloqueadas discretamente. Pode expandir sem minimapa permanente. Não usar a prancha ilustrativa como geometria de navegação. |
| Inventário | Grade de ícones, quantidade, descrição, dinheiro; contexto do personagem atual | Equipar/usar/aplicar item em local permitido, claro feedback inválido. Estado individual e itens de missão persistentes. |
| Habilidades | Nível XP e atributos gerais + profissão (campos variam por personagem) | Não expor todas as barras no HUD; explicar o que melhora. Pontuação, reputação e XP separados. |
| Caderneta | Clientes, débito em R$, estado, ação contextual Cobrar/Negociar | Osvaldo; valor só muda com evento confirmado. Não incentivar crédito predatório. |
| Oficina | Pedidos, estado do carro, cliente, prazo, peças, consertar/conversar | Tonhão; reputação e consequência visíveis, desculpas repetidas com memória. |
| Truco/sinuca | Jogada atual, turno, placar/regras essenciais, instruções contextuais e sair com confirmação | Interfaces próprias; sem dinheiro real. Separar estado de minigame da exploração e persistir resultados. |
| Recompensa | Toast "+40 XP", receita/despesa, desbloqueio/alteração de reputação | Nunca cobrir a interação seguinte; fila curto/deduplicável. Números de mockup são exemplos. |
| Opções / créditos | Áudio música/SFX/voz (se houver), controles, tamanho texto, efeitos reduzidos, idioma, opção salvar/retornar; créditos/licenças | Não prometer tradução ou dublagem antes de produção. Opções acessíveis do título e pausa. |

## Controles e layout

Android horizontal proposto, mantendo referência de 16:9 e adaptando a telas compridas. Margens seguras de recortes/cantos. Joystick virtual à esquerda (alternativa direcional); botão principal contextual à direita, auxiliares só aparecem quando disponíveis. Nunca exigir acionamento de botões pequenos ao mesmo tempo; diálogo usa escolhas grandes e separadas. Alvo inicial de área tocável de cerca de 44–48 pontos lógicos, testar em aparelhos reais. Desktop: WASD/setas, tecla E/Enter (interagir), Esc pausa; rebind proposto. Durante uma modal não mover/acionar objeto atrás dela.

## Layout técnico proposto para Godot

Usar nós Control, Containers e Theme compartilhado; HUD em CanvasLayer, tela de menu separada, estados diálogo/minigame controlados por máquina de estados; inputs mapeados em ações, não teclas hardcoded. Pixel art do mundo e texto de UI têm necessidades de escala distintas. Testar 640x360 ou 960x540 como viewport base, com pixel art nearest sem serrilhado inconsistente; UI pode renderizar em resolução nativa com margens/anchoring e fonte legível. Sem dados reais dos NPCs desenhados em sprites de painel. Mockups não são UI final nem templates recortáveis.

## Gate de aceitação

- 3 jogadores leem o objetivo e reconhecem protagonista atual em 5 segundos, em tela de celular.
- Movimento e interação não disparam atrás de menu, diálogo ou minigame; retorno restaura foco e objetivos.
- Nome grande (Gumercindo do Galpão), acentos, R$ e textos longos não cortam; controles não cobrem entrada, NPC ou área de resposta.
- Alterações de horário, personagem, XP, dinheiro, missão e fiado refletem realmente o estado salvo.
- Tela sem rankings online funciona offline; telas secundárias e expansões não são requisito para primeira demo.
