extends Control
## BALCÃO DE VERDADE (21/12/2026): cada coisa tem um gesto próprio, como nos jogos de bar de sucesso.
## - Fila de até 3 fregueses do bairro, cada um pedindo em gíria, com paciência correndo.
## - CERVEJA: segura o dedo para virar a garrafa e encher o copo americano; solta na linha.
##   Rápido demais vira espuma; passou, transborda.
## - PINGA: dose no copinho, mão firme; às vezes o freguês pede "pro santo".
## - COXINHA: a pinça passeia pela estufa; toca na hora em que ela está em cima de uma boa (fuja da de ontem).
## - ESPETINHO: na brasa; toca para virar e toca de novo para tirar, os dois lados dourados.
## - ENTREGA: arrasta o pedido para cima, para o freguês certo, com a força certa.
##   Forte demais, passa direto e cai no colo de alguém.
## - O CHATO DO DIA atrapalha: muda o pedido no meio e deixa a fila impaciente.

signal finished(result: Dictionary)

const ITENS := {"cerveja": ["Cerveja", 9.0], "pinga": ["Pinga", 5.0], "coxinha": ["Coxinha", 7.0], "espeto": ["Espetinho", 10.0]}
const ORDEM_EST := ["cerveja", "pinga", "coxinha", "espeto"]
const GIRIA := {
	"cerveja": ["Desce uma loira suada!", "Uma gelada, que eu tô derretendo!", "Me vê uma estupidamente!", "A breja, Osvaldo. A semana foi braba."],
	"pinga": ["Uma branquinha pra alma!", "Me vê a marvada. Com colarinho de dedo.", "Uma purinha. Sem frescura.", "Uma daquela que matou o guarda!"],
	"coxinha": ["Uma bomba de frango!", "Me vê aquela em formato de gota.", "Uma coxinha. A de HOJE, hein!"],
	"espeto": ["Um espetinho bem passado!", "Um churrasquinho, que eu tô sem almoço.", "Um espeto que não seja do Cícero."],
}
const BEM := ["Isso que é serviço!", "Ô Osvaldo, tu é o cara!", "No capricho!", "Assim eu volto amanhã!", "Até parece bar de shopping!"]
const FREGUESES := ["genivaldo", "gumercindo", "firmino", "naldo", "nelsinho", "tonhao", "zemaria", "padre", "beto", "bira"]
const CHATO_MUDA := ["Mudei de ideia! Agora quero %s.", "Pensando bem... me vê %s.", "Não, não! Troca por %s!"]

var paciencia := 3
var total := 6
var rush := false
var chato := ""
var autoplay := false

var slots := [{}, {}, {}]           # freguês em cada lugar do balcão
var fila := []                      # quem ainda vai chegar
var spawn_t := 0.5
var servidos := 0
var ok := 0
var perfeitos := 0
var money := 0.0
var chegaram := 0
var est := ""                       # estação aberta (gesto em andamento)
var g := {}                         # estado do gesto
var pronto := {}                    # pedido pronto no balcão, esperando o deslize
var drag := false
var drag_pts := []
var cseq := 0
var cseq_t := 9.0
var santos := []                    # "pro santo": gole caindo no chão + poça + aureolinha
var flutua := []                    # textos que sobem (+R$ 9, "TRANSBORDOU!")
var estrelas := []
var msg := ""
var msg_t := 0.0
var _t := 0.0
var _shake := 0.0
var _bg: Texture2D
var _ic := {}
var _spr := {}
var _font: Font
var _fim := false
var _auto_t := 0.0
var _press := false
var mesa := []                      # o elenco sentado nas mesas, animado no fundo
var reacao := ""
var reacao_t := -9.0

var liberados: Array = ORDEM_EST.duplicate()   # curva gradual: no primeiro dia só bebida

func _init(p_pac: int, p_total := 6, p_rush := false, p_chato := "", p_itens: Array = []) -> void:
	paciencia = p_pac; total = p_total; rush = p_rush; chato = p_chato
	if not p_itens.is_empty(): liberados = p_itens

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load(BarFundo.BG)
	for k in ["cerveja", "pinga", "coxinha"]:
		_ic[k] = load("res://assets/ui/minigames/itens/%s.png" % k)
	_ic["espeto"] = load("res://assets/ui/minigames/itens/calabresa.png")
	var pool: Array = FREGUESES.duplicate(); pool.shuffle()
	for i in total:
		var pid: String = pool[i % pool.size()]
		fila.append(pid)
	if chato != "" and chato in FREGUESES:
		fila.insert(mini(2, fila.size()), chato)
		fila.resize(total)
	mesa = BarFundo.sorteia(fila)
	msg = "INTERVALO DO JOGO! Todo mundo quer beber ao mesmo tempo!" if rush else "Abre o balcão! Toque no item, faça o gesto e arraste pro freguês."
	msg_t = 3.0

# ------------------------------------------------------------------ ritmo
func _pat_max() -> float:
	var b := (9.0 if rush else 13.0) + 1.2 * paciencia - 1.5 * float(GS.f("mg_handicap", 0.0))
	return clampf(b, 6.0, 20.0)

