extends RefCounted
## TRILHA DO BAIRRO: as missões se conectam. Cada nó tem pré-requisito e guarda se você
## se deu bem ou mal; a missão seguinte abre lembrando disso (e fica mais fácil ou mais cara).

const NOS := {
	"apagao":     {"t": "A guerra do disjuntor", "fio": "Igreja", "pre": [], "quando": "quarta à noite"},
	"padre":      {"t": "Ajudar o Padre Quirino", "fio": "Igreja", "pre": ["apagao"], "npc": true},
	"zuleide":    {"t": "Os búzios da Dona Zuleide", "fio": "Igreja", "pre": ["padre"], "npc": true},
	"vaneirao":   {"t": "O vaneirão das tias", "fio": "Dança", "pre": ["zuleide"], "npc": true},
	"campeonato": {"t": "O campeonato de dança do Bira", "fio": "Dança", "pre": ["vaneirao"], "npc": true},
	"vassoura":   {"t": "A vassoura sumida do Osvaldo", "fio": "Bar", "pre": ["apagao"], "quando": "quinta à tarde"},
	"dentadura":  {"t": "A dentadura do Seu Firmino", "fio": "Bar", "pre": ["vassoura"], "npc": true},
	"camp_truco": {"t": "O campeonato de truco", "fio": "Bar", "pre": ["dentadura"], "npc": true},
	"pagode_bar": {"t": "O pagode pra salvar o bar", "fio": "Bar", "pre": []},
	"velorio":    {"t": "O velório do Juvêncio Pindura", "fio": "Igreja", "pre": []},
	"uelinton":   {"t": "As entregas do Uélinton", "fio": "Vendinha", "pre": [], "npc": true},
	"zizico":     {"t": "A vendinha do Zizico em perigo", "fio": "Vendinha", "pre": ["uelinton"], "npc": true},
	"pensao":     {"t": "A pensão bateu na porta", "fio": "Adilson", "pre": []},
	"guincho":    {"t": "Cadê o Del Rey?", "fio": "Adilson", "pre": []},
	"sandra":     {"t": "Coração de segunda mão", "fio": "Adilson", "pre": []},
}

## nó -> [de qual resultado depende, texto se foi BEM, texto se foi MAL]
const ECO := {
	"padre": ["apagao", "O Padre ainda lembra de quarta: você resolveu o apagão. Hoje ele te recebe com café e broa.", "O Padre ainda lembra de quarta: a luz voltou e era você no relógio de energia. Hoje a penitência vem antes do bom dia."],
	"vassoura": ["apagao", "Desde o apagão o bairro te trata como quem resolve as coisas. O Osvaldo nem pensou em chamar outro.", "Depois do vexame do apagão, o Osvaldo te chamou por um motivo só: você deve favor."],
	"zuleide": ["padre", "A Zuleide soube que você ajudou o Padre. 'Trabalhou pra concorrência, é? Então senta, que eu quero ver se santo te protege mesmo.'", "A Zuleide soube do seu fiasco com o Padre e abriu um sorriso: 'Lá não deu certo, né, meu filho? Aqui dá.'"],
	"vaneirao": ["zuleide", "A Dona Zuleide te viu na fila e puxou pelo braço: 'Esse aí os búzios aprovaram. Dança comigo.'", "A Dona Zuleide te viu na fila e suspirou: 'Os búzios avisaram que você pisa no pé. Vou de bota.'"],
	"campeonato": ["vaneirao", "As tias do vaneirão vieram em caravana torcer por você, com faixa e marmita.", "As tias do vaneirão vieram em caravana. Pra torcer contra. Trouxeram vaia ensaiada."],
	"dentadura": ["vassoura", "'Ocê achou a vassoura do Osvaldo, minino. Agora acha meus dente.' O bairro tem um detetive, e é você.", "'Ocê errou o ladrão da vassoura, mas num tem outro. Acha meus dente, uai.' O Firmino tá sem opção. E sem dente."],
	"camp_truco": ["dentadura", "O Firmino entrou no campeonato de dentadura nova, gritando truco que treme o copo. E jurou te dar uma colher de chá na primeira mesa.", "O Firmino entrou no campeonato banguela, gritando 'fuco'. Ninguém entende o pedido, nem o juiz. E ele bota a culpa em você."],
	"pagode_bar": ["camp_truco", "O campeão de truco do bairro tá no pagode: veio gente de três ruas só pra te ver perder de novo. Casa cheia.", "Quem caiu no campeonato de truco paga mico: o Naldo abriu o pagode dedicando um samba ao 'pé frio do baralho'."],
	"velorio": ["vassoura", "Na porta do velório o Padre te chama de lado: 'Aquele caso da vassoura fica entre nós, meu filho.' E te passa na frente da fila.", "Na porta do velório o Padre te olha torto: desde a vassoura ele sabe que você acusa qualquer um. Você fica no fim da fila."],
	"zizico": ["uelinton", "O Uélinton contou pro Zizico que você entrega no prazo. O Zizico confia em pouca gente: agora são duas.", "O Uélinton contou pro Zizico das entregas trocadas. O Zizico te chamou mesmo assim: 'Pra enrolar fiscal, serve.'"],
	"guincho": ["pensao", "Ontem a pensão foi acertada com o Sargento. O guincho de hoje é só azar mesmo: Del Rey em cima da calçada.", "O Sargento Moreira não te achou ontem. Achou o Del Rey. Quem chamou o guincho não foi a prefeitura."],
	"sandra": ["guincho", "Del Rey de volta, lavado e com adesivo novo. Pela primeira vez o Adilson tem como buscar alguém em casa.", "Sem carro, o Adilson vai ter que chamar a Sandra a pé. Ou de bicicleta. A bicicleta nem é dele."],
}

