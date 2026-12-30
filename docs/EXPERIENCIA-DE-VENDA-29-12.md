# Experiência de venda (29/12/2026)

**Teste. Ninguém paga nada.** Ramo `experiencia/venda`. O jogo aprovado até aqui está intocado em `guardado/versao-2026-12-29` e em `prototype/vertical-slice`.
Só liga com a feature `venda` (preset `WebVenda`), `--venda` ou `?venda=1`. Desligada, o jogo é o de antes. O jogo salvo é outro arquivo.

## O que está à venda (de mentira)
| Produto | Preço | O que é |
|---|---|---|
| O jogo completo | R$ 19,90 | A semana inteira e os finais. Preço dado pelo André |
| Um dia na pele do Genivaldo | R$ 7,90 | Episódio à parte, 6 etapas, 2 finais |
| Fliperama do Boteco | R$ 7,90 | Minigames com recorde e desafio pra amigo (3 de graça) |
| Casa e Carro do Patrão | R$ 9,90 | 8 enfeites e 5 pinturas, só aparência |
| Pacote Dono da Rua | R$ 34,90 | Tudo (separado: R$ 45,60) |

Os preços dos extras são hipóteses do Claude.

## Regras
- Nenhum pedaço da história principal é vendido à parte. Nada que dê vantagem.
- Sem caixa surpresa, sem moeda comprada, sem anúncio, sem mensalidade.
- Trava única: na terça, logo depois do aviso de despejo (`Venda.trava`). O jogo salva ali; "Agora não" volta ao menu e "Continuar" retoma no mesmo ponto.

## Para vender de verdade faltaria
Servidor de pagamento que confirma o Pix e guarda a compra (hoje ela fica só no aparelho), página de venda com CNPJ/CPF, política de reembolso e classificação indicativa, hospedagem que permita uso comercial (o plano gratuito da Vercel não permite).

## Pendências
- Vozes novas (19 falas) medidas, não ouvidas: genivaldo gd_*, dico vd_*, osvaldo gd_*, lourival, padre, bira e adilson gd_0. Conferir de ouvido bira gd_0, padre gd_0 e genivaldo gd_5.
- Não testado em celular de verdade.
- O link do desafio só abre direto num endereço comum; no link de teste, usar "Ver como o amigo recebe".

## Revisão independente (29/12)
10 achados, 10 corrigidos: português do cartão, desempate por rapidez no espetinho e no pênalti, dificuldade igual pra todos no fliperama, promessa da loja, botão de sair do Dia do Genivaldo, final x escolha, pintura ao descer do carro, aviso de teste na trava, pacote desconta o que já foi levado, link com `?venda=1`.
Regressão: 0 falhas. Dia do Genivaldo completo pelo robô, sem erro.

Link privado de teste: https://claude.ai/artifact/PLKMCnXy1RWsXnH4u1bkP4 (scripts de pacote só na sessão do Claude).