func _process(delta: float) -> void:
	_t += delta; cseq_t += delta; msg_t -= delta
	_shake = maxf(0.0, _shake - delta * 3.0)
	if _fim:
		queue_redraw(); return
	# chegada de fregueses
	spawn_t -= delta
	if spawn_t <= 0.0 and fila.size() > 0:
		for i in 3:
			if slots[i].is_empty():
				_chega(i); break
		spawn_t = (1.6 if rush else 2.6) + randf() * 1.2
	# paciência
	var tem_chato := false
	for s in slots:
		if not s.is_empty() and s["pid"] == chato: tem_chato = true
	for i in 3:
		var s: Dictionary = slots[i]
		if s.is_empty(): continue
		var vel := 1.0 + (0.35 if tem_chato and s["pid"] != chato else 0.0)
		if est != "" or not pronto.is_empty(): vel *= 0.85          # enquanto você trabalha, eles esperam um pouco melhor
		s["pat"] -= delta * vel
		s["hop"] = maxf(0.0, s["hop"] - delta)
		if s["pid"] == chato and not s.get("mudou", false) and s["pat"] < s["pat_max"] * 0.6:
			s["mudou"] = true
			var outros: Array = liberados.duplicate(); outros.erase(s["item"])
			if outros.is_empty(): outros = [s["item"]]
			s["item"] = outros[randi() % outros.size()]
			s["fala"] = CHATO_MUDA[randi() % CHATO_MUDA.size()] % String(ITENS[s["item"]][0]).to_lower()
			s["hop"] = 0.6
			_aviso("O chato mudou o pedido!", UiTheme.YELLOW)
			Sfx.play("meme_boing", -6)
		if s["pat"] <= 0.0:
			_vai_embora(i, "Cansei! Vou no bar do Juvenal!")
	_gesto_tick(delta)
	_desliza_tick(delta)
	for f in flutua: f["t"] += delta
	for sa in santos: sa["t"] += delta
	santos = santos.filter(func(sa): return sa["t"] < 2.4)
	flutua = flutua.filter(func(f): return f["t"] < 1.2)
	for e in estrelas: e["t"] += delta
	estrelas = estrelas.filter(func(e): return e["t"] < 0.7)
	if autoplay: _auto(delta)
	if fila.is_empty() and _vazios() == 3 and est == "" and pronto.is_empty():
		_termina()
	queue_redraw()

func _vazios() -> int:
	var n := 0
	for s in slots: if s.is_empty(): n += 1
	return n

func _chega(i: int) -> void:
	var pid: String = fila.pop_front()
	chegaram += 1
	var item: String = liberados[randi() % liberados.size()]
	var pm := _pat_max() * (0.75 if pid == chato else 1.0)
	var usadas_f := []
	for o in slots: if not o.is_empty(): usadas_f.append(o["fala"])
	var falas: Array = GIRIA[item].filter(func(f): return not usadas_f.has(f))
	if falas.is_empty(): falas = GIRIA[item]
	slots[i] = {"pid": pid, "item": item, "fala": falas[randi() % falas.size()], "pat": pm, "pat_max": pm, "hop": 0.5}
	if not _spr.has(pid) and ResourceLoader.exists("res://assets/chars/%s.png" % pid):
		_spr[pid] = load("res://assets/chars/%s.png" % pid)
	if pid == chato: _aviso("Chegou o chato do dia: %s" % GS.NAMES.get(pid, pid), UiTheme.YELLOW)

func _vai_embora(i: int, fala: String) -> void:
	var s: Dictionary = slots[i]
	_aviso("%s: \"%s\"" % [String(GS.NAMES.get(s["pid"], s["pid"])).split(" ")[0], fala], UiTheme.RED)
	Sfx.play("fracasso", -10)
	cseq = 0
	servidos += 1
	slots[i] = {}

func _termina() -> void:
	_fim = true
	msg = "FECHOU O MOVIMENTO! %d de %d servidos no capricho. %s no caixa." % [ok, total, GS.brl(money)]
	msg_t = 9.0
	await get_tree().create_timer(1.8).timeout
	if is_inside_tree():
		finished.emit({"ok": ok, "total": total, "money": money, "perfeitos": perfeitos})

func _aviso(t: String, col := UiTheme.CREAM) -> void:
	msg = t; msg_t = 2.2
	flutua.append({"txt": "", "p": Vector2.ZERO, "t": 9.0, "c": col})   # placeholder (não desenha)

# ------------------------------------------------------------------ geometria
func _geo() -> Dictionary:
	var W := size.x; var H := size.y
	var k := maxf(W / 688.0, H / 384.0)
	var off := Vector2((W - 688.0 * k) / 2.0, (H - 384.0 * k) / 2.0)
	var by := off.y + 300.0 * k
	return {"W": W, "H": H, "k": k, "off": off, "by": by}

func _slot_x(i: int) -> float: return size.x * (0.24 + 0.26 * i)

func _est_rect(j: int) -> Rect2:
	var W := size.x; var H := size.y
	var w := minf(70.0, W / 9.0)
	var x0 := W * 0.04
	return Rect2(x0 + j * (w + 8), H - w - 8, w, w)

func _pronto_pos0() -> Vector2: return Vector2(size.x * 0.62, size.y - 44)

# ------------------------------------------------------------------ entrada
func _gui_input(e: InputEvent) -> void:
	if _fim: return
	var p := Vector2.ZERO
	var down := false; var up := false; var move := false
	if e is InputEventScreenTouch:
		p = e.position; down = e.pressed; up = not e.pressed
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		p = e.position; down = e.pressed; up = not e.pressed
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		p = e.position; move = true
	else:
		return
	accept_event()
	if down:
		if _press: return            # toque e mouse emulado chegam duplicados
		_press = true
		_toque(p)
	elif up:
		if not _press: return
		_press = false
		_solta(p)
	elif move and drag:
		drag_pts.append([p, _t])
		if drag_pts.size() > 6: drag_pts.pop_front()
		pronto["p"] = p

