extends "res://scripts/minigames/base_mg.gd"
## BETO DO ROLO, O ÚLTIMO DONO DO PEDAÇO (31/12/2026). Três fases, cada uma cobra uma coisa que a semana ensinou:
##   1. O PAPELZINHO: ache a cláusula com letra miúda (a lupa do Tico)
##   2. TRÊS POR DEZ: rebata as capinhas e NÃO acerte os copos do bar (balcão e vassourada)
##   3. O BIGODE: jogue verdade na cara dele na hora em que ele vacila. As pistas da semana são as que doem.
## Cinco bigodes de vida pra luta inteira.

const CONTRATO := [
	[["O bar continua com o nome do Osvaldo", ""], ["Cerveja gelada todo dia", ""], ["Aluguel de graça", "só no dia 30 de fevereiro"]],
	[["A mesa de sinuca fica", ""], ["Ninguém é mandado embora", "menos quem trabalha aqui"], ["O Fiado entra quando quiser", ""]],
	[["A lata é do bairro", ""], ["Domingo tem feijoada", ""], ["O bigode é do Osvaldo", "até o Beto achar a navalha"]]]
const FRACAS := ["Conta a lata e fecha essa boca", "Capinha rosa não combina contigo", "Tu tá suando, Beto", "O letreiro tá com erro", "Nem o Fiado te cumprimenta"]
const L := {"abre": ["Antes de contar a lata, assina aqui, véio. É só um papelzinho. Coisa pouca, porra.", "bf_0"], "miuda": ["Que letra miúda, porra? Isso aí é sujeira do papel, meu!", "bf_1"],
	"assinou": ["Assinou! Obrigado pela preferência, véio!", "bf_2"], "capa": ["Então vai na base da capinha! Toma! Toma! Três por dez!", "bf_3"], "ai": ["Ô, cuidado com a mercadoria, porra!", "bf_4"],
	"bigode": ["Chega de papo! Vinte e oito anos afiando essa navalha! Adivinha pra quê!", "bf_5"], "doeu": ["Quem... quem te contou isso, meu?", "bf_6"],
	"perdeu": ["Tá bom! Tá bom, porra! Conta essa lata logo.", "bf_7"], "ganhou": ["É assim que se fecha negócio, véio. Agora eu conto a lata do meu jeito.", "bf_8"]}
const VIDAS := 5
const N_CAPAS := 14

var fase := "abre"          # abre | papel | capa | bigode | fim
var vidas := VIDAS
var rod := 0
var ordem := []
var tempo := 8.0
var revela := 0.0
var _escolha := -1
var objs := []              # {tipo, x, t, dur, ok}
var _solto := 0
var _prox := 0.8
var pose := 100.0           # pose do Beto (a barra dele)
var cartas := []            # {txt, forte}
var _fortes := []
var _ifr := 0
var anel := 0.0
var ciclo := 0
var susto := 0.0
var win := false
var pula := ""            # teste: começa direto nesta fase
var _rects := []
var _bg: Texture2D
var _at := 0.0

func _abre() -> void:
	for q in ["choro", "susto"]: _tex[q] = load("res://assets/portraits/emo/beto_%s.png" % q)
	_tex["b"] = load("res://assets/ui/minigames/bancada/beto.png"); _tex["i"] = Itens.tex("itens"); _bg = load("res://assets/ui/minigames/paisagem/salao.png")
	if GS.f("beto_pistas", 0) >= 2: _fortes.append("E a Brasília que tu deve pro Firmino?")
	if GS.f("beto_pistas", 0) >= 1: _fortes.append("Tu não quer o bar. Tu quer o BIGODE")
	if GS.f("beto_ronda", 0) >= 5: _fortes.append("Eu te vi ensaiando pra cadeira vazia")
	_ifr = randi() % FRACAS.size()
	_diz("beto", L["abre"][0], L["abre"][1])

func _perde_vida(n := 1) -> void:
	vidas = maxi(0, vidas - n); Input.vibrate_handheld(70); Sfx.play("meme_bonk", -4)
	if vidas <= 0: _fecha(false)