static func res(id: String) -> String: return String(GS.f("tr_" + id, ""))
static func feito(id: String) -> bool: return res(id) != ""
static func marca(id: String, bem: bool) -> void:
	if not NOS.has(id) or feito(id): return
	GS.setf("tr_" + id, "bem" if bem else "mal")
	GS.toast.emit("TRILHA: %s — %s" % [String(NOS[id]["t"]), "se deu bem" if bem else "se deu mal"], "xp" if bem else "loss")
	for k in NOS.keys():
		if (NOS[k]["pre"] as Array).has(id) and not feito(k):
			GS.toast.emit("Liberou: %s" % String(NOS[k]["t"]), "info")

static func falta_pre(id: String) -> String:
	for p in NOS[id]["pre"]:
		if not feito(String(p)): return String(p)
	return ""
static func livre(id: String) -> bool: return falta_pre(id) == ""
## texto pro botão trancado
static func trava(id: String) -> String:
	var p := falta_pre(id)
	return "" if p == "" else " (antes: %s)" % nome(p)

## nome do nó; os que acontecem sozinhos dizem quando
static func nome(id: String) -> String:
	var q := String(NOS[id].get("quando", ""))
	return String(NOS[id]["t"]) + ("" if q == "" else ", " + q)

## abre/fecha: o desfecho que acontecer no meio decide se foi bem ou mal
static func abre(id: String) -> void:
	GS.setf("tr_aberto", id); GS.setf("tr_sinal", 0); GS.setf("tr_teve", false)
static func nota(moral: int) -> void:
	if String(GS.f("tr_aberto", "")) == "": return
	GS.setf("tr_teve", true); GS.setf("tr_sinal", int(GS.f("tr_sinal", 0)) + (1 if moral >= 0 else -1))
static func fecha(forca := false) -> void:
	var id := String(GS.f("tr_aberto", ""))
	GS.setf("tr_aberto", "")
	if id != "" and (forca or bool(GS.f("tr_teve", false))): marca(id, int(GS.f("tr_sinal", 0)) >= 0)

## a missão abre lembrando do que veio antes; quem vem embalado ganha chance, quem vem queimado perde moral
static func eco(M, id: String) -> void:
	if not ECO.has(id) or bool(GS.f("tr_eco_" + id, false)): return
	var e: Array = ECO[id]
	var r := res(String(e[0]))
	if r == "": return
	GS.setf("tr_eco_" + id, true)
	await M.narrate(String(e[1] if r == "bem" else e[2]))
	if r == "bem":
		GS.setf("azar_" + GS.current, maxi(int(GS.f("azar_" + GS.current, 0)), 2))
		GS.toast.emit("Embalado: +16% no próximo teste", "xp")
	else:
		GS.mexe({"moral": -3}, "fama do último vexame", GS.current)

## resumo pro painel de missão: o que dá pra fazer agora e o que tá trancado
static func painel() -> String:
	var agora: Array = []; var tranc: Array = []
	for k in NOS.keys():
		if feito(k) or not NOS[k].get("npc", false): continue
		if k in ["uelinton", "zizico"] and int(GS.f("dia", 2)) < 4: continue   # abertura gradual: chegam na quinta
		if livre(k): agora.append(String(NOS[k]["t"]))
		else: tranc.append("%s%s" % [String(NOS[k]["t"]), trava(k)])
	var s := ""
	if agora.size() > 0: s += "Trilha aberta: " + "; ".join(agora.slice(0, 3)) + "."
	if tranc.size() > 0: s += " Trancada: " + String(tranc[0]) + "."
	return s.strip_edges()
