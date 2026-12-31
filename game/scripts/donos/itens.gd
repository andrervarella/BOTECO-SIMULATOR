extends RefCounted
class_name Itens
## BUGIGANGAS (31/12/2026): item bom sempre vem com defeito. Dois espaços por personagem, e o que se veste aparece no boneco.
## fx soma nos testes de conversa (0.1 = 10%); mao soma na dificuldade dos minigames (negativo ajuda).
const VAGAS := 2
const I := {
	"Cueca da sorte": {"ic": 0, "bom": "Uma vez por dia, a conversa perdida ganha outra chance.", "ruim": "O Fiado sente o cheiro e rouba R$ 2 toda manhã.", "segunda": true, "manha": -2.0, "veste": "cueca"},
	"Correntão de ferradura": {"ic": 1, "bom": "Lábia e marra +12%. Ouro de verdade, segundo o Tico.", "ruim": "Solta tinta e atrai o Tico: ele cobra R$ 4 de 'aluguel' toda manhã.", "fx": {"labia": 0.12, "marra": 0.12, "resenha": 0.08}, "manha": -4.0, "veste": "correntao"},
	"Óculos do Brutão": {"ic": 2, "bom": "Coragem, marra e pulso +12%. Ninguém vê o medo.", "ruim": "Você também não vê nada: minigame fica mais difícil.", "fx": {"coragem": 0.12, "marra": 0.12, "pulso": 0.12}, "mao": 0.3, "veste": "oculos"},
	"Quepe do Sargento": {"ic": 3, "bom": "Lábia e pulso +12%. O povo obedece antes de pensar.", "ruim": "O bar cala a boca quando você entra: paquera e resenha -12%.", "fx": {"labia": 0.12, "pulso": 0.12, "paquera": -0.12, "resenha": -0.12}, "veste": "quepe"},
	"Microfone do Expedito": {"ic": 4, "bom": "Lábia, paquera e resenha +10%. Tudo soa importante.", "ruim": "Tá sempre ligado: burrada custa o dobro de moral.", "fx": {"labia": 0.1, "paquera": 0.1, "resenha": 0.1}, "eco": true, "mao_ic": 0},
	"Chave 13": {"ic": 5, "bom": "Mão firme: minigame fica mais fácil.", "ruim": "Você aponta ela pro cliente quando fala: lábia -8%.", "fx": {"labia": -0.08}, "mao": -0.3, "mao_ic": 1},
	"Toalha": {"ic": 6, "bom": "Paciência +12%. Enxuga copo, suor e lágrima.", "ruim": "Ninguém teme homem de paninho: pulso -8%.", "fx": {"paciencia": 0.12, "pulso": -0.08}},
	"Caderneta de fiado": {"ic": 7, "bom": "Pulso +12%. Tá tudo escrito.", "ruim": "O povo muda de calçada: resenha -8%.", "fx": {"pulso": 0.12, "resenha": -0.08}, "mao_ic": 3},
	"Relógio duvidoso": {"ic": 8, "bom": "Mais 1 ação por turno.", "ruim": "Atrasa, adianta e mente: todo teste -6%.", "acao": 1, "tudo": -0.06},
	"Mala": {"ic": 9, "bom": "Homem de mala dá pena: lábia +8%.", "ruim": "Homem de mala parece que tá fugindo: coragem -8%.", "fx": {"labia": 0.08, "coragem": -0.08}, "mao_ic": 2},
	"Macacão sujo": {"ic": 10, "bom": "Marra +10%. Graxa impõe respeito.", "ruim": "Graxa não impõe romance: paquera -15%.", "fx": {"marra": 0.1, "paquera": -0.15}},
}

static func usa(pid: String) -> Array: return GS.chars[pid].get("eq", []) if GS.chars.has(pid) else []
static func tem(pid: String, nome: String) -> bool: return nome in usa(pid)
static func _ativos(pid: String) -> Array:
	return usa(pid).filter(func(n: String) -> bool: return I.has(n) and GS.has(n, pid)).map(func(n: String) -> Dictionary: return I[n])
static func soma(pid: String, campo: String) -> float:
	var s := 0.0
	for d: Dictionary in _ativos(pid): s += float(d.get(campo, 0.0))
	return s
static func liga(pid: String, campo: String) -> bool: return _ativos(pid).any(func(d: Dictionary) -> bool: return bool(d.get(campo, false)))
static func teste(pid: String, attr: String) -> float:
	var a := attr
	if GS.canon(pid, attr) != "": a = GS.canon(pid, attr)
	var s := soma(pid, "tudo")
	for d: Dictionary in _ativos(pid): s += float((d.get("fx", {}) as Dictionary).get(a, 0.0))
	return s

## Bota ou tira. Devolve "" se deu certo, ou o motivo de não dar.
static func alterna(pid: String, nome: String) -> String:
	var l: Array = usa(pid).duplicate()
	if nome in l: l.erase(nome)
	elif l.filter(func(n: String) -> bool: return GS.has(n, pid)).size() >= VAGAS: return "Só cabem %d bugigangas. Tire uma primeiro." % VAGAS
	else: l.append(nome)
	GS.chars[pid]["eq"] = l.filter(func(n: String) -> bool: return GS.has(n, pid)); GS.changed.emit()
	return ""