func _fecha(v: bool) -> void:
	if fase == "fim": return
	win = v; fase = "fim"; t = 0.0; _est.clear(); objs.clear()
	var f: Array = L["perdeu" if v else "ganhou"]; _diz("beto", f[0], f[1])
	Sfx.play("vitoria" if v else "meme_trombone", -4)
	_estoura("PERDEU A POSE!" if v else "TE ENROLOU!", Vector2(size.x * 0.5, size.y * 0.42), 42, Color("2fb457") if v else Color("ff5a3c"), 2.4)
	if v: Chefes.descobriu("beto")

func _passo(d: float) -> void:
	susto = maxf(0.0, susto - d)
	match fase:
		"abre":
			if pula == "bigode": fase = "bigode"; t = 0.0; _cartas()
			elif t > 0.6 and _calado(): _rodada(0)
		"papel": _p_papel(d)
		"capa": _p_capa(d)
		"bigode": _p_bigode(d)
		"fim": if t > 2.2 and _calado(): _acaba({"win": win, "vidas": vidas, "score": vidas, "pose": pose})

# ------------------------------------------------------------ 1. O PAPELZINHO
func _rodada(i: int) -> void:
	rod = i; fase = "papel"; t = 0.0; ordem = [0, 1, 2]; ordem.shuffle(); tempo = [9.0, 7.0, 5.5][i] - 0.6 * _hand(); revela = 0.0; _escolha = -1

func _p_papel(d: float) -> void:
	if revela > 0.0:
		revela -= d
		if revela <= 0.0:
			if rod < 2: _rodada(rod + 1)
			else: _est.clear(); vidas = mini(VIDAS, vidas + 1); fase = "capa"; t = 0.0; _diz("beto", L["capa"][0], L["capa"][1]); _estoura("REBATA AS CAPINHAS!", Vector2(size.x * 0.5, size.y * 0.4), 30, Color("ff4fa0"), 1.4)
		return
	tempo -= d
	if autoplay and t > 0.4: _assina(_certa() if randf() < 0.8 else randi() % 3)
	elif tempo <= 0.0: _assina(-2)

func _certa() -> int:
	for i in 3: if CONTRATO[rod][ordem[i]][1] != "": return i
	return 0

func _assina(i: int) -> void:
	if revela > 0.0 or fase != "papel": return
	_escolha = _certa(); revela = 2.0 if not autoplay else 0.1
	if i == _escolha: Sfx.play("combo", -4); susto = 1.0; _estoura("LETRA MIÚDA!", Vector2(size.x * 0.64, size.y * 0.3), 30, Color("2fb457"), 1.2); _diz("beto", L["miuda"][0], L["miuda"][1], false)
	else: _estoura("ASSINOU!", Vector2(size.x * 0.64, size.y * 0.3), 32, Color("ff5a3c"), 1.2); _diz("beto", L["assinou"][0], L["assinou"][1], false); _perde_vida()

# ------------------------------------------------------------ 2. TRÊS POR DEZ
func _alvo(o: Dictionary) -> Vector2:
	var k := clampf(float(o["t"]) / float(o["dur"]), 0, 1); var de := Vector2(size.x * 0.5, size.y * 0.36); var ate := Vector2(size.x * float(o["x"]), size.y * 0.80)
	return de.lerp(ate, k) - Vector2(0, sin(k * PI) * size.y * 0.24)

func _p_capa(d: float) -> void:
	_prox -= d
	if _solto < N_CAPAS and _prox <= 0.0 and t > 1.0:
		var copo := _solto > 2 and randf() < 0.28      # os três primeiros são só capinha: aprende antes de complicar
		objs.append({"tipo": "copo" if copo else "capa", "x": randf_range(0.14, 0.86), "t": 0.0, "dur": lerpf(1.55, 1.05, float(_solto) / N_CAPAS) - 0.08 * _hand(), "ok": false}); _solto += 1
		_prox = lerpf(0.95, 0.6, float(_solto) / N_CAPAS); Sfx.play("desliza", -14)
	for o: Dictionary in objs:
		o["t"] = float(o["t"]) + d
		if o["ok"]: continue
		if autoplay and o["tipo"] == "capa" and float(o["t"]) > float(o["dur"]) * 0.7 and randf() < 0.3: _rebate(o)
		if float(o["t"]) >= float(o["dur"]):
			o["ok"] = true; o["t"] = 99.0
			if o["tipo"] == "copo": Sfx.play("garrafa", -10); _estoura("PEGOU O COPO", _alvo(o), 18, Color("c8892a"), 0.7)
			else: _estoura("COLOU NO BALCÃO!", Vector2(size.x * float(o["x"]), size.y * 0.72), 22, Color("ff5a3c"), 0.9); _perde_vida()
			if fase != "capa": return
	objs = objs.filter(func(o: Dictionary) -> bool: return float(o["t"]) < 90.0)
	if _solto >= N_CAPAS and objs.is_empty():
		_est.clear(); vidas = mini(VIDAS, vidas + 1); fase = "bigode"; t = 0.0; anel = 0.0; _diz("beto", L["bigode"][0], L["bigode"][1]); _cartas()