func _toque(p: Vector2) -> void:
	if est != "":
		_gesto_toque(p); return
	if not pronto.is_empty() and not pronto.get("andando", false):
		if p.distance_to(pronto["p"]) < 60.0:
			drag = true; drag_pts = [[p, _t]]
		return
	if not pronto.is_empty(): return
	for j in liberados.size():
		if _est_rect(j).grow(4).has_point(p):
			_abre(liberados[j]); return

func _solta(p: Vector2) -> void:
	if est != "":
		_gesto_solta(); return
	if drag:
		drag = false
		var v := Vector2.ZERO
		if drag_pts.size() >= 2:
			var a: Array = drag_pts[0]; var b: Array = drag_pts[drag_pts.size() - 1]
			var dt: float = maxf(0.016, float(b[1]) - float(a[1]))
			v = (Vector2(b[0]) - Vector2(a[0])) / dt
		_lanca(v)

# ------------------------------------------------------------------ gestos
func _abre(k: String) -> void:
	est = k
	Sfx.play("clique", -6)
	match k:
		"cerveja", "pinga":
			g = {"seg": false, "ang": 0.0, "liq": 0.0, "esp": 0.0, "fim": -1.0, "pinga": k == "pinga"}
		"coxinha":
			var c := []
			for i in 5: c.append(randf() < 0.3)      # true = coxinha de ontem
			if not c.has(false): c[randi() % 5] = false
			g = {"cox": c, "pin": 0.0, "fim": -1.0}
		"espeto":
			g = {"lado": [0.0, 0.0], "baixo": 0, "viradas": 0, "fim": -1.0}
			Sfx.play("chiado", -6)

func _gesto_toque(_p: Vector2) -> void:
	match est:
		"cerveja", "pinga":
			if float(g["fim"]) < 0.0: g["seg"] = true
		"coxinha":
			if float(g["fim"]) >= 0.0: return
			var x := _pinca_x()
			var idx := clampi(int(round(x * 4.0)), 0, 4)
			var centro := absf(x * 4.0 - idx) < 0.22
			var ontem: bool = g["cox"][idx]
			g["pego"] = idx
			g["fim"] = 0.0
			if ontem: _resultado(0.0, "Coxinha de ontem! Essa tem idade pra votar!")
			else: _resultado(1.0 if centro else 0.7, "" if centro else "Pegou meio de lado, amassou a ponta.")
		"espeto":
			if float(g["fim"]) >= 0.0: return
			Sfx.play("chiado", -8)
			g["viradas"] = int(g["viradas"]) + 1
			if int(g["viradas"]) == 1:
				g["baixo"] = 1
			else:
				g["fim"] = 0.0
				var a: float = g["lado"][0]; var b: float = g["lado"][1]
				var bom := func(v: float) -> float: return 1.0 if v >= 0.55 and v <= 0.85 else (0.6 if v >= 0.4 and v <= 0.95 else 0.0)
				var q: float = minf(bom.call(a), bom.call(b))
				var txt := ""
				if a > 0.95 or b > 0.95: txt = "Isso é espeto ou carvão de churrasqueira?"
				elif a < 0.4 or b < 0.4: txt = "Tá cru! Ainda tá mugindo!"
				_resultado(q, txt)

func _gesto_solta() -> void:
	if est in ["cerveja", "pinga"] and bool(g.get("seg", false)):
		g["seg"] = false
		g["fim"] = 0.0

func _pinca_x() -> float: return 0.5 - 0.5 * cos(_t * (2.2 + 0.25 * float(GS.f("mg_handicap", 0.0))))

func _gesto_tick(delta: float) -> void:
	if est == "": return
	match est:
		"cerveja", "pinga":
			var pg: bool = g["pinga"]
			var alvo := 1.0 if bool(g["seg"]) else 0.0
			g["ang"] = move_toward(float(g["ang"]), alvo, delta * (2.4 if alvo > 0.5 else 4.0))
			var ang: float = g["ang"]
			var fluxo := maxf(0.0, (ang - 0.35) / 0.65) * (0.75 if pg else 0.42) * (1.0 + 0.12 * float(GS.f("mg_handicap", 0.0)))
			if fluxo > 0.0:
				if not g.get("som", false): g["som"] = true; Sfx.play("despeja", -6)
				g["liq"] = float(g["liq"]) + fluxo * delta * (1.0 if pg else 0.7)
				if not pg: g["esp"] = float(g["esp"]) + fluxo * delta * (0.08 + 0.3 * ang * ang)
			if not pg and float(g["esp"]) > 0.0:   # a espuma assenta devagar
				var as_ := minf(float(g["esp"]), delta * 0.04)
				g["esp"] = float(g["esp"]) - as_; g["liq"] = float(g["liq"]) + as_ * 0.6
			if float(g["liq"]) + float(g["esp"]) > 1.08 and float(g["fim"]) < 0.0:
				g["seg"] = false; g["fim"] = 0.0
			if float(g["fim"]) >= 0.0:
				g["fim"] = float(g["fim"]) + delta
				if float(g["fim"]) > 0.35 and not g.has("res"):
					g["res"] = true
					_avalia_copo()
		"coxinha":
			if float(g["fim"]) >= 0.0: g["fim"] = float(g["fim"]) + delta
		"espeto":
			if float(g["fim"]) < 0.0:
				var b: int = g["baixo"]
				g["lado"][b] = float(g["lado"][b]) + delta * (0.42 + 0.06 * float(GS.f("mg_handicap", 0.0)))
				if float(g["lado"][b]) > 1.15:
					g["fim"] = 0.0; _resultado(0.0, "Queimou! O Fiado roubou o espeto que caiu.")
			else: g["fim"] = float(g["fim"]) + delta

