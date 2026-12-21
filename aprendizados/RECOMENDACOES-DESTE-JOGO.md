# Recomendações para este jogo — BOTECO SIMULATOR (RPG 2D de bairro, Godot)

> Escolhidas pelo Claude em 20/12/2026 a partir de `APRENDIZADOS-GAME-DEV.md` (40 vídeos do @devaiana.games), olhando o gênero e o estágio deste jogo. São **recomendações**, não decisões aprovadas: aplicar uma por entrega, testar no Android e registrar no arquivo de decisões. Se alguma conflitar com decisão já aprovada pelo André, vale a decisão aprovada.
> Ordem = prioridade (o que mais melhora o jogo primeiro).

1. **Zona de interação clara:** área invisível em volta de cada NPC/porta/objeto + checar para onde o personagem olha; o botão de interagir aparece e some sempre na hora certa.
2. **Movimento em 8 direções normalizado** (`Input.get_vector()`): sem andar mais rápido na diagonal.
3. **Pixel art sem borrão:** Godot com Texture Filter = Nearest, escala inteira, todos os sprites no mesmo tamanho de pixel (cuidado ao misturar ChatGPT e PixelLab).
4. **NPC vivo parado:** "bounce" de idle (cabeça desce, corpo segue 1 quadro depois, chapéu/cabelo por último) para o bairro não parecer estátua.
5. **XP e títulos com momento de recompensa:** barra enche com bolinhas, segura, brilha, título grande na tela, atributos contando (ver `docs/SISTEMA-XP-TITULOS.md`).
6. **Minigames do cotidiano com camadas:** ação repetida (consertar, servir, varrer) mostra o progresso aos poucos, com lascas/poeira, som seco variando e final que "quebra" e solta a recompensa.
7. **Onomatopeia pastelão** nos causos e trapalhadas.
8. **Luz 2D viva à noite:** poste, letreiro, televisão do bar piscando fora de sincronia.
9. **Tutorial sem texto na primeira rua:** a cena ensina; texto só confirma.
10. **Escada de dificuldade com respiro** entre missões pesadas.
11. **Uma mecânica por vez** (regra do André): nada de abrir o bairro inteiro de cara.
12. **Teste de regressão por bug** e FPS conferido no Android a cada marco.
