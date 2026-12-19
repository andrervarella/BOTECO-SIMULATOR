# Como a gente produz (aprovado pelo André em 19/12/2026)

1. **Lote fechado por rodada.** Um tema por vez (ex.: "futebol de várzea inteiro"). Pedido que chega no meio entra no fim da fila do lote, salvo correção de erro.
2. **Três papéis separados** nas etapas grandes: quem constrói, quem revisa e quem testa jogando nunca são o mesmo agente. Ajuste pequeno não usa equipe.
3. **Folha de estilo fixa.** Toda arte nova parte de uma referência do próprio jogo: retrato a partir de retrato, cena a partir de cena, sprite a partir do retrato do personagem (foi o que acertou o Prefeito, o Lourival e o Uélinton).
4. **Robô de teste a cada versão:** `bash tools/testa_cenas.sh` (cenas novas, com escolhas diferentes) + testes automáticos da semana (`--autotest=SEMENTE`). Só depois gera Web, APK e artifact.
5. **Voz:** 3 amostras, o André escolhe, a voz fica fixa em docs/VOZES-IDS.txt. Texto do balão igual ao falado.
6. **Música nova sempre instrumental** (sem ninguém cantando).
7. **Todo conteúdo novo** tem: fala engraçada com sotaque, resposta educada e "METE O LOUCO", e desfecho para cada escolha.
8. **Toda entrega diz** o que foi testado e o que não foi (celular real e áudio não são testados pelo Claude).