func _rebate(o: Dictionary) -> void:
	if o["tipo"] == "copo":
		o["t"] = 99.0; o["ok"] = true; _estoura("ERA DO BAR!", _alvo({"t": o["dur"], "dur": o["dur"], "x": o["x"]}), 24, Color("ff5a3c"), 0.9); Sfx.play("caixa_quebra", -4); _perde_vida()
	else:
		var p := _alvo(o); o["t"] = 99.0; o["ok"] = true; susto = 0.5; _estoura(["PAFT!", "DEVOLVIDO!", "TROCO!"][randi() % 3], p, 24, Color("ff4fa0"), 0.6); Sfx.play("soco_mesa", -10); Input.vibrate_handheld(25)
		if randi() % 4 == 0: _diz("beto", L["ai"][0], L["ai"][1], false)

# ------------------------------------------------------------ 3. O BIGODE
func _cartas() -> void:
	cartas = []
	for f in _fortes: cartas.append({"txt": f, "forte": true})
	while cartas.size() < 3: cartas.append({"txt": FRACAS[_ifr % FRACAS.size()], "forte": false}); _ifr += 1
	cartas.shuffle()

func dur_anel() -> float: return maxf(1.35, 2.3 - 0.09 * ciclo - 0.12 * _hand())
func vacila() -> bool: return anel >= 0.56 and anel <= 0.84

func _p_bigode(d: float) -> void:
	if t < 1.0: return
	anel += d / dur_anel()
	if autoplay and vacila() and randf() < 0.12: _joga(_forte())
	if anel >= 1.0:
		anel = 0.0; ciclo += 1
		if ciclo >= 11: _fecha(false)

func _forte() -> int:
	for i in cartas.size(): if cartas[i]["forte"]: return i
	return 0

func _joga(i: int) -> void:
	if fase != "bigode" or t < 1.0 or i < 0 or i >= cartas.size(): return
	if not vacila(): anel = 0.0; ciclo += 1; _estoura("ELE NEM OUVIU!", Vector2(size.x * 0.5, size.y * 0.3), 24, Color("ff5a3c"), 0.8); _perde_vida(); return
	var c: Dictionary = cartas[i]; anel = 0.0; ciclo += 1; susto = 1.1
	pose -= 34.0 if c["forte"] else 15.0
	if c["forte"]:
		_fortes.erase(c["txt"]); Sfx.play("meme_boom", -4); Input.vibrate_handheld(90); _estoura("DOEU!", Vector2(size.x * 0.5, size.y * 0.28), 44, Color("2fb457"), 1.1); _diz("beto", L["doeu"][0], L["doeu"][1], false)
	else: Sfx.play("combo", -6); _estoura("ARRANHOU", Vector2(size.x * 0.5, size.y * 0.3), 24, Color("ff9a1f"), 0.7)
	if pose <= 0.0: pose = 0.0; _fecha(true)
	else: _cartas()

# ------------------------------------------------------------ TOQUE
func _aperta(_id: int, p: Vector2) -> void:
	match fase:
		"papel":
			if t < 0.3: return
			for i in _rects.size(): if (_rects[i] as Rect2).has_point(p): _assina(i); return
		"capa":
			var m: Dictionary = {}; var md := 58.0
			for o: Dictionary in objs:
				var ds := _alvo(o).distance_to(p)
				if not o["ok"] and ds < md: md = ds; m = o
			if not m.is_empty(): _rebate(m)
		"bigode":
			for i in _rects.size(): if (_rects[i] as Rect2).has_point(p): _joga(i); return

