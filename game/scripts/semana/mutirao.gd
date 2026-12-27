extends RefCounted
class_name Mutirao
## MUTIRÃO DA LATA (22/12/2026): o quadro de papelão que o Osvaldo pendurou do lado da lata "Salve o Bar".
## Todo dia (de quarta a domingo) tem 1 bico pra cada um: Adilson de manhã, Tonhão à tarde, Osvaldo à noite.
## Cada bico cumprido põe dinheiro na lata. Os três no mesmo dia: um vizinho doa uma melhoria que APARECE no bar.
## Os bicos são as ações que o jogo já tem; o quadro só dá direção e prêmio (dá pra ignorar sem perder a história).

const DP := preload("res://scripts/semana/despejo.gd")
const DIA1 := 3   # abre na quarta: terça ainda é só o povo do bar (uma coisa por vez)
const ORDEM := ["adilson", "tonhao", "osvaldo"]
const HORA := {"adilson": "MANHÃ", "tonhao": "TARDE", "osvaldo": "NOITE"}
const PAGA := [2.0, 3.0, 5.0]   # 1º, 2º e 3º bico do dia

## id: quem faz, texto, ícone, onde (mapa), quem procurar (npc ou lugar), a partir de que dia,
## e com que começo de ação (S._acao) conta como feito.
const BICOS := {
	"obra": {"pid": "adilson", "t": "Dar uma força na obra do Vardeci", "ic": "tijolo", "map": "rua", "alvo": "casa", "feito": ["ajudou na obra", "viveu um causo na obra"]},
	"latinha": {"pid": "adilson", "t": "Disputar latinha com o Jurandir", "ic": "latinha", "map": "rua", "alvo": "jurandir", "feito": ["disputou latinha"]},
	"ouvido": {"pid": "adilson", "t": "Descobrir uma fofoca nova", "ic": "fofoca", "map": "rua", "alvo": "bira", "feito": ["ficou sabendo"]},
	"sinuca_a": {"pid": "adilson", "t": "Jogar uma sinuca valendo", "ic": "sinuca", "map": "bar", "alvo": "sinuca", "feito": ["ganhou na sinuca", "perdeu na sinuca"]},
	"entrega": {"pid": "adilson", "t": "Fazer entrega com o Uélinton", "ic": "entrega", "map": "rua", "alvo": "uelinton", "dia": 4, "feito": ["fez entrega"]},
	"cliente": {"pid": "tonhao", "t": "Atender o cliente da oficina", "ic": "chave", "map": "oficina", "alvo": "@cliente", "feito": ["atendeu o"]},
	"truco": {"pid": "tonhao", "t": "Jogar truco com o Seu Firmino", "ic": "carta", "map": "rua", "alvo": "firmino", "feito": ["jogou truco"]},
	"ze": {"pid": "tonhao", "t": "Encarar uma cilada do Zé Maria", "ic": "ze", "map": "bar", "alvo": "zemaria", "feito": ["encarou o Zé"]},
	"balcao": {"pid": "osvaldo", "t": "Tocar o balcão com a casa cheia", "ic": "cerveja", "map": "bar", "alvo": "balcao", "feito": ["tocou o balcão"]},
	"chato": {"pid": "osvaldo", "t": "Resolver o chato do dia", "ic": "chato", "map": "bar", "alvo": "@chato", "feito": ["resolveu o chato"]},
	"tv": {"pid": "osvaldo", "t": "Botar o jogo na TV pro povo", "ic": "tv", "map": "bar", "alvo": "radio", "feito": ["viu o jogo"]},
}

## As melhorias, na ordem em que os vizinhos aparecem. [id, nome, quem doa, a história]
const MELHORIAS := [
	["varal", "Varal de luzinha", "cotinha", "A Dona Cotinha atravessou a rua com uma caixa de luzinha do Natal de 1998. Metade acende. A outra metade 'é charme'. O bar parece festa, mesmo vazio."],
	["ventilador", "Ventilador do Del Rey", "tonhao", "O Tonhão montou um ventilador com a hélice do radiador e a calota do Del Rey. Refresca três mesas e o carro ferve mais rápido. Todo mundo achou justo."],
	["tv", "TV nova", "nelsinho", "O Nelsinho doou uma TV fininha. 'Caiu do caminhão, mermão.' Ninguém perguntou qual caminhão. O Expedito perguntou, e o bar inteiro mudou de assunto."],
	["jukebox", "Jukebox do Bira", "bira", "O Bira FM doou a jukebox velha da rádio. Só tem brega, forró e uma ficha presa desde 2003. O Genivaldo já chorou nela duas vezes."],
	["letreiro", "Letreiro novo", "vardeci", "O Vardeci pintou o letreiro: 'BOTECO DO OSVARDO'. O Osvaldo olhou, respirou fundo e mandou pendurar. 'Se consertar ele cobra de novo.'"],
]

