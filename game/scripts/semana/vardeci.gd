extends RefCounted
## Vardeci "Meia-Colher": o pedreiro da obra da casa do Adilson, que nunca termina.
## Personagem original. Fala errado e confiante, pede adiantamento e volta com material errado.
## A obra tem um progresso (obra_pct). Chegou em 100, entrega a obra (do jeito dele).

const PCT_INICIO := 35
const ADIANTAMENTO := 20.0
const PAGA_TIJOLO := 3.0          # por tijolo bem assentado
const COMISSAO := 0.5             # o "mestre" fica com metade

## Aspecto que sobe ao dar uma prensa e ao trabalhar na obra.
const ASP_PRENSA := {"adilson": "coragem", "tonhao": "marra", "osvaldo": "pulso"}
const ASP_BICO := {"adilson": "coragem", "tonhao": "gambiarra", "osvaldo": "paciencia"}

const OI := {
	"adilson": "Ô patrão! Chegou na hora: tô fazendo a medição da obra de olho fechado. É técnica nova, vi na televisão.",
	"tonhao": "Tonhão! Tu que é mecânico: betoneira pega no tranco? Porque a minha só pega rezando.",
	"osvaldo": "Seu Osvaldo! Veio cobrar a cerveja ou trazer uma? Se for trazer, a obra anda mais rápido.",
}

const DESCULPAS := [
	"Pobrema estrutural, patrão. A parede tá no prumo. Quem tá torto é o terreno.",
	"O rejunte tá secando desde 2019. Rejunte bom é assim, tem que respeitar o tempo dele.",
	"Semana que vem eu bato a laje. Se o cimento num molhar. E se num chover. E se o Flamengo ganhar.",
	"Atrasou porque a planta tava de cabeça pra baixo. Fiz o porão no lugar da caixa d'água.",
	"O ajudante foi buscar uma colher de pedreiro em 2021 e nunca mais voltou. Tô esperando ele.",
	"O caminhão de areia atolou. Atolou na areia, patrão. Ironia do destino.",
	"Obra boa é igual feijão: quanto mais demora, mais apura.",
	"Eu ia terminar, mas vi que a porta abria pra dentro da parede. Tive que parar pra pensar.",
]

const MATERIAL_ERRADO := [
	"Comprei o azulejo! É de piscina, com golfinho. Teu banheiro vai ser o único do bairro com vida marinha.",
	"Não tinha tijolo de seis furo. Trouxe de oito. Fica mais ventilado, patrão.",
	"Trouxe a pia! É de lanchonete, mas cabe três pessoa lavando a mão junto.",
	"A telha é 'quase' de barro. É de isopor, mas pintado ninguém repara.",
	"Comprei a porta. É de geladeira, mas fecha que é uma beleza. E acende a luzinha.",
]

## A prensa colou: ele trabalha (um pouco).
const PRENSA_OK := [
	"Tá bom, tá bom! Não precisa gritar. Vou bater a massa agora... depois do cafezinho.",
	"Calma, patrão! Olha eu pegando a colher. Tá vendo? Isso aqui é trabalho.",
]
## A prensa não colou: ele se ofende.
const PRENSA_FALHA := [
	"Ah, é assim? Então vou tirar uns dias pra cuidar da minha saúde mental. No Bar do Osvaldo.",
	"Ofendeu o profissional! Pedreiro também tem sentimento, viu? Hoje não boto mais um tijolo.",
]

const ENTREGA := "PRONTO, PATRÃO! Obra entregue! ...Só não abre a janela do banheiro, que ela dá pra sala. E a escada termina no teto, mas isso é charme."

static func pct() -> int:
	return int(GS.f("obra_pct", PCT_INICIO))

static func pronta() -> bool:
	return pct() >= 100

static func asp(tab: Dictionary, me: String) -> String:
	return tab.get(me, "moral")
