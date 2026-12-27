extends "res://scripts/minigames/base_mg.gd"
## BANDEJA DO SAMBA (25/12/2026): o Osvaldo atravessa a roda de samba com seis chopes na bandeja.
## Cada polegar é uma mão: deslize pra CIMA e pra BAIXO. As duas na mesma altura, a bandeja fica reta.
## Uma novidade por vez: 1) equilibrar; 2) o povo dançando esbarra; 3) a mão do Genivaldo: LEVANTE as duas.

const F := {"oi": ["Seis chope pra mesa do samba. Se derramar, eu desconto do samba.", "cp_oi"], "lic": ["Dá licença! Olha o chope! Olha o chope!", "cp_licenca"],
	"lad": ["Tira a mão daí, Genivaldo!", "cp_ladrao"], "caiu": ["Esse já era. Põe na conta do pandeiro.", "cp_caiu"], "ok": ["Seis de seis! Nem eu acredito, e olha que eu não acredito em nada.", "cp_ok"],
	"meio": ["Tá cheio, sim. Meio cheio. Depende do otimismo do freguês.", "cp_meio"], "ruim": ["Isso aqui é bandeja com cheiro de chope. Vou cobrar pelo cheiro.", "cp_ruim"]}
const G_GENI := ["Só um golinho, Osvaldo... é pra equilibrar o peso.", "cp_geni"]
const DUR := 34.0
const LIM := 1.0                # borda da bandeja (posição -1 a 1)

var fase := "oi"               # oi | anda | fim
var mao := [0.45, 0.45]        # altura de cada mão, 0 embaixo, 1 em cima
var quer := [0.45, 0.45]
var empurra := [0.0, 0.0]      # o povo empurra a mão
var copos := []                # {x, v, cheio, viva}
var prog := 0.0
var ev := []                   # fila de acontecimentos {em, tipo, lado}
var danca := {}                # {t, lado}
var geni := {}                 # {t, est}
var roubados := 0
var caiu := 0
var _ref := {}                 # dedo -> [lado, y inicial, valor inicial]
var _gota := []
var _caindo := []
var _treme := 0.0

func _abre() -> void:
	_pega("bandeja", ["samba", "bandeja", "braco", "danca", "chope", "chope_cai"])
	for i in 6: copos.append({"x": -0.62 + 0.248 * i, "v": 0.0, "cheio": 1.0, "viva": true})
	ev = [{"em": 6.0, "tipo": "danca", "lado": 0}, {"em": 11.5, "tipo": "danca", "lado": 1}, {"em": 16.0, "tipo": "geni"}, {"em": 21.0, "tipo": "danca", "lado": randi() % 2}, {"em": 25.5, "tipo": "geni"}, {"em": 30.0, "tipo": "danca", "lado": randi() % 2}]
	_diz("osvaldo", F["oi"][0], F["oi"][1])

func tilt() -> float: return (float(mao[0]) + float(empurra[0])) - (float(mao[1]) + float(empurra[1]))       # > 0: a esquerda está mais alta
func vivos() -> int: return copos.filter(func(c: Dictionary) -> bool: return c["viva"]).size()
func cerveja() -> float:
	var s := 0.0
	for c: Dictionary in copos: s += float(c["cheio"]) if c["viva"] else 0.0
	return s / 6.0

func _passo(d: float) -> void:
	_treme = maxf(0.0, _treme - d * 2.5)
	for g: Dictionary in _gota: g["v"].y += 620.0 * d; g["p"] += g["v"] * d
	_gota = _gota.filter(func(g: Dictionary) -> bool: return (g["p"] as Vector2).y < size.y + 20)
	for g: Dictionary in _caindo: g["v"].y += 900.0 * d; g["p"] += g["v"] * d; g["r"] += 5.0 * d
	_caindo = _caindo.filter(func(g: Dictionary) -> bool: return (g["p"] as Vector2).y < size.y + 60)
	for i in 2: mao[i] = lerpf(mao[i], quer[i], 1.0 - exp(-d * 14.0))
	match fase:
		"oi":
			if t > 0.8 and _calado(): fase = "anda"; t = 0.0
			_fisica(d * 0.35)
		"anda": _anda(d)
		"fim":
			if t > 1.6 and _calado(): _acaba({"win": vivos() >= 4 and cerveja() >= 0.45, "score": vivos(), "copos": vivos(), "cerveja": cerveja(), "roubados": roubados})