static func dia() -> int: return int(GS.f("dia", 2))
static func ativo() -> bool: return GS.step == "semana" and dia() >= DIA1
static func hoje() -> Dictionary:
	var d: Dictionary = GS.f("mut_hoje", {})
	return d if int(d.get("dia", 0)) == dia() else {}
static func bico(pid: String) -> Dictionary: return BICOS.get(String(hoje().get(pid, "")), {})
static func estado(pid: String) -> String: return String(hoje().get("st_" + pid, ""))   # "" | "feito" | "perdido"
static func feitos() -> int:
	var n := 0
	for p in ORDEM: n += 1 if estado(p) == "feito" else 0
	return n
static func tem(id: String) -> bool: return id in (GS.f("mut_melhorias", []) as Array)
static func n_melhorias() -> int: return (GS.f("mut_melhorias", []) as Array).size()
static func proxima() -> Array:
	for m in MELHORIAS:
		if not tem(String(m[0])): return m
	return []

static func _serve(id: String) -> bool:
	if dia() < int(BICOS[id].get("dia", DIA1)): return false
	if id == "obra" and int(GS.f("obra_pct", 35)) >= 100: return false
	return true

static func _sorteia(pid: String, menos: Array) -> String:
	var pool := []
	for id in BICOS:
		if BICOS[id]["pid"] == pid and _serve(id) and not (id in menos): pool.append(id)
	return "" if pool.is_empty() else String(pool[randi() % pool.size()])

## Começo do dia: três papeizinhos novos (sem repetir os de ontem).
static func novo_dia() -> void:
	if not ativo() or not hoje().is_empty(): return
	var ontem: Dictionary = GS.f("mut_hoje", {})
	var d := {"dia": dia()}
	for p in ORDEM: d[p] = _sorteia(p, [String(ontem.get(p, ""))])
	GS.setf("mut_hoje", d)

static func pode_trocar(pid: String) -> bool:
	return not hoje().is_empty() and estado(pid) == "" and not bool(hoje().get("trocou", false)) and ORDEM.find(pid) >= int(GS.f("turno", 0))
## Uma troca por dia: arranca o papel e vem outro.
static func troca(pid: String) -> bool:
	if not pode_trocar(pid): return false
	var d := hoje()
	var n := _sorteia(pid, [String(d[pid])])
	if n == "": return false
	d[pid] = n; d["trocou"] = true
	GS.setf("mut_hoje", d)
	return true

## Chamado em toda ação gasta. Devolve true se cumpriu o bico de agora.
static func confere(acao: String) -> bool:
	var pid: String = GS.current
	if acao.begins_with("tocou o balcão"): GS.setf("mut_balc", 1)
	if hoje().is_empty() or estado(pid) != "": return false
	var b := bico(pid)
	for ini in b.get("feito", []):
		if acao.begins_with(String(ini)):
			var d := hoje()
			var v: float = PAGA[feitos()]
			d["st_" + pid] = "feito"
			GS.setf("mut_hoje", d)
			GS.setf("lata_bar", DP.lata() + v)
			GS.setf("mut_total", int(GS.f("mut_total", 0)) + 1)
			return true
	return false

static func fecha_turno(pid: String) -> void:
	if hoje().is_empty() or estado(pid) != "": return
	var d := hoje(); d["st_" + pid] = "perdido"
	GS.setf("mut_hoje", d)

## Quem (ou o quê) procurar agora, com os coringas resolvidos.
static func alvo(pid: String) -> String:
	var a := String(bico(pid).get("alvo", ""))
	if a == "@cliente": return String(GS.f("cliente", ""))
	if a == "@chato": return String(GS.f("chato", ""))
	return a

# ------------------------------------------------------------------ cenas
static func abre_quadro(S, M) -> void:
	if not ativo(): return
	novo_dia()
	if not bool(GS.f("mut_apresentou", false)):
		GS.setf("mut_apresentou", true)
		await M.say("osvaldo", "Ô magrelo, para aí. Pendurei um papelão do lado da lata. Todo dia tem um serviço pra cada um: tu de manhã, o Tonhão de tarde e eu de noite.", "mut_1")
		await M.say("osvaldo", "Cumpriu, entra dinheiro na lata. Se os três cumprirem, os vizinhos ajudam o bar. Se ninguém cumprir, eu escrevo o nome de vocês no papelão. Bem grande.", "mut_2")
	await M.mostra_mutirao()

