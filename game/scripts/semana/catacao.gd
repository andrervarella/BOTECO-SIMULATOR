extends RefCounted
## Drops e farm do bairro:
##  - LATINHAS: nascem todo dia pela rua. O Adilson cata e vende no ferro-velho do galpão.
##    O Jurandir Latinha (catador do bairro) é o concorrente: a cada turno ele leva algumas.
##  - PEÇAS PRO DEL REY: compra no ferro-velho ou acha no lixo catando latinha. Deixam o carro tunado.
##  - FOFOCA COM RARIDADE: comum (qualquer conversa), BOMBA (Dona Cotinha, bilhete no lixo),
##    LENDÁRIA (o Jurandir, que vê tudo de madrugada; ou sorte grande no lixo).

const PONTOS := [Vector2(250, 640), Vector2(520, 700), Vector2(640, 392), Vector2(860, 690), Vector2(1040, 640),
	Vector2(1290, 700), Vector2(1500, 392), Vector2(1560, 690), Vector2(1790, 640), Vector2(1900, 392),
	Vector2(2210, 640), Vector2(2380, 690)]
const LATAS_POR_DIA := 8
const PRECO_LATA := 1.5
const POS_JURANDIR := Vector2(1450, 640)
const POS_FERRO := Vector2(640, 664)

const PECAS := [
	{"id": "adesivo", "n": "Adesivo 'FOI DEUS QUE ME DEU'", "p": 8.0, "d": "Deus mandou avisar que a garantia é com o Tonhão."},
	{"id": "calota", "n": "Calota de Opala (só uma)", "p": 10.0, "d": "As outras três rodas ficam com inveja."},
	{"id": "santinho", "n": "Cachorrinho que balança a cabeça", "p": 12.0, "d": "Concorda com tudo que você fala. Melhor passageiro do bairro."},
	{"id": "banco", "n": "Capa de banco de bolinha", "p": 15.0, "d": "Massageia as costas e deixa marca na camisa."},
	{"id": "buzina", "n": "Buzina que toca brega", "p": 25.0, "d": "Toca 'Coração de Segunda Mão' em três notas. Duas desafinadas."},
	{"id": "neon", "n": "Neon verde embaixo do carro", "p": 30.0, "d": "De noite o Del Rey parece um disco voador com IPVA atrasado."},
	{"id": "som", "n": "Som de porta-malas", "p": 40.0, "d": "Quando liga, o vidro da Dona Cotinha treme. Ela adora ter do que reclamar."},
]
const TITULO_DR := ["Del Rey de fábrica", "Del Rey com personalidade", "Del Rey arrumadinho", "Del Rey de respeito", "Del Rey de baile",
	"Del Rey patrimônio do bairro", "Nave do Adilson", "Lenda sobre rodas"]

const RARO := ["COMUM", "BOMBA", "LENDÁRIA"]
const RARO_MULT := [1, 2, 4]

static func latas() -> int: return int(GS.f("latas", 0))
static func pecas() -> Array: return GS.f("dr_pecas", [])
static func n_pecas() -> int: return pecas().size()
static func titulo_dr() -> String: return TITULO_DR[clampi(n_pecas(), 0, TITULO_DR.size() - 1)]
static func peca(id: String) -> Dictionary:
	for p in PECAS:
		if p["id"] == id: return p
	return {}

## Latas que ainda estão na rua hoje (índices de PONTOS).
static func na_rua() -> Array:
	var d: int = int(GS.f("dia", 2))
	if int(GS.f("latas_dia", 0)) != d:
		var idx := range(PONTOS.size()); idx.shuffle()
		GS.setf("latas_rua", idx.slice(0, LATAS_POR_DIA))
		GS.setf("latas_dia", d)
		GS.setf("jura_trato", false)
	return GS.f("latas_rua", [])

static func spots() -> Array:
	var L := []
	if GS.current != "adilson": return L
	for i in na_rua():
		L.append({"id": "lata_%d" % int(i), "pos": PONTOS[int(i)]})
	L.append({"id": "ferrovelho", "pos": POS_FERRO})
	return L

## O Jurandir passa antes de você (a cada turno), a não ser que tenha trato.
static func jurandir_passa() -> int:
	if GS.f("jura_trato", false): return 0
	var r: Array = na_rua().duplicate()
	var n := mini(r.size(), 1 + randi() % 2)
	for k in n: r.remove_at(randi() % r.size())
	GS.setf("latas_rua", r)
	GS.setf("jura_latas", int(GS.f("jura_latas", 0)) + n)
	return n

static func linha_final() -> String:
	var eu := int(GS.f("latas_total", 0)); var ele := int(GS.f("jura_latas", 0))
	var t := "O Jurandir segue Rei da Latinha. Mandou um abraço e um conselho: 'acorda mais cedo'."
	if eu > ele: t = "Você tomou a coroa do Jurandir! Ele já montou uma cooperativa pra te destronar."
	elif eu == ele and eu > 0: t = "Empate técnico com o Jurandir. Vai pros pênaltis: quem amassa lata com a testa."
	return "Latinhas: você %d × %d Jurandir. %s • %s (%d de %d peças)" % [eu, ele, t, titulo_dr(), n_pecas(), PECAS.size()]
