# Trilha do Bairro — missões conectadas (20/12/2026)

Pedido do André: nada solto. Primeiro uma coisa, depois outra, duas ou três em paralelo, cada uma com desfecho bom ou ruim (sempre pastelão) que muda o que vem depois. Sem perder nenhuma missão nem história já feita.

Código: `game/scripts/semana/trilha.gd` (grafo `NOS`, lembranças `ECO`). O resultado de cada missão sai do desfecho (moral positiva = se deu bem).

## Os fios

**Fio do Bar:** guerra do disjuntor (quarta à noite) → vassoura sumida (quinta à tarde) → dentadura do Firmino → campeonato de truco → pagode pra salvar o bar (sábado).
- Campeão de truco: casa cheia no pagode, +R$ 15 na lata. Eliminado: o Naldo dedica um samba ao "pé frio do baralho".

**Fio da Igreja:** guerra do disjuntor → ajudar o Padre → búzios da Zuleide → vaneirão das tias → campeonato de dança do Bira. A vassoura também pesa no velório de sexta (o Padre te passa na frente ou te manda pro fim da fila).

**Fio da Vendinha:** entregas do Uélinton → vendinha do Zizico em perigo (fiscal, estoque, Prefeito).

**Fio do Adilson (capítulos):** pensão (quinta) → guincho (sexta) → Sandra (sábado). Se ele se escondeu do Sargento, quem chamou o guincho foi o Sargento. Com ou sem Del Rey muda como ele chega na Sandra.

## Regras
- Missão trancada aparece no menu com "(antes: ...)"; nos personagens de rua, eles te despacham e dizem o que falta.
- Quem vem de um desfecho bom entra "embalado" (+16% no próximo teste). Quem vem de um ruim perde 3 de moral e ouve a zoeira.
- O painel de missão mostra "Trilha aberta" (até 3 em paralelo) e a próxima trancada.

## Pendências
- Futebol (Lourival → jogo de domingo) e obra do Vardeci ainda não estão no grafo; já tinham sequência própria.
- Prefeito, Expedito, Jurandir, ferro-velho, Casa das Primas e bicos seguem livres (são atividades, não missões).
- Lembranças são só texto, sem voz.
- Não testado em celular nem com jogador de verdade: prazos podem estar apertados (dentadura só abre quinta à tarde).