## Os três cumpriram: o vizinho aparece com a melhoria.
const ENTREGA := {"cotinha": "Essa luzinha é do Natal de noventa e oito. Metade acende. A outra metade sabe segredo demais.", "tonhao": "Ventilador de Del Rey, meu rei! Refresca, faz barulho e vaza óleo. Completo!", "nelsinho": "Caiu do caminhão, rapá. Com nota, com controle e com o caminhão andando.", "bira": "Meu ouvinte, essa jukebox só toca sofrência. A ficha entra, a lágrima sai.", "vardeci": "Caprichemo nas letra, patrão! Os erro é de propósito, que é pra chamar as atenção."}
static func premio(S, M) -> void:
	if hoje().is_empty() or feitos() < 3 or bool(hoje().get("premio", false)): return
	var d := hoje(); d["premio"] = true; GS.setf("mut_hoje", d)
	var m := proxima()
	if m.is_empty(): return
	var L: Array = (GS.f("mut_melhorias", []) as Array).duplicate(); L.append(String(m[0]))
	GS.setf("mut_melhorias", L)
	if M.map_id == "bar": Maps.poe_melhorias(M.map_data["node"])
	Sfx.play("vitoria", -3)
	if ENTREGA.has(m[2]): await M.say(String(m[2]), String(ENTREGA[m[2]]))
	await M.cartao_melhoria(m)
	GS.mexe({"moral": 6}, "mutirão completo", "osvaldo")

## Noite do Osvaldo: bar mais bonito e vantagens de nível trazem um dinheirinho.
static func noite() -> void:
	var v: float = 3.0 * n_melhorias() + Vantagens.soma("osvaldo", "caixa")
	if v > 0.0: GS.add_money(v, "osvaldo", "freguês novo no bar")

static func linha_final() -> String:
	var n := n_melhorias()
	return "Mutirão da Lata: %d bicos cumpridos, %d de %d melhorias no bar%s" % [int(GS.f("mut_total", 0)), n, MELHORIAS.size(), "." if n < MELHORIAS.size() else ". O Osvaldo chorou. Disse que era a cebola."]

# ------------------------------------------------------------------ missão da tela (um objetivo por vez)
const DIAS := {2: "TERÇA", 3: "QUARTA", 4: "QUINTA", 5: "SEXTA", 6: "SÁBADO", 7: "DOMINGO"}
const META := {   # o capítulo do Adilson, na frase mais curta possível: [texto, onde, quem]
	2: ["Arrumar o primeiro bico", "bar", "osvaldo"], 3: ["Fazer R$ 30 hoje", "bar", "osvaldo"], 4: ["Juntar R$ 60 pra pensão", "bar", "osvaldo"],
	5: ["Tirar o Del Rey do guincho", "oficina", "tonhao"],
}
## {cab, t, premio, ic, map, alvo}
static func missao(M) -> Dictionary:
	if GS.step != "semana":
		return {"cab": "MISSÃO", "t": M.story.objective(), "premio": "", "ic": "", "map": M.story.marker_map(), "alvo": M.story.marker_target()}
	var pid: String = GS.current
	var ac := maxi(0, int(GS.f("acoes", 0)))
	var o := {"cab": "%s, %s" % [DIAS.get(dia(), ""), HORA[pid]], "acoes": ac, "premio": "", "ic": "", "map": "", "alvo": "", "t": ""}
	if ativo() and estado(pid) == "" and not bico(pid).is_empty():
		var b := bico(pid)
		o["t"] = b["t"]; o["ic"] = b["ic"]; o["map"] = b["map"]; o["alvo"] = alvo(pid)
		o["premio"] = "+%s na lata" % GS.brl(PAGA[feitos()])
		if feitos() == 2: o["premio"] += " + melhoria do bar"
	elif pid == "adilson" and _meta_aberta():
		var m: Array = META[dia()]
		o["t"] = m[0]; o["ic"] = "estrela"; o["map"] = m[1]; o["alvo"] = m[2]
		if dia() in [3, 4]: o["premio"] = "Tem %s" % GS.brl(_feito_hoje() if dia() == 3 else float(GS.c("adilson")["money"]))
	elif pid == "tonhao" and not bool(GS.f("cliente_feito", false)):
		o["t"] = "Atender o cliente da oficina"; o["ic"] = "chave"; o["map"] = "oficina"; o["alvo"] = String(GS.f("cliente", ""))
	elif pid == "osvaldo" and dia() == 2 and int(GS.f("mut_balc", 0)) == 0:
		o["t"] = "Tocar o balcão"; o["ic"] = "cerveja"; o["map"] = "bar"; o["alvo"] = "balcao"
	elif not DP.salvo():
		o["t"] = "Livre: gaste as ações como quiser"; o["ic"] = "lata"; o["premio"] = "Falta %s pra salvar o bar" % GS.brl(DP.falta())
	else:
		o["t"] = "Bar salvo! Aproveite o bairro"; o["ic"] = "estrela"
	return o
static func _feito_hoje() -> float: return maxf(0.0, float(GS.c("adilson")["money"]) - float(GS.f("cap_din0_%d" % dia(), 0.0)))
static func _meta_aberta() -> bool:
	match dia():
		2: return _feito_hoje() <= 0.0
		3: return _feito_hoje() < 30.0
		4: return float(GS.c("adilson")["money"]) < 60.0
		5: return bool(GS.f("dr_guinchado", false))
	return false