func _anda(d: float) -> void:
	if autoplay: _auto()
	_teclas(d)
	prog = minf(1.0, prog + d / DUR)
	while not ev.is_empty() and t >= float(ev[0]["em"]):
		var e: Dictionary = ev.pop_front()
		if e["tipo"] == "danca": danca = {"t": 0.0, "lado": int(e["lado"]), "bateu": false}; _diz("osvaldo", F["lic"][0], F["lic"][1], false)
		else: geni = {"t": 0.0, "est": "vem", "base": (float(mao[0]) + float(mao[1])) / 2.0}; _diz("genivaldo", G_GENI[0], G_GENI[1])
	# quem dança passa e esbarra na mão daquele lado: a mão desce, e você corrige
	if not danca.is_empty():
		danca["t"] = float(danca["t"]) + d; var k: float = float(danca["t"])
		if k > 0.9 and not danca["bateu"]: danca["bateu"] = true; _treme = 1.0; Sfx.play("soco_mesa", -10); Input.vibrate_handheld(50); _estoura("EPA!", Vector2(size.x * (0.24 if int(danca["lado"]) == 0 else 0.76), size.y * 0.4), 26, Color("ff9a1f"), 0.7)
		empurra[int(danca["lado"])] = -(0.34 + 0.06 * _hand()) * smoothstep(0.9, 1.2, k) * (1.0 - smoothstep(2.6, 3.4, k))
		if k > 3.6: danca = {}
	if not geni.is_empty(): _genivaldo(d)
	_fisica(d)
	if vivos() == 0 or prog >= 1.0: _fim()

func _genivaldo(d: float) -> void:
	geni["t"] = float(geni["t"]) + d; var k: float = float(geni["t"]); var alto := (float(mao[0]) + float(mao[1])) / 2.0 > clampf(float(geni.get("base", 0.4)) + 0.2, 0.74, 0.94)      # tem que LEVANTAR depois que a mão aparece
	if geni["est"] == "vem" and k > 3.8 + (0.2 if autoplay else 0.0):
		if alto: geni["est"] = "vazio"; geni["t"] = 0.0; Sfx.play("combo", -6); _estoura("PEGOU O AR!", Vector2(size.x * 0.66, size.y * 0.36), 27, Color("2fb457"), 0.9); _diz("osvaldo", F["lad"][0], F["lad"][1])
		else:
			geni["est"] = "levou"; geni["t"] = 0.0
			for i in range(5, -1, -1):
				if copos[i]["viva"]: copos[i]["viva"] = false; roubados += 1; break
			Sfx.play("meme_trombone", -8); _estoura("GOLINHO DE UM COPO INTEIRO!", Vector2(size.x * 0.5, size.y * 0.36), 24, Color("ff5a3c"), 1.2); _diz("osvaldo", F["lad"][0], F["lad"][1])
	elif geni["est"] != "vem" and k > 0.9: geni = {}

func _fisica(d: float) -> void:
	var a := tilt()
	for c: Dictionary in copos:
		if not c["viva"]: continue
		var f := a * 2.6 * (1.0 + 0.12 * _hand())
		if absf(a) < 0.09 and absf(float(c["v"])) < 0.12: f = 0.0; c["v"] = 0.0      # reta: o copo gruda na bandeja molhada
		c["v"] = float(c["v"]) + f * d; c["v"] = float(c["v"]) * exp(-d * 1.1); c["x"] = float(c["x"]) + float(c["v"]) * d
		if absf(a) > 0.24: c["cheio"] = maxf(0.0, float(c["cheio"]) - d * (absf(a) - 0.2) * 0.34); _pinga(c, a)
	for i in 5:      # copo empurra copo
		for j in range(i + 1, 6):
			var p: Dictionary = copos[i]; var q: Dictionary = copos[j]
			if not (p["viva"] and q["viva"]): continue
			var dx: float = float(q["x"]) - float(p["x"])
			if dx < 0.215: var o := (0.215 - dx) / 2.0; p["x"] = float(p["x"]) - o; q["x"] = float(q["x"]) + o; var mv: float = (float(p["v"]) + float(q["v"])) / 2.0; p["v"] = mv; q["v"] = mv
	for c: Dictionary in copos:
		if c["viva"] and absf(float(c["x"])) > LIM:
			c["viva"] = false; caiu += 1; Sfx.play("garrafa", -4); Input.vibrate_handheld(60)
			_caindo.append({"p": _na_bandeja(c["x"]), "v": Vector2(120.0 * signf(c["x"]), -140), "r": 0.0}); _estoura("CRASH!", _na_bandeja(c["x"]) + Vector2(0, -40), 24, Color("ff5a3c"), 0.7)
			_diz("osvaldo", F["caiu"][0], F["caiu"][1], false)

func _pinga(c: Dictionary, a: float) -> void:
	if randf() < 0.25 and float(c["cheio"]) > 0.05: _gota.append({"p": _na_bandeja(c["x"]) + Vector2(-20.0 * signf(a) * -1.0, -52), "v": Vector2(90.0 * signf(a), -60.0)})