## Ganhou item novo no meio da história: já veste se tiver vaga, pra pessoa ver o que mudou.
static func ganha(M, pid: String, nome: String) -> void:
	if GS.has(nome, pid): return
	GS.give(nome, pid)
	if usa(pid).size() < VAGAS: alterna(pid, nome)
	if M == null or M.auto or not I.has(nome): return
	Sfx.play("premio", -4)
	M._banner("BUGIGANGA NOVA", nome.to_upper())
	GS.toast.emit(String(I[nome]["bom"]), "xp"); GS.toast.emit(String(I[nome]["ruim"]), "loss")

## Segunda chance do dia (cueca da sorte).
static func segunda(pid: String) -> bool:
	var d := int(GS.f("dia", 2))
	if not liga(pid, "segunda") or int(GS.f("cueca_dia_" + pid, 0)) == d: return false
	GS.setf("cueca_dia_" + pid, d); return true

## O defeito cobra de manhã. Devolve a frase do narrador ("" = nada).
static func manha() -> String:
	var L := []
	for pid in ["adilson", "tonhao", "osvaldo"]:
		var c := -soma(pid, "manha")
		if c <= 0.0: continue
		c = minf(c, float(GS.c(pid)["money"]))
		if c > 0.0: GS.add_money(-c, pid, "defeito da bugiganga")
		if tem(pid, "Cueca da sorte") and tem(pid, "Correntão de ferradura"): L.append("O Fiado levou a cueca, o Tico cobrou o correntão, e o %s acordou %s mais pobre." % [GS.NAMES[pid], GS.brl(c)])
		elif tem(pid, "Cueca da sorte"): L.append(["O Fiado seguiu o cheiro da cueca da sorte e levou %s do bolso.", "A cueca da sorte sumiu do varal. O Fiado cobrou %s de resgate."][randi() % 2] % GS.brl(c))
		else: L.append("O Tico passou cedo pra cobrar o aluguel do correntão: %s. Ele chama de garantia estendida." % GS.brl(c))
	return " ".join(L)

static var _tx := {}
static func tex(n: String) -> Texture2D:
	if not _tx.has(n): _tx[n] = load("res://assets/donos/%s.png" % n)
	return _tx[n]
static func icone(nome: String) -> AtlasTexture:
	var a := AtlasTexture.new(); a.atlas = tex("itens"); a.region = Rect2(int(I[nome]["ic"]) * 64, 0, 64, 64); return a

# ------------------------------------------------------------------ aparece no boneco
## Pontos do corpo na célula de 64x64, por personagem: topo da cabeça, olho, pescoço, cintura, mão (y) e abertura da mão (x).
const CORPO := {
	"adilson": {"top": -1, "olho": 9, "pes": 21, "cin": 37, "mao": 45, "ab": 13, "lad": 3},
	"tonhao": {"top": 0, "olho": 11, "pes": 22, "cin": 40, "mao": 48, "ab": 21, "lad": 4},
	"osvaldo": {"top": 1, "olho": 13, "pes": 24, "cin": 43, "mao": 48, "ab": 20, "lad": 4}}
const COL := {"quepe": 0, "oculos": 1, "correntao": 2, "cueca": 3}

class Roupa extends Node2D:
	var a      # Actor
	var _chave := ""
	func _process(_d: float) -> void:
		if a == null or a.sprite == null: return
		var k := "%s|%s|%d|%s" % [a.pid, a.facing, a.sprite.frame, str(Itens.usa(a.pid))]
		if k != _chave: _chave = k; queue_redraw()
	func _draw() -> void:
		if not Itens.CORPO.has(a.pid) or not String(a.sprite.animation).get_slice("_", 0) in ["idle", "walk"]: return
		var c: Dictionary = Itens.CORPO[a.pid]; var f: String = a.facing
		var lin := {"s": 0, "e": 1, "w": 1, "n": 2}; var vira := f == "w"
		var o := Vector2(-32, -62)
		for d: Dictionary in Itens._ativos(a.pid):
			var v := String(d.get("veste", ""))
			if v != "":
				var y: float = {"quepe": float(c["top"]) - 1.0, "oculos": float(c["olho"]) - 1.0, "correntao": float(c["pes"]), "cueca": float(c["cin"])}[v]
				var x := 32.0 - (8.0 if v == "quepe" or (v == "correntao" and f == "s") else (7.0 if v == "cueca" or f != "s" else 6.0))
				if v == "cueca" and f in ["e", "w"]: x = 28.0
				if v == "oculos" and f in ["e", "w"]: x = 27.0
				_peca(Itens.tex("veste"), Rect2(int(Itens.COL[v]) * 16, int(lin[f]) * 16, 16, 16), o + Vector2(x, y), vira)
			if d.has("mao_ic") and f != "n":
				var mx := 32.0 + (float(c["ab"]) if f == "s" else float(c["lad"])) - 8.0
				_peca(Itens.tex("mao"), Rect2(int(d["mao_ic"]) * 16, 0, 16, 16), o + Vector2(mx, float(c["mao"]) - (12.0 if int(d["mao_ic"]) == 0 else 5.0)), vira)
	func _peca(t: Texture2D, r: Rect2, p: Vector2, vira: bool) -> void:
		if vira: draw_set_transform(Vector2.ZERO, 0, Vector2(-1, 1))      # espelha em volta do meio da célula
		draw_texture_rect_region(t, Rect2(p, Vector2(16, 16)), r)
		if vira: draw_set_transform(Vector2.ZERO)

static func veste(a) -> void:
	if not CORPO.has(a.pid) or a.sprite == null: return
	var r := Roupa.new(); r.a = a; r.name = "roupa"; a.sprite.add_child(r)
