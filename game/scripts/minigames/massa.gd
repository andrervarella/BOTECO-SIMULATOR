extends "res://scripts/minigames/base_mg.gd"
## MASSA NA PAREDE (25/12/2026): o segundo bico da obra do Vardeci. Primeiro JOGA a massa (puxe o dedo pra cima e solte: a distância é a força),
## depois passa a régua com os DOIS polegares descendo juntos. O Vardeci aparece na janela pra fiscalizar bem na hora errada.

const F_OI := ["Joga as massa na parede aí, patrão! Cum força, que as parede num sente.", "ma_oi"]
const F_ZOIO := ["Nos zóio não! Nos zóio não, que é os zóio que nóis usa pra durmí!", "ma_zoio"]
const F_CHAO := ["As massa tá tudo nos chão! Os chão já tava pronto, home!", "ma_chao"]
const F_BOA := ["Aí sim! Grudô que nem os fiado nos bar do Osvardo!", "ma_ok"]
const F_REGUA := ["Agora passa os régua! Dereitim, que nóis é proficional.", "ma_regua"]
const F_RETO := ["Ficô retim! Óia só, dá inté vontade de num derrubá.", "ma_reto"]
const F_TORTO := ["Ficô meio torto, mais é os estilo. É as arquitetura muderna.", "ma_torto"]
const F_QUEIJO := ["Ô meu Deus dos céu! Isso aí num é parede, é os queijo!", "ma_queijo"]
## Ele sobe na janela pra dar palpite (27/12).
const F_JAN := [["Opa! Nóis só veio vê se tem café.", "ma_jan0"], ["Ocê joga massa que nem nóis paga conta: só pros lado!", "ma_jan1"], ["Capricha nos canto! Nos canto é onde mora as aranha.", "ma_jan2"],
	["Bonito, hein? Parece inté que ocê sabe o que tá fazeno!", "ma_jan3"]]
const Variado := preload("res://scripts/semana/variado.gd")
const JAN := Rect2(458, 64, 149, 142)      # a janela na imagem
const C := 26.0                            # lado da casinha de cobertura
const RAIO := 64.0
const TEMPO := 45.0
const FORCA := 2.7

var fase := "abre"             # abre | joga | vira | regua | fim
var mira := -99                # dedo que está puxando
var ini := Vector2.ZERO
var pux := Vector2.ZERO
var voo := []                  # {de, ate, t}
var bolos := []                # {p, k, r, t}
var cob := {}                  # casinhas cobertas
var alvo := []                 # casinhas que contam
var resta := TEMPO
var jogadas := 0
var chao := 0
var zoio := 0
var vd := {}                   # Vardeci na janela {t, dur, massa}
var _pvd := 9.0
var mao := [0.0, 0.0]          # altura de cada ponta da régua (0..1)
var torto := 0.0
var _peso := 0.0
var _ult := 0.0
var _at := 0.0
var _boa := false
var auto_mira := 1.0           # robô: 1 mira bem, 0 joga ao acaso
var nota := 0

func _abre() -> void:
	_pega("massa", ["parede", "colher", "bolo", "bolo2", "voa", "vmassa", "regua"]); _tex["vd"] = load("res://assets/ui/minigames/massa/vd_fala.png")
	_monta(); resized.connect(_monta); _diz("vardeci", F_OI[0], F_OI[1])

func _k() -> float: return maxf(size.x / 688.0, size.y / 384.0)
func _janela() -> Rect2: var k := _k(); return Rect2(JAN.position * k + Vector2(0, (size.y - 384 * k) * 0.45), JAN.size * k)
func _area() -> Rect2: return Rect2(34, 66, size.x - 68, size.y - 66 - 96)
func _monta() -> void:
	alvo.clear(); var a := _area(); var j := _janela().grow(-2); var y := a.position.y
	while y < a.end.y:
		var x := a.position.x
		while x < a.end.x:
			if not j.has_point(Vector2(x + C / 2, y + C / 2)): alvo.append(Vector2i(int(x / C), int(y / C)))
			x += C
		y += C