func _auto() -> void:
	var alto := 0.98 if (not geni.is_empty() and geni["est"] == "vem") else 0.45
	var m := 0.0; var nn := 0
	for c: Dictionary in copos: if c["viva"]: m += float(c["x"]) + float(c["v"]) * 0.8; nn += 1
	var alvo := clampf(-(m / maxf(nn, 1)) * 0.5, -0.2, 0.2)
	quer[0] = alto + alvo / 2.0 - float(empurra[0]); quer[1] = alto - alvo / 2.0 - float(empurra[1])

func _fim() -> void:
	_est.clear(); fase = "fim"; t = 0.0; danca = {}; geni = {}; empurra = [0.0, 0.0]
	var n := vivos(); var q := "ok" if (n == 6 and cerveja() > 0.6) else ("meio" if n >= 3 else "ruim")
	_diz("osvaldo", F[q][0], F[q][1]); Sfx.play("vitoria" if n >= 4 else "fracasso", -7)
	_estoura("%d DE 6!" % n if n > 0 else "SÓ A ESPUMA!", Vector2(size.x * 0.68, size.y * 0.30), 36, Color("2fb457") if n >= 4 else Color("ff9a1f"), 2.0)

func _aperta(id: int, p: Vector2) -> void: var l := 0 if p.x < size.x / 2.0 else 1; _ref[id] = [l, p.y, quer[l]]
func _arrasta(id: int, p: Vector2) -> void:
	if not _ref.has(id): return
	var r: Array = _ref[id]; var n: float = clampf(float(r[2]) + (float(r[1]) - p.y) / 165.0, 0.0, 1.0); quer[int(r[0])] = n
	if n == 0.0 or n == 1.0: r[1] = p.y; r[2] = n      # passou do limite: a mão volta na hora que o dedo volta
func _solta(id: int, _p: Vector2) -> void: _ref.erase(id)
## Teclado: segurar move a mão sem parar (W/S a esquerda, setas a direita).
func _teclas(d: float) -> void:
	if autoplay: return
	quer[0] = clampf(float(quer[0]) + 0.9 * d * (float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S))), 0.0, 1.0)
	quer[1] = clampf(float(quer[1]) + 0.9 * d * (float(Input.is_physical_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_DOWN))), 0.0, 1.0)

# ------------------------------------------------------------ DESENHO
func _esc() -> float: return size.x * 0.80 / 344.0
func _centro() -> Vector2:
	var alt := (float(mao[0]) + float(mao[1]) + float(empurra[0]) + float(empurra[1])) / 2.0
	return Vector2(size.x / 2 + 5.0 * sin(_t * 3.1), size.y * 0.86 - alt * size.y * 0.30 + 4.0 * absf(sin(_t * 5.2)) * (1.0 if fase == "anda" else 0.2) + randf_range(-4, 4) * _treme)
func _ang() -> float: return clampf(tilt() * 0.42, -0.42, 0.42)
func _na_bandeja(px: float) -> Vector2: return _centro() + Vector2(px * 92.0 * _esc(), -14.0 * _esc()).rotated(_ang())