func _tecla(k: int, on: bool) -> void:
	if not on or not k in [KEY_1, KEY_2, KEY_3]: return
	if fase == "papel": _assina(k - KEY_1)
	elif fase == "bigode": _joga(k - KEY_1)

# ------------------------------------------------------------ DESENHO
func _draw() -> void:
	var W := size.x; var H := size.y; _rects = []
	var k := maxf(W / 688.0, H / 384.0); draw_texture_rect(_bg, Rect2((W - 688.0 * k) / 2.0, H - 384.0 * k, 688.0 * k, 384.0 * k), false, Color(0.62, 0.55, 0.52))
	# a freguesia de plateia, no escuro, assistindo
	for i in 7: Vivo.gente(self, ["firmino", "genivaldo", "gumercindo", "naldo", "cotinha", "nelsinho", "padre"][i], Vector2(70.0 + i * 92.0, 290.0), 1.0, k, Vector2((W - 688.0 * k) / 2.0, H - 384.0 * k), _t, i, 64.0, Color(0.42, 0.36, 0.38))
	draw_circle(Vector2(W * 0.5, H * 0.45), H * 0.52, Color(1, 0.8, 0.45, 0.10))
	_beto(W, H)
	match fase:
		"papel": _d_papel(W, H)
		"capa": _d_capa(W, H)
		"bigode": _d_bigode(W, H)
	_fala_em("beto", Vector2(W * (0.3 if fase == "papel" else 0.57), H * 0.17), 270.0, 1 if fase != "papel" else 0, Color("3f6f3a"))
	_por_cima(); _topo({"abre": "BETO DO ROLO", "papel": "FASE 1: toque na cláusula com PEGADINHA", "capa": "FASE 2: rebata as CAPINHAS, poupe os COPOS", "bigode": "FASE 3: jogue a verdade quando o anel ficar VERDE", "fim": "BETO DO ROLO"}[fase], UiTheme.YELLOW)
	for i in VIDAS: _bigode(Vector2(26 + i * 36, 52), Color("e9dcc0") if i < vidas else Color(0.25, 0.18, 0.15, 0.8))

func _bigode(c: Vector2, cor: Color) -> void:
	for s in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		for i in 9: var a := PI * i / 8.0; pts.append(c + Vector2(s * (7.0 - cos(a) * 7.0), -sin(a) * 5.0))
		pts.append(c + Vector2(s * 16, 5)); pts.append(c + Vector2(s * 7, 5)); pts.append(c + Vector2(0, 2)); draw_colored_polygon(pts, cor)

func _beto(W: float, H: float) -> void:
	var px := W * (0.17 if fase == "papel" else 0.5); var perto := (clampf(float(ciclo) / 11.0, 0, 1) * 0.22 if fase == "bigode" else 0.0)
	var alt := H * (0.60 + perto); var q := int(_t * 8.0) % 9 if Sfx.voice.playing or _t < _voz_ate else int(_t * 1.6) % 2
	if fase == "bigode" and vacila(): q = 3
	var tr := Vector2(sin(_t * 55.0) * 5.0, 0) * minf(1.0, susto); var r := Rect2(Vector2(px - alt / 2.0, H * (0.80 if fase != "bigode" else 0.76) - alt + 2.0 * sin(_t * 2.4)) + tr, Vector2(alt, alt))
	if susto > 0.0 or (fase == "fim" and win): draw_texture_rect(_tex["choro" if fase == "fim" else "susto"], r, false)
	else: _quadro("b", q, 224, r)
	if fase == "bigode":
		_barra(Rect2(W * 0.32, 44, W * 0.36, 11), pose / 100.0, Color("e0483a")); _text("POSE DO BETO", Vector2(W * 0.5, 72), 14, UiTheme.CREAM)