func cobertura() -> float:
	var n := 0
	for c: Vector2i in alvo: n += 1 if cob.has(c) else 0
	return float(n) / maxf(1.0, alvo.size())
func _mao_c() -> Vector2: return Vector2(size.x * 0.5, size.y - 62)
func _destino(v: Vector2) -> Vector2: return _mao_c() + v * FORCA
func reto() -> float: return clampf(1.0 - torto / maxf(0.01, _peso) * 5.0, 0, 1)

func _passo(d: float) -> void:
	for b: Dictionary in bolos: b["t"] = float(b["t"]) + d
	for v: Dictionary in voo: v["t"] = float(v["t"]) + d / 0.34
	for v: Dictionary in voo.duplicate():
		if float(v["t"]) >= 1.0: voo.erase(v); _bate(v["ate"])
	if not vd.is_empty():
		vd["t"] = float(vd["t"]) + d
		if float(vd["t"]) > float(vd["dur"]): vd = {}
	match fase:
		"abre":
			if autoplay or jogadas > 0 or (t > 0.8 and _calado()): fase = "joga"; t = 0.0
		"joga":
			resta -= d; _pvd -= d
			if _pvd <= 0.0 and vd.is_empty(): 
				vd = {"t": 0.0, "dur": 4.4, "massa": false}; _pvd = randf_range(6.0, 9.0)
				if _calado(): var fj: Array = F_JAN[Variado.sorteia("ma_jan", F_JAN.size())]; _diz("vardeci", fj[0], fj[1], false)
			if autoplay: _auto(d)
			if resta <= 0.0 or cobertura() >= 0.94: fase = "vira"; t = 0.0; mira = -99; vd = {}; _dedos.clear(); _diz("vardeci", F_REGUA[0], F_REGUA[1])
		"vira":
			if voo.is_empty() and t > (0.2 if autoplay else 1.2): fase = "regua"; t = 0.0
		"regua": _regua(d)
		"fim":
			if t > 2.4 and _calado(): _acaba({"win": nota >= 2, "score": nota, "cobertura": cobertura(), "reto": reto(), "zoio": zoio, "chao": chao})

func _auto(d: float) -> void:
	_at += d
	if _at < 1.0: return
	_at = 0.0; var falta := alvo.filter(func(c: Vector2i) -> bool: return not cob.has(c))
	if falta.is_empty(): return
	var c: Vector2i = falta[randi() % falta.size()]
	var p := Vector2(c) * C + Vector2(C, C) / 2 if randf() < auto_mira else Vector2(randf() * size.x, randf() * size.y)
	_joga((p - _mao_c()) / FORCA)

func _joga(v: Vector2) -> void:
	if fase == "abre": fase = "joga"; t = 0.0
	if fase != "joga" or v.length() < 12.0: return
	jogadas += 1; voo.append({"de": _mao_c() + Vector2(0, -60), "ate": _destino(v), "t": 0.0}); Sfx.play("desliza", -8)