func _avalia_copo() -> void:
	var pg: bool = g["pinga"]
	var liq: float = g["liq"]; var esp: float = g["esp"]
	var tot := liq + esp
	if tot > 1.04:
		Sfx.play("derrama", -4); _shake = 1.0
		reacao = "susto"; reacao_t = _t
		_resultado(0.0, "TRANSBORDOU! O Genivaldo lambeu o balcão." if not pg else "Derramou a pinga! O Firmino chorou de verdade.")
		return
	if pg:
		if tot >= 0.82: _resultado(1.0, "")
		elif tot >= 0.55: _resultado(0.6, "Isso é dose ou amostra grátis?")
		else: _resultado(0.0, "Um dedo de pinga? Tá economizando pra quem?")
		return
	if esp > 0.42: _resultado(0.3, "Só espuma! Isso é cerveja ou sabão em pó?")
	elif tot >= 0.84 and esp >= 0.05 and esp <= 0.3: _resultado(1.0, "")
	elif tot >= 0.84 and esp < 0.05: _resultado(0.7, "Sem colarinho? Cerveja careca!")
	elif tot >= 0.6: _resultado(0.6, "Copo pela metade. O freguês olhou feio.")
	else: _resultado(0.0, "Isso aí é cerveja ou foto de cerveja?")

func _resultado(q: float, txt: String) -> void:
	await get_tree().create_timer(0.45).timeout
	if not is_inside_tree(): return
	var k := est
	est = ""; g = {}
	if q <= 0.0:
		cseq = 0
		Sfx.play("fracasso", -8)
		_aviso(txt, UiTheme.RED)
		return
	if txt != "": _aviso(txt, UiTheme.YELLOW)
	pronto = {"item": k, "q": q, "p": _pronto_pos0(), "v": Vector2.ZERO, "andando": false}
	Sfx.play("garrafa" if k in ["cerveja", "pinga"] else "clique", -6)

# ------------------------------------------------------------------ deslize até o freguês
func _lanca(v: Vector2) -> void:
	if v.y > -120.0:      # empurrãozinho fraco: volta pro lugar
		pronto["p"] = _pronto_pos0()
		_aviso("Arrasta pra cima, na direção do freguês!", UiTheme.CREAM)
		return
	pronto["v"] = v.limit_length(1400.0)
	pronto["andando"] = true
	Sfx.play("desliza", -4)

func _desliza_tick(delta: float) -> void:
	if pronto.is_empty() or not pronto.get("andando", false): return
	var geo := _geo()
	var p: Vector2 = pronto["p"]; var v: Vector2 = pronto["v"]
	p += v * delta
	v = v.move_toward(Vector2.ZERO, 900.0 * delta)
	pronto["p"] = p; pronto["v"] = v
	var linha: float = geo["by"] + 6.0
	if p.y <= linha:
		var vel := v.length()
		var alvo := -1
		for i in 3:
			if absf(p.x - _slot_x(i)) < size.x * 0.12: alvo = i
		if alvo < 0 or slots[alvo].is_empty():
			_queda("Caiu do outro lado do balcão! O Fiado agradece.")
			return
		if vel > 560.0:
			var viz: int = alvo + (1 if alvo < 2 else -1)
			var vit: String = String(GS.NAMES.get(slots[viz]["pid"], "Genivaldo")).split(" ")[0] if not slots[viz].is_empty() else "Genivaldo"
			_shake = 1.0
			Sfx.play("derrama", -4)
			_queda("Forte demais! Passou direto e caiu no colo do %s!" % vit)
			return
		_entrega(alvo)
		return
	if p.x < -40 or p.x > size.x + 40:
		_queda("Saiu voando pro lado! Quase acertou o Fiado.")
		return
	if v.length() < 20.0:
		pronto["andando"] = false
		_aviso("Parou no meio do balcão! Dá mais um empurrão.", UiTheme.CREAM)

func _queda(t: String) -> void:
	reacao = "susto"; reacao_t = _t
	pronto = {}
	cseq = 0
	_aviso(t, UiTheme.RED)
	Sfx.play("meme_bonk", -6)

func _entrega(i: int) -> void:
	var s: Dictionary = slots[i]
	var item: String = pronto["item"]; var q: float = pronto["q"]
	pronto = {}
	if item != s["item"]:
		cseq = 0
		s["hop"] = 0.5
		_aviso("%s: \"Eu pedi isso? Eu tenho cara de quem pede isso?\"" % String(GS.NAMES.get(s["pid"], s["pid"])).split(" ")[0], UiTheme.RED)
		Sfx.play("fracasso", -8)
		s["pat"] = float(s["pat"]) - 2.0
		return
	var preco: float = ITENS[item][1]
	var ganho := preco * (0.6 + 0.4 * q)
	var perf := q >= 1.0 and float(s["pat"]) > float(s["pat_max"]) * 0.35
	if perf:
		reacao = "festa"; reacao_t = _t
		ganho += 2.0; perfeitos += 1
		for n in 8: estrelas.append({"p": Vector2(_slot_x(i), _geo()["by"] - 40), "a": n * TAU / 8.0, "t": 0.0})
	money += ganho
	ok += 1; servidos += 1
	cseq += 1; cseq_t = 0.0
	if cseq >= 2: Sfx.play("combo", -6)
	Sfx.play("moedas", -6)
	flutua.append({"txt": "+%s" % GS.brl(ganho), "p": Vector2(_slot_x(i), _geo()["by"] - 70), "t": 0.0, "c": Color("8dff6a")})
	var fala: String = BEM[randi() % BEM.size()]
	if item == "pinga" and randf() < 0.3:
		fala = "Pera! Primeiro pro santo... Agora sim!"
		santos.append({"p": Vector2(_slot_x(i), _geo()["by"] - 30), "t": 0.0})
		Sfx.play("derrama", -10)
	if s["pid"] == chato: fala = "Hum. Tá bom. Mas eu queria com gelo. (ninguém pediu gelo)"
	_aviso("%s: \"%s\"" % [String(GS.NAMES.get(s["pid"], s["pid"])).split(" ")[0], fala], UiTheme.GREEN)
	slots[i] = {}

