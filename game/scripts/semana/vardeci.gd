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
	"adilson": "Ô patrão! Chegô na hora. Tô fazeno a midição da obra de zóio fechado. É tequinologia nova, eu vi na televisão.",
	"tonhao": "Tonhão! Tu que é mecâno: a bitonera pega no tranco? Purque a minha só pega rezano.",
	"osvaldo": "Seu Osvardo! Veio cobrá as cerveja ou trazê uma? Se fô pra mim bebê, a obra anda mais dipressa.",
}

const DESCULPAS := [
	"Fica bão, patrão! A parede tá torta, mas é de preposto. É pra mode a chuva iscorregá.",
	"A porta abre pra dentro da parede. É porta de sigurança, patrão. Ladrão num entra. Nem nóis.",
	"Eu ia vim onte, mas minha vó morreu. Dinovo. É a tercera esse ano, patrão. Nóis é uma famía grande.",
	"A tomada ficô dentro dos bóquis do chuvero. É mudernidade, patrão! O sinhô toma banho e carrega os celulá.",
	"Os piso tem caimento pro quarto. Quando chuvê, o sinhô nem percisa alevantá pra bebê água.",
	"A jinela do banhero dá pra sala do vizinho. Mas ó: eles também num gostaro.",
	"Sobrô um cano, patrão. Num sei da donde. Mas se num tá vazano, é que num era emportante.",
	"O nívi tava certo. Quem tava torto era eu. Sesta-fera é ansim memo.",
]

const MATERIAL_ERRADO := [
	"Comprei os azuleijo! É de pincina, com gorfinho. Teu banhero vai sê o único do bairro com vida marítma.",
	"Num tinha tijolo de seis furo. Truxe de oito. Vai menas massa e fica mais ventilado, patrão.",
	"Truxe a pia! É de lanchonete, mas cabe três pessoa lavano as mão junto.",
	"As teia é quaje de barro. É de isopô. Mas nóis pinta e ninguém arrepara.",
	"Comprei a porta. É de geladera, mas fecha que é uma beleza. E ainda acende a lampra.",
]

## A prensa colou: ele trabalha (um pouco).
const PRENSA_OK := [
	"Tá bão, tá bão! Num percisa gritá comigo. Vô batê a massa agora. Dispois do cafezim.",
	"Carma, patrão! Óia eu pegano a cuié. Tá veno? Isso aqui é trabaio, num é brinquedo.",
]
## A prensa não colou: ele se ofende.
const PRENSA_FALHA := [
	"Ah, é ansim? Entonce vô tirá uns dia pra mim cuidá da minha saúde mentar. Lá no bar do Osvardo.",
	"Ofendeu o profissionar! Pedrero também tem sintimento, viu? Hoje eu num ponho mais ninhum tijolo.",
]

const ENTREGA := "Pronto, patrão! Obra intregue! Só num abre a jinela do banhero, que ela dá pra sala. E as iscada termina no teto, mas isso é charme."

static func pct() -> int:
	return int(GS.f("obra_pct", PCT_INICIO))

static func pronta() -> bool:
	return pct() >= 100

static func asp(tab: Dictionary, me: String) -> String:
	return tab.get(me, "moral")