func _d_papel(W: float, H: float) -> void:
	var pw := minf(470.0, W * 0.58); var x := W - pw - 22.0; var pr := Rect2(x, 62, pw, H - 84)
	draw_rect(Rect2(pr.position + Vector2(6, 8), pr.size), Color(0, 0, 0, 0.4)); draw_rect(pr, Color("efe4c8")); draw_rect(pr, Color("6a5638"), false, 3.0)
	draw_string(_font, pr.position + Vector2(18, 30), "CONTRATO DE AMIZADE", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("7a1e1e"))
	var h := (pr.size.y - 58.0) / 3.0
	for i in 3:
		var c: Array = CONTRATO[rod][ordem[i]]; var peg: bool = c[1] != ""; var r := Rect2(x + 12, pr.position.y + 44 + i * h, pw - 24, h - 9); _rects.append(r)
		var abriu := revela > 0.0 and i == _escolha
		draw_rect(r, Color("ffe08a") if abriu else Color("fff7e2")); draw_rect(r, Color("b89a62"), false, 2.0)
		var fs := MgUi.cabe(c[0], r.size.x - 74, 19); draw_string(_font, r.position + Vector2(16, r.size.y * 0.5 + 6 - (9 if abriu else 0)), "%d. %s" % [i + 1, c[0]], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("2a2018"))
		if peg:
			var w := _font.get_string_size("%d. %s" % [i + 1, c[0]], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(_font, r.position + Vector2(18 + w, r.size.y * 0.5 + 1 - (9 if abriu else 0)), "*", HORIZONTAL_ALIGNMENT_LEFT, -1, [24, 19, 16][rod], Color("7a1e1e") if rod == 0 else Color("6a5638"))
		if abriu: draw_string(ThemeDB.fallback_font, r.position + Vector2(18, r.size.y * 0.5 + 17), "* " + String(c[1]), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 30, 16, Color("a82c1a"))
	if revela <= 0.0: _barra(Rect2(x, pr.end.y + 6, pw, 6), tempo / [9.0, 7.0, 5.5][rod], UiTheme.GREEN if tempo > 2.5 else UiTheme.RED)

func _d_capa(W: float, H: float) -> void:
	draw_rect(Rect2(0, H * 0.84, W, H * 0.16), Color("5a3420")); draw_rect(Rect2(0, H * 0.84, W, 6), Color("a8703c"))
	for o: Dictionary in objs:
		var k := clampf(float(o["t"]) / float(o["dur"]), 0, 1); var p := _alvo(o); var s := lerpf(30.0, 92.0, k)
		if k > 0.45: draw_arc(p, s * 0.66, 0, TAU, 28, Color("ff4fa0") if o["tipo"] == "capa" else Color(1, 1, 1, 0.5), 3.0, true)
		draw_set_transform(p, _t * (5.0 if o["tipo"] == "capa" else 0.0) + float(o["x"]) * 9.0 * (1.0 if o["tipo"] == "capa" else 0.0), Vector2.ONE)
		draw_texture_rect_region(_tex["i"], Rect2(-s / 2, -s / 2, s, s), Rect2((12 if o["tipo"] == "capa" else 14) * 64, 0, 64, 64)); draw_set_transform(Vector2.ZERO)
	_text("faltam %d" % (N_CAPAS - _solto + objs.size()), Vector2(W * 0.5, H - 14), 16, UiTheme.CREAM)

func _d_bigode(W: float, H: float) -> void:
	var c := Vector2(W * 0.5, H * 0.40); var on := vacila()
	if t >= 1.0:
		draw_arc(c, 74, 0, TAU, 48, Color(1, 1, 1, 0.35), 5.0, true)
		draw_arc(c, lerpf(150.0, 48.0, anel), 0, TAU, 48, Color("38d25e") if on else Color("ffcf3a"), 9.0 if on else 6.0, true)
	var cw := (W - 40.0) / 3.0; var ch := 62.0
	for i in cartas.size():
		var r := Rect2(14 + i * (cw + 6), H - ch - 10, cw, ch); _rects.append(r)
		UiTheme.desenha_botao(self, r, "", UiTheme.B_OK if on else UiTheme.B_PADRAO, 15)
		var tx: String = cartas[i]["txt"]; var f := ThemeDB.fallback_font; var fs := 16
		var hh := f.get_multiline_string_size(tx, HORIZONTAL_ALIGNMENT_CENTER, cw - 20, fs).y
		draw_multiline_string_outline(f, r.position + Vector2(10, (ch - hh) / 2.0 + 13), tx, HORIZONTAL_ALIGNMENT_CENTER, cw - 20, fs, 2, 5, Color(0, 0, 0, 0.85)); draw_multiline_string(f, r.position + Vector2(10, (ch - hh) / 2.0 + 13), tx, HORIZONTAL_ALIGNMENT_CENTER, cw - 20, fs, 2, Color.WHITE)