# ------------------------------------------------------------------ robô de teste
func _auto(delta: float) -> void:
	_auto_t += delta
	if _auto_t < 0.35: return
	_auto_t = 0.0
	if est != "":
		match est:
			"cerveja", "pinga":
				if float(g["fim"]) < 0.0:
					var quer: bool = (float(g["liq"]) + float(g["esp"])) < (0.8 if randf() < 0.85 else 1.1)
					if quer: g["seg"] = true
					elif bool(g["seg"]): _gesto_solta()
			"coxinha", "espeto":
				if float(g["fim"]) < 0.0 and randf() < 0.5: _gesto_toque(Vector2.ZERO)
		return
	if not pronto.is_empty():
		if pronto.get("andando", false): return
		var alvo := 0
		for i in 3:
			if not slots[i].is_empty() and slots[i]["item"] == pronto["item"]: alvo = i
		var d := Vector2(_slot_x(alvo), _geo()["by"]) - Vector2(pronto["p"])
		_lanca(d.normalized() * sqrt(2.0 * 900.0 * d.length() + 200.0 * 200.0))
		return
	for s in slots:
		if not s.is_empty():
			_abre(s["item"]); return

# ------------------------------------------------------------------ desenho
func _draw() -> void:
	var geo := _geo()
	var W: float = geo["W"]; var H: float = geo["H"]; var k: float = geo["k"]; var off: Vector2 = geo["off"]; var by: float = geo["by"]
	var sh := Vector2(randf_range(-4, 4), randf_range(-3, 3)) * _shake
	draw_set_transform(sh)
	if _bg: draw_texture_rect(_bg, Rect2(off, Vector2(688, 384) * k), false)
	BarFundo.desenha(self, k, off, _t, mesa, reacao, _t - reacao_t)
	# fregueses atrás do balcão
	for i in 3:
		var s: Dictionary = slots[i]
		if s.is_empty(): continue
		var x := _slot_x(i)
		var sc := clampf(H / 150.0, 2.0, 3.2)
		var hop: float = -absf(sin(float(s["hop"]) * 14.0)) * 8.0 * minf(float(s["hop"]) * 2.0, 1.0)
		var tex: Texture2D = _spr.get(s["pid"])
		var r := Rect2(x - 32 * sc, by - 52 * sc + hop, 64 * sc, 64 * sc)
		if tex: draw_texture_rect_region(tex, r, Rect2(0, 0, 64, 64))
	# o balcão por cima
	if _bg:
		var src := Rect2(0, 300, 688, 84)
		draw_texture_rect_region(_bg, Rect2(off.x, by, 688 * k, 84 * k), src)
	# balões com o pedido
	for i in 3:
		var s: Dictionary = slots[i]
		if s.is_empty(): continue
		var x := _slot_x(i)
		var sc := clampf(H / 150.0, 2.0, 3.2)
		var topo := by - 52 * sc
		var bw := minf(206.0, W * 0.27); var bh := 68.0
		var br := Rect2(x - bw / 2, topo - bh - 6, bw, bh)
		var urg: float = 1.0 - clampf(float(s["pat"]) / float(s["pat_max"]), 0, 1)
		var trem := Vector2(sin(_t * 40) * 2.0 * urg * urg, 0)
		br.position += trem
		var cor_b := Color("fff6e0").lerp(Color("ffb3a3"), urg * urg)
		draw_rect(Rect2(br.position + Vector2(2, 3), br.size), Color(0, 0, 0, 0.45))
		draw_rect(br, cor_b)
		draw_rect(br, Color("3a2a1a"), false, 2.0)
		draw_colored_polygon(PackedVector2Array([br.position + Vector2(bw / 2 - 6, bh), br.position + Vector2(bw / 2 + 6, bh), br.position + Vector2(bw / 2, bh + 8)]), cor_b)
		var ic: Texture2D = _ic.get(s["item"])
		if ic: draw_texture_rect(ic, Rect2(br.position + Vector2(3, 4), Vector2(30, 30)), false)
		_wrap(String(s["fala"]), Rect2(br.position + Vector2(34, 2), Vector2(bw - 37, bh - 12)), 13, Color("2a1a10"), false)
		var pb := Rect2(br.position.x + 4, br.end.y - 8, bw - 8, 5)
		draw_rect(pb, Color(0, 0, 0, 0.5))
		draw_rect(Rect2(pb.position, Vector2(pb.size.x * (1.0 - urg), 5)), UiTheme.GREEN.lerp(UiTheme.RED, urg))
		if s["pid"] == chato: _text("CHATO", Vector2(x, br.position.y - 4), 10, UiTheme.YELLOW)
	# estações na bancada
	for j in liberados.size():
		var kx: String = liberados[j]
		var r := _est_rect(j)
		var ativo := est == "" and pronto.is_empty()
		var pede := false
		for s in slots:
			if not s.is_empty() and s["item"] == kx: pede = true
		var pul := 0.5 + 0.5 * sin(_t * 6.0) if pede and ativo else 0.0
		MgUi.cap(self, r.get_center(), r.size.x * 0.5, Color("8a2f22") if pede else Color("4a3a2c"), 0.0, pul if pede and ativo else 0.0)
		var ic2: Texture2D = _ic.get(kx)
		if ic2: draw_texture_rect(ic2, Rect2(r.get_center() - Vector2(22, 24), Vector2(44, 44)), false, Color(1, 1, 1, 1.0 if ativo else 0.45))
		_text(String(ITENS[kx][0]), Vector2(r.get_center().x, r.position.y - 3), 10, UiTheme.CREAM)
	# pedido pronto esperando o deslize
	if not pronto.is_empty():
		var p: Vector2 = pronto["p"]
		var esc := clampf(0.55 + 0.45 * (p.y - by) / maxf(1.0, H - by), 0.55, 1.0)
		var ic3: Texture2D = _ic.get(pronto["item"])
		draw_circle(p + Vector2(0, 18 * esc), 18 * esc, Color(0, 0, 0, 0.3))
		# no balcão vai só o copo (a garrafa fica): copo americano da cerveja, copinho da pinga
		var reg: Rect2 = {"cerveja": Rect2(32, 15, 25, 47), "pinga": Rect2(38, 38, 14, 22)}.get(pronto["item"], Rect2(0, 0, 64, 64))
		var dsz := reg.size * (1.3 if pronto["item"] in ["cerveja", "pinga"] else 0.9) * esc
		if ic3: draw_texture_rect_region(ic3, Rect2(p - Vector2(dsz.x / 2, dsz.y - 16 * esc), dsz), reg)
		if not pronto.get("andando", false) and not drag:
			var seta := 0.5 + 0.5 * sin(_t * 7.0)
			for n in 3:
				var yy := p.y - 44 - n * 12 - seta * 6
				draw_colored_polygon(PackedVector2Array([Vector2(p.x - 8, yy + 6), Vector2(p.x + 8, yy + 6), Vector2(p.x, yy - 2)]), Color(UiTheme.YELLOW, 0.9 - n * 0.25))
			_text("ARRASTA PRO FREGUÊS", Vector2(p.x, p.y + 34), 10, UiTheme.YELLOW)
	# gesto aberto
	if est != "": _desenha_gesto(W, H)
	# estrelas e textos voando
	for e in estrelas:
		var tt: float = e["t"]
		var pp: Vector2 = Vector2(e["p"]) + Vector2.from_angle(float(e["a"])) * (20 + 90 * tt)
		draw_circle(pp, 4.0 * (1.0 - tt), Color(1, 0.9, 0.3, 1.0 - tt))
	for sa in santos:
		var st: float = sa["t"]; var sp: Vector2 = sa["p"]
		var chao: float = sp.y + 70.0
		# o copinho inclina e solta o gole
		var ang := clampf(st * 4.0, 0.0, 1.2) * (1.0 - clampf((st - 0.9) * 3.0, 0.0, 1.0))
		draw_set_transform(sh + sp + Vector2(16, -6), ang)
		draw_rect(Rect2(-5, -9, 10, 12), Color(0.85, 0.9, 1.0, 0.85))
		draw_rect(Rect2(-4, -4, 8, 6), Color(0.95, 0.85, 0.5, 0.9))
		draw_set_transform(sh)
		if st > 0.25 and st < 1.1:
			for n in 5:
				var tg := clampf((st - 0.25 - n * 0.08) / 0.5, 0.0, 1.0)
				if tg <= 0.0 or tg >= 1.0: continue
				draw_circle(sp + Vector2(22 + n, lerpf(0.0, 70.0, tg * tg)), 2.5, Color(0.95, 0.85, 0.45, 0.95))
		if st > 0.6:
			var pa := 1.0 - clampf((st - 1.8) / 0.6, 0.0, 1.0)
			var rr := minf((st - 0.6) * 30.0, 16.0)
			draw_set_transform(sh + sp + Vector2(24, 70), 0.0, Vector2(1.0, 0.35))
			draw_circle(Vector2.ZERO, rr, Color(0.95, 0.85, 0.45, 0.7 * pa))
			draw_set_transform(sh)
			# aureolinha do santo subindo da poça
			var hy := (st - 0.6) * 40.0
			draw_arc(sp + Vector2(24, 50 - hy), 9.0, 0.0, TAU, 20, Color(1, 0.95, 0.5, pa), 2.0)
			_text("pro santo", sp + Vector2(24, 34 - hy), 11, Color(1, 0.95, 0.6, pa))
	for f in flutua:
		if String(f["txt"]) == "": continue
		var tt2: float = f["t"]
		_text(String(f["txt"]), Vector2(f["p"]) + Vector2(0, -40 * tt2), 16, Color(f["c"], 1.0 - tt2 * 0.8))
	draw_set_transform(Vector2.ZERO)
	# HUD
	MgUi.faixa(self, 0, 40, W)
	_text("INTERVALO DO JOGO: BALCÃO LOTADO" if rush else "BALCÃO DO OSVALDO", Vector2(W / 2, 17), 15, UiTheme.YELLOW)
	_text("Atendidos %d de %d  •  No capricho %d  •  Caixa %s" % [ok, total, perfeitos, GS.brl(money)], Vector2(W / 2, 34), 11, UiTheme.CREAM)
	MgUi.combo(self, Vector2(W / 2, H * 0.42), cseq, cseq_t)
	if msg_t > 0.0 and msg != "":
		var mw := _font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 24
		var mr := Rect2(W / 2 - mw / 2, 46, mw, 24)
		draw_rect(mr, Color(0.06, 0.04, 0.03, 0.82))
		draw_rect(mr, Color(UiTheme.YELLOW, 0.5), false, 1.5)
		_text(msg, Vector2(W / 2, 63), 13, UiTheme.CREAM)