func _bate(p: Vector2) -> void:
	var a := _area()
	if p.y > a.end.y + 14.0 or p.y < 30.0 or p.x < 0.0 or p.x > size.x:
		chao += 1; Sfx.play("derrama", -4); _estoura("NO PÉ!" if p.y > a.end.y else "NO VIZINHO!", Vector2(clampf(p.x, 110, size.x - 110), clampf(p.y, 100, size.y - 120)), 24, Color("ff5a3c"), 0.9)
		if chao % 2 == 1: _diz("vardeci", F_CHAO[0], F_CHAO[1], false)
		return
	if _janela().grow(-8).has_point(p):
		if not vd.is_empty() and not vd["massa"]:
			vd["massa"] = true; vd["t"] = 0.4; vd["dur"] = 4.4; zoio += 1; Input.vibrate_handheld(80); Sfx.play("meme_bonk", -2); _estoura("NOS ZÓIO!", Vector2(_janela().get_center().x, _janela().end.y + 26), 26, Color("ff5a3c"), 1.2); _diz("vardeci", F_ZOIO[0], F_ZOIO[1])
		else: Sfx.play("derrama", -6); _estoura("CAIU NA SALA!", _janela().get_center(), 20, Color("e8a13a"), 0.9)
		return
	Sfx.play("soco", -10); Sfx.play("derrama", -14); Input.vibrate_handheld(20)
	bolos.append({"p": p, "k": randi() % 2, "r": randf() * TAU, "t": 0.0}); var antes := cobertura()
	for c: Vector2i in alvo:
		if (Vector2(c) * C + Vector2(C, C) / 2).distance_to(p) < RAIO: cob[c] = true
	if cobertura() - antes > 0.055 and not _boa and jogadas > 3: _boa = _diz("vardeci", F_BOA[0], F_BOA[1], false)

func _regua(d: float) -> void:
	if autoplay:
		for i in 2: mao[i] = minf(1.0, float(mao[i]) + d * (0.4 + (0.1 * sin(_t * 3.0) if i == 0 else 0.0) * (2.0 - auto_mira)))
	var m := (float(mao[0]) + float(mao[1])) / 2.0
	if m > _ult: torto += absf(float(mao[0]) - float(mao[1])) * (m - _ult); _peso += m - _ult; _ult = m
	if minf(mao[0], mao[1]) >= 0.98 or t > 18.0: _fim()

func _fim() -> void:
	if t > 18.0 and _peso < 0.6: torto += 0.2
	fase = "fim"; t = 0.0; _est.clear(); var cb := cobertura()
	nota = 0 if cb < 0.62 else (3 if minf(mao[0], mao[1]) >= 0.95 and cb > 0.85 and reto() > 0.72 else (2 if reto() > 0.45 else 1))
	var f: Array = F_QUEIJO if nota == 0 else (F_RETO if nota == 3 else F_TORTO); _diz("vardeci", f[0], f[1])
	_estoura(["QUEIJO SUÍÇO!", "TORTA!", "TÁ BOM, VAI!", "RETINHA!"][nota], Vector2(size.x * 0.40, size.y * 0.64), 38, Color("2fb457") if nota >= 2 else Color("ff5a3c"), 2.2); Sfx.play("vitoria" if nota >= 2 else "meme_trombone", -6)

func _aperta(id: int, p: Vector2) -> void:
	if fase in ["abre", "joga"] and mira == -99: mira = id; ini = p; pux = Vector2.ZERO
func _arrasta(id: int, p: Vector2) -> void:
	if id == mira: pux = p - ini
	elif fase == "regua":
		var dy := (p.y - (_dedos[id] as Vector2).y) / (_area().size.y * 0.85)
		if id == -1: for i in 2: mao[i] = clampf(float(mao[i]) + dy, 0, 1)      # mouse: as duas pontas juntas
		else: var i := 0 if p.x < size.x * 0.5 else 1; mao[i] = clampf(float(mao[i]) + maxf(dy, 0.0), 0, 1)
func _solta(id: int, p: Vector2) -> void:
	if id == mira: mira = -99; _joga(p - ini); pux = Vector2.ZERO
func _tecla(k: int, on: bool) -> void:
	if not on: return
	if fase in ["abre", "joga"] and k == KEY_SPACE: _joga(Vector2(randf_range(-120, 120), randf_range(-90, -20)))
	elif fase == "regua" and k in [KEY_DOWN, KEY_S]: for i in 2: mao[i] = minf(1.0, float(mao[i]) + 0.06)
	elif fase == "regua" and k in [KEY_A, KEY_LEFT]: mao[0] = minf(1.0, float(mao[0]) + 0.06)
	elif fase == "regua" and k in [KEY_D, KEY_RIGHT]: mao[1] = minf(1.0, float(mao[1]) + 0.06)