func _draw() -> void:
	var W := size.x; var H := size.y
	var z := maxf(W / 688.0, H / 384.0) * (1.0 + 0.45 * prog); var bal := Vector2(6.0 * sin(_t * 2.6), 5.0 * absf(sin(_t * 5.2))) if fase == "anda" else Vector2.ZERO
	draw_texture_rect(_tex["samba"], Rect2(Vector2(W / 2, H * 0.46) - Vector2(344, 200) * z + bal, Vector2(688, 384) * z), false)
	draw_rect(Rect2(0, 0, W, H), Color(1.0, 0.55, 0.15, 0.05 + 0.04 * sin(_t * 5.2)))
	# dançarinos cruzando na frente
	if not danca.is_empty():
		var k: float = float(danca["t"]) / 3.6; var esq := int(danca["lado"]) == 0
		var s := Vector2(344, 192) * (H / 250.0); var px := lerpf(-s.x, W * 0.02 - s.x * 0.28, smoothstep(0.0, 0.3, k)) if esq else lerpf(W, W - s.x * 0.74, smoothstep(0.0, 0.3, k))
		px += (-s.x if esq else s.x) * smoothstep(0.72, 1.0, k)
		var r := Rect2(px, H - s.y * 1.02 + 9.0 * absf(sin(_t * 8.0)), s.x, s.y); draw_set_transform(Vector2.ZERO)
		draw_texture_rect(_tex["danca"], r, false, Color(1, 1, 1, 0.96))
	var c := _centro(); var e := _esc(); var g := _ang()
	draw_set_transform(c, g, Vector2.ONE * e); draw_texture(_tex["bandeja"], Vector2(-172, -88))
	# os copos em pé na bandeja, inclinando junto; a cerveja baixa conforme derrama
	var ct: Texture2D = _tex["chope"]
	for i in 6:
		var cp: Dictionary = copos[i]
		if not cp["viva"]: continue
		var p := Vector2(float(cp["x"]) * 92.0, -14.0 + (5.0 if i % 2 == 0 else -5.0)); var hc := 50.0; var wc := hc * ct.get_width() / float(ct.get_height()); var vz: float = 1.0 - float(cp["cheio"])
		draw_circle(p + Vector2(2, 1), 9.0, Color(0, 0, 0, 0.25)); draw_texture_rect(ct, Rect2(p + Vector2(-wc / 2, -hc), Vector2(wc, hc)), false)
		if vz > 0.06: draw_rect(Rect2(p + Vector2(-wc * 0.36, -hc * 0.97), Vector2(wc * 0.72, hc * 0.82 * vz)), Color(0.82, 0.86, 0.88, 0.75))
	draw_set_transform(Vector2.ZERO)
	for q: Dictionary in _gota: draw_circle(q["p"], 3.5, Color("f0b030"))
	for q: Dictionary in _caindo: draw_set_transform(q["p"], q["r"], Vector2.ONE * 1.4); draw_texture(_tex["chope_cai"], Vector2(-37, -21))
	draw_set_transform(Vector2.ZERO)
	if not geni.is_empty():
		var k2: float = float(geni["t"]); var alvo := _na_bandeja(0.55) + Vector2(-20, -70); var fora := Vector2(W + 60, H * 0.42)
		var pt := fora.lerp(alvo, smoothstep(0.0, 2.4, k2)) if geni["est"] == "vem" else alvo.lerp(fora, smoothstep(0.0, 0.8, k2))
		if geni["est"] == "vem": pt.y += 5.0 * sin(_t * 13.0)
		draw_texture_rect(_tex["braco"], Rect2(pt + Vector2(-18, -70), Vector2(224, 128) * 1.35), false)
		if geni["est"] == "levou": draw_texture_rect(ct, Rect2(pt + Vector2(-20, -50), Vector2(42, 76)), false)
		if geni["est"] == "vem": _text("LEVANTE AS DUAS!", Vector2(W / 2, H * 0.30), 26, UiTheme.YELLOW if int(_t * 5.0) % 2 == 0 else Color.WHITE)
	_fala_em("osvaldo", Vector2(W * 0.30, H * 0.40), 250.0, 0, Color("3a6a8a")); _fala_em("genivaldo", Vector2(W * 0.80, H * 0.36), 220.0, 0, Color("b08a1a")); _por_cima()
	var msg := "DOIS POLEGARES: suba e desça cada mão" if t < 5.0 and fase != "fim" else ("Bandeja RETA! Compense o empurrão" if not danca.is_empty() else ("Devagar... é chope, não é boi" if absf(tilt()) < 0.12 else ("A ESQUERDA tá alta: desça!" if tilt() > 0 else "A DIREITA tá alta: desça!")))
	_topo(msg, UiTheme.GREEN if absf(tilt()) < 0.12 else UiTheme.YELLOW)
	_barra(Rect2(W * 0.3, 42, W * 0.4, 8), prog, UiTheme.GREEN); _text("%d chopes" % vivos(), Vector2(W * 0.3 - 52, 52), 15, UiTheme.YELLOW); _text("Mesa do samba", Vector2(W * 0.7 + 66, 52), 14, UiTheme.CREAM)
	# trilho de cada polegar, com a altura da outra mão marcada
	for i in 2:
		var bx := 30.0 if i == 0 else W - 30.0; var y0 := H - 26.0; var y1 := H * 0.36
		draw_line(Vector2(bx, y0), Vector2(bx, y1), Color(0, 0, 0, 0.55), 14.0); draw_line(Vector2(bx, y0), Vector2(bx, y1), Color(1, 1, 1, 0.22), 4.0)
		var yo := lerpf(y0, y1, clampf(float(mao[1 - i]) + float(empurra[1 - i]), 0, 1)); draw_line(Vector2(bx - 13, yo), Vector2(bx + 13, yo), UiTheme.GREEN, 4.0)
		var ym := lerpf(y0, y1, clampf(float(mao[i]) + float(empurra[i]), 0, 1)); draw_circle(Vector2(bx, ym), 21, Color("2a130a")); draw_circle(Vector2(bx, ym), 17, Color("e8a030")); draw_circle(Vector2(bx, ym - 4), 9, Color(1, 1, 1, 0.3))