func _desenha_gesto(W: float, H: float) -> void:
	var pw := minf(330.0, W * 0.55); var ph := minf(230.0, H * 0.62)
	var pr := Rect2(W - pw - 14, H - ph - 10, pw, ph)
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(pr.position + Vector2(4, 5), pr.size), Color(0, 0, 0, 0.5))
	draw_rect(pr, Color("2b1d14"))
	draw_rect(pr, Color("c99a5b"), false, 3.0)
	var c := pr.get_center()
	match est:
		"cerveja", "pinga":
			var pg: bool = g["pinga"]
			# o copo: americano (cerveja) ou copinho de dose (pinga), com as facetas
			var gw := 58.0 if not pg else 40.0; var gh := 86.0 if not pg else 48.0
			var base := Vector2(c.x + 40, pr.end.y - 24)
			var topw := gw; var botw := gw * 0.78
			var pts := PackedVector2Array([base + Vector2(-botw / 2, 0), base + Vector2(botw / 2, 0), base + Vector2(topw / 2, -gh), base + Vector2(-topw / 2, -gh)])
			draw_colored_polygon(pts, Color(0.85, 0.92, 1.0, 0.18))
			var liq: float = clampf(g["liq"], 0, 1.2); var esp: float = clampf(g["esp"], 0, 1.2)
			var corl := Color("f0a818") if not pg else Color(0.92, 0.95, 1.0, 0.55)
			_enche(base, botw, topw, gh, 0.0, minf(liq, 1.0), corl)
			if esp > 0.0: _enche(base, botw, topw, gh, minf(liq, 1.0), minf(liq + esp, 1.0), Color("fff8e8"))
			if not pg:
				for n in 6:   # bolhinhas subindo
					var bx := base.x - botw * 0.3 + fmod(n * 13.7, botw * 0.6)
					var byy := base.y - fmod(_t * 40 + n * 17, gh * minf(liq, 1.0) + 1)
					if liq > 0.05: draw_circle(Vector2(bx, byy), 1.5, Color(1, 1, 1, 0.6))
			for n in 7:     # facetas do copo americano
				var f := -0.5 + n / 6.0
				draw_line(base + Vector2(f * botw, 0), base + Vector2(f * topw, -gh), Color(1, 1, 1, 0.22), 1.0)
			draw_polyline(PackedVector2Array([pts[3], pts[0], pts[1], pts[2]]), Color(1, 1, 1, 0.7), 2.0)
			# linha do ponto certo
			var ly := base.y - gh * (0.86 if not pg else 0.84)
			draw_line(Vector2(base.x - topw / 2 - 8, ly), Vector2(base.x + topw / 2 + 8, ly), Color(UiTheme.GREEN, 0.8), 2.0)
			_text("ponto", Vector2(base.x + topw / 2 + 26, ly + 4), 10, UiTheme.GREEN)
			# a garrafa inclinando
			var ang: float = g["ang"]
			var boca := base + Vector2(-topw * 0.35, -gh - 14)
			var rot := -PI * 0.08 - ang * PI * 0.62
			var ic: Texture2D = _ic[est]
			var src := Rect2(9, 2, 20, 60) if not pg else Rect2(14, 10, 20, 50)
			var bsz := Vector2(src.size.x, src.size.y) * 2.0
			draw_set_transform(boca, rot + PI, Vector2.ONE)
			draw_texture_rect_region(ic, Rect2(Vector2(-bsz.x / 2, -bsz.y), bsz), src)
			draw_set_transform(Vector2.ZERO)
			# filete caindo
			if ang > 0.35 and float(g["fim"]) < 0.0:
				var topo_liq := base.y - gh * minf(liq + esp, 1.0)
				draw_line(boca, Vector2(boca.x + 3, topo_liq), corl if not pg else Color(0.9, 0.95, 1, 0.8), 3.0 if not pg else 2.0)
			if liq + esp > 1.0:   # transbordando
				for n in 4: draw_circle(base + Vector2(topw / 2 + 3, -gh + n * 10 + fmod(_t * 60, 10)), 2.5, corl)
			_text("CERVEJA: SEGURE PRA VIRAR A GARRAFA" if not pg else "PINGA: SEGURE PRA SERVIR A DOSE", Vector2(c.x, pr.position.y + 18), 12, UiTheme.YELLOW)
			_text("solta na linha verde" + ("  •  rápido demais vira espuma" if not pg else ""), Vector2(c.x, pr.position.y + 34), 10, UiTheme.CREAM)
		"coxinha":
			_text("COXINHA: TOQUE QUANDO A PINÇA ESTIVER EM CIMA DE UMA BOA", Vector2(c.x, pr.position.y + 18), 11, UiTheme.YELLOW)
			var er := Rect2(pr.position.x + 16, pr.position.y + 60, pr.size.x - 32, pr.size.y - 90)
			draw_rect(er, Color(1.0, 0.75, 0.35, 0.18))
			draw_rect(er, Color(1, 1, 1, 0.5), false, 2.0)
			draw_rect(Rect2(er.position, Vector2(er.size.x, 6)), Color(1.0, 0.85, 0.5, 0.7))
			var ic4: Texture2D = _ic["coxinha"]
			for n in 5:
				if g.get("pego", -1) == n: continue
				var cx := er.position.x + er.size.x * (0.1 + 0.2 * n)
				var ontem: bool = g["cox"][n]
				draw_texture_rect(ic4, Rect2(Vector2(cx - 22, er.end.y - 50), Vector2(44, 44)), false, Color(0.6, 0.85, 0.45) if ontem else Color.WHITE)
				if ontem:
					var mosca := Vector2(cx + sin(_t * 9 + n) * 10, er.end.y - 56 + cos(_t * 7 + n) * 6)
					draw_circle(mosca, 2.0, Color.BLACK)
					_text("ontem", Vector2(cx, er.end.y + 10), 9, Color(0.7, 0.9, 0.5))
			var pxp := er.position.x + er.size.x * (0.1 + 0.8 * _pinca_x())
			if float(g["fim"]) < 0.0:
				draw_line(Vector2(pxp - 6, er.position.y), Vector2(pxp - 4, er.end.y - 50), Color("c0c0c0"), 3.0)
				draw_line(Vector2(pxp + 6, er.position.y), Vector2(pxp + 4, er.end.y - 50), Color("c0c0c0"), 3.0)
				draw_circle(Vector2(pxp, er.position.y), 5, Color("909090"))
		"espeto":
			_text("ESPETINHO: TOQUE PRA VIRAR, TOQUE DE NOVO PRA TIRAR", Vector2(c.x, pr.position.y + 18), 11, UiTheme.YELLOW)
			var gy := pr.end.y - 50
			for n in 14:   # brasa
				var bx2 := pr.position.x + 24 + n * (pr.size.x - 48) / 13.0
				var fl := 0.5 + 0.5 * sin(_t * 8 + n * 1.7)
				draw_circle(Vector2(bx2, gy + 22), 7, Color(0.25, 0.08, 0.04))
				draw_circle(Vector2(bx2, gy + 20), 4 + 2 * fl, Color(1.0, 0.35 + 0.3 * fl, 0.05, 0.85))
			for n in 7: draw_line(Vector2(pr.position.x + 20, gy + 10 + n * 0.0), Vector2(pr.end.x - 20, gy + 10), Color("6a6a6a"), 2.0)
			var lado: Array = g["lado"]; var b: int = g["baixo"]
			var cima: float = lado[1 - b]; var baixo: float = lado[b]
			var ex := pr.position.x + 50; var ew := pr.size.x - 100
			draw_line(Vector2(ex - 20, gy - 4), Vector2(ex + ew + 20, gy - 4), Color("e8d2a6"), 3.0)
			for n in 5:
				var px2 := ex + n * ew / 4.0
				draw_rect(Rect2(px2 - 13, gy - 18, 26, 14), _cor_carne(cima))
				draw_rect(Rect2(px2 - 13, gy - 4, 26, 6), _cor_carne(baixo))
				draw_rect(Rect2(px2 - 13, gy - 18, 26, 20), Color(0, 0, 0, 0.5), false, 1.0)
			for n in 4:   # fumaça
				var fy := gy - 30 - fmod(_t * 30 + n * 15, 60)
				draw_circle(Vector2(ex + n * ew / 3.0 + sin(_t + n) * 6, fy), 6 + fmod(_t * 10 + n * 5, 8), Color(0.6, 0.6, 0.6, 0.25))
			# termômetro de cada lado
			for n in 2:
				var vv: float = lado[n]
				var tr := Rect2(pr.position.x + 20 + n * (pr.size.x / 2), pr.position.y + 44, pr.size.x / 2 - 40, 8)
				draw_rect(tr, Color("3a302a"))
				draw_rect(Rect2(tr.position.x + tr.size.x * 0.55, tr.position.y, tr.size.x * 0.30, 8), Color(UiTheme.GREEN, 0.5))
				draw_rect(Rect2(tr.position, Vector2(tr.size.x * clampf(vv, 0, 1), 8)), _cor_carne(vv).lightened(0.2))
				draw_rect(tr, UiTheme.CREAM, false, 1.0)
				_text("lado %d" % (n + 1), Vector2(tr.get_center().x, tr.position.y - 3), 9, UiTheme.CREAM)