func _linha(x: float) -> float:
	var a := _area(); return a.position.y - 12.0 + lerpf(float(mao[0]), float(mao[1]), clampf((x - a.position.x) / a.size.x, 0, 1)) * (a.size.y + 24.0)

func _draw() -> void:
	var W := size.x; var H := size.y; var k := _k(); var j := _janela()
	draw_texture_rect(_tex["parede"], Rect2(0, (H - 384 * k) * 0.45, 688 * k, 384 * k), false)
	for b: Dictionary in bolos:
		var e := 1.0 + 0.35 * maxf(0.0, 1.0 - float(b["t"]) / 0.16); var s := 172.0 * e; var p: Vector2 = b["p"]
		if b["k"] == 0: draw_set_transform(p, b["r"], Vector2.ONE); draw_texture_rect(_tex["bolo"], Rect2(-s / 2, -s / 2, s, s), false); draw_set_transform(Vector2.ZERO)
		else: draw_texture_rect(_tex["bolo2"], Rect2(p.x - s / 2, p.y - s / 2 + 8, s, s), false)
	if fase in ["regua", "fim"]:      # atrás da régua a parede fica lisa (onde teve massa)
		var tr := 1.0 - reto()
		for c: Vector2i in cob:
			var r := Rect2(Vector2(c) * C, Vector2(C + 1, C + 1)); var ly := _linha(r.get_center().x)
			if r.position.y >= ly: continue
			r.size.y = minf(r.size.y, ly - r.position.y); var h := float(hash(c) % 100) / 100.0
			draw_rect(r, Color("a09a90").lerp(Color("a59f94"), h)); draw_rect(Rect2(r.position + Vector2(h * 14.0, h * 18.0), Vector2(7, 2)), Color("8b857b"))
			if tr > 0.35: draw_line(r.position + Vector2(0, 6 + 10 * h), r.position + Vector2(C, 12 + 12 * h * tr), Color("6f6a62"), 2.0)
	draw_texture_rect_region(_tex["parede"], j, JAN)      # o vão fica na frente da massa que escorreu
	Vivo.mosca(self, k, Vector2(0, j.position.y - JAN.position.y * k), Vector2(170, 120), _t, 60.0); Vivo.poeira(self, Rect2(30, 40, 420, 300), k, Vector2.ZERO, _t, 18)
	if not vd.is_empty():      # o Vardeci sobe na janela (recortado pelo vão)
		var tv := float(vd["t"]); var sb := clampf(minf(tv / 0.35, (float(vd["dur"]) - tv) / 0.3), 0, 1); var ch := j.size.y * sb
		draw_texture_rect_region(_tex["vmassa" if vd["massa"] else "vd"], Rect2(j.position.x + 4, j.end.y - ch, j.size.x - 14, ch), Rect2(20 + (0 if vd["massa"] else 256 * ((1 + int(_t * 9.0) % 8) if VardeciRede.falando() else [0, 0, 0, 7, 0, 0, 3, 0][int(_t * 2.0) % 8])), 2.0 * sin(_t * 3.0) + 2.0, 216, 214 * sb))
	if fase == "regua":
		var a := _area(); var p0 := Vector2(a.position.x - 14, _linha(a.position.x)); var p1 := Vector2(a.end.x + 14, _linha(a.end.x)); var dv := p1 - p0
		draw_set_transform(p0, dv.angle(), Vector2.ONE); draw_texture_rect(_tex["regua"], Rect2(0, -13, dv.length(), 28), false); draw_set_transform(Vector2.ZERO)
		var nv := (float(mao[1]) - float(mao[0])) * 260.0; var nc := (p0 + p1) / 2      # nível de bolha no meio da régua
		draw_rect(Rect2(nc.x - 40, nc.y - 11, 80, 20), Color("20160f")); draw_rect(Rect2(nc.x - 37, nc.y - 8, 74, 14), Color("b8d84a")); draw_circle(Vector2(nc.x - clampf(nv, -30, 30), nc.y - 1), 6, Color("f2ffd0")); draw_rect(Rect2(nc.x - 9, nc.y - 8, 2, 14), Color("20160f")); draw_rect(Rect2(nc.x + 7, nc.y - 8, 2, 14), Color("20160f"))
		for i in 2: _polegar([p0 + Vector2(38, 4), p1 + Vector2(-38, 4)][i], 32, Color("c8692a") if i == 0 else Color("2f78a8"), "DESÇA", false)
	# colher e mira
	if fase in ["abre", "joga"]:
		var m := _mao_c(); var pr := pux * 0.25; var s2 := 160.0 * 1.12
		if mira != -99 and pux.length() > 12.0:
			var de := m + Vector2(0, -60); var al := _destino(pux)
			for i in range(1, 9): var f := i / 9.0; draw_circle(de.lerp(al, f) - Vector2(0, sin(f * PI) * 30.0), 5.0 - f * 2.0, Color(1, 1, 1, 0.8))
			draw_arc(al, 40, 0, TAU, 30, UiTheme.YELLOW, 4.0, true)
		elif jogadas == 0:      # mostra o gesto
			var f2 := fmod(_t, 1.3) / 1.3; draw_circle(Vector2(W * 0.72, H - 46 - 90 * f2), 15, Color(1, 1, 1, 0.8 * (1.0 - f2 * 0.6)))
		draw_set_transform(m + pr + Vector2(0, 46), clampf(pux.x / 260.0, -0.6, 0.6), Vector2.ONE); draw_texture_rect(_tex["colher"], Rect2(-s2 / 2, -s2 * 0.80, s2, s2), false); draw_set_transform(Vector2.ZERO)
	for v: Dictionary in voo:
		var f3 := clampf(float(v["t"]), 0, 1); var pv: Vector2 = (v["de"] as Vector2).lerp(v["ate"], f3) - Vector2(0, sin(f3 * PI) * 30.0); var s3 := lerpf(150.0, 105.0, f3)
		draw_set_transform(pv, f3 * 7.0, Vector2.ONE); draw_texture_rect(_tex["voa"], Rect2(-s3 / 2, -s3 / 2, s3, s3), false); draw_set_transform(Vector2.ZERO)
	_fala_em("vardeci", Vector2(j.position.x + 4, j.position.y + 74), 230.0, -1, Color("c8692a"))
	_por_cima()
	var msg: String = {"abre": "PUXE O DEDO PRA CIMA e solte: a massa voa", "joga": "Cubra os tijolos! Longe = força" if jogadas < 4 else "Não deixa buraco. E cuidado com a janela", "vira": "Agora a régua!", "regua": "DOIS POLEGARES: desçam JUNTOS, régua reta", "fim": "Obra entregue"}[fase]
	_topo(msg, UiTheme.YELLOW if not vd.is_empty() and fase == "joga" else UiTheme.CREAM)
	if fase in ["abre", "joga"]:
		_text("PAREDE", Vector2(44, 52), 14, UiTheme.CREAM); _barra(Rect2(80, 42, 170, 9), cobertura(), UiTheme.GREEN); draw_rect(Rect2(80 + 170 * 0.85, 38, 3, 17), Color.WHITE)
		_text("CIMENTO SECA", Vector2(W - 210, 52), 14, UiTheme.CREAM); _barra(Rect2(W - 148, 42, 130, 9), resta / TEMPO, Color("e8a13a") if resta > 12.0 else Color("ff5a3c"))
	elif fase == "regua": _text("RETO", Vector2(W * 0.30, 52), 14, UiTheme.CREAM); _text("SECA", Vector2(W * 0.60, 52), 14, UiTheme.CREAM); _barra(Rect2(W * 0.60 + 26, 42, 110, 9), 1.0 - t / 18.0, Color("e8a13a")); _barra(Rect2(W * 0.30 + 26, 42, 120, 9), reto(), UiTheme.GREEN if reto() > 0.45 else Color("ff5a3c"))