func _enche(base: Vector2, botw: float, topw: float, gh: float, a: float, b: float, col: Color) -> void:
	if b <= a: return
	var wa := lerpf(botw, topw, a); var wb := lerpf(botw, topw, b)
	var ya := base.y - gh * a; var yb := base.y - gh * b
	draw_colored_polygon(PackedVector2Array([Vector2(base.x - wa / 2 + 2, ya), Vector2(base.x + wa / 2 - 2, ya), Vector2(base.x + wb / 2 - 2, yb), Vector2(base.x - wb / 2 + 2, yb)]), col)

func _cor_carne(v: float) -> Color:
	if v < 0.4: return Color("c8605a").lerp(Color("b86a40"), v / 0.4)
	if v < 0.85: return Color("b86a40").lerp(Color("7a3e1c"), (v - 0.4) / 0.45)
	return Color("7a3e1c").lerp(Color("1e1410"), clampf((v - 0.85) / 0.3, 0, 1))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _wrap(s: String, r: Rect2, fs: int, col: Color, centro := true) -> void:
	var linhas: Array = []; var cur := ""
	for w in s.split(" "):
		var tst := (cur + " " + w).strip_edges()
		if _font.get_string_size(tst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x and cur != "":
			linhas.append(cur); cur = w
		else: cur = tst
	if cur != "": linhas.append(cur)
	var y := r.position.y + fs + 1
	for l in linhas:
		var w2 := _font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(_font, Vector2(r.position.x + ((r.size.x - w2) / 2 if centro else 0.0), y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		y += fs + 2
