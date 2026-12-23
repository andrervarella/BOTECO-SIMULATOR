extends Control
## ESCONDE O ADILSON (refeito em 23/12/2026 a pedido do André): o sargento da pensão entrou no bar.
## O Adilson está ESCONDIDO DE VERDADE (deitado embaixo da mesa, agachado atrás do balcão, atrás dos engradados).
## O sargento vem andando pra revistar. Toque quando ele pisar na zona amarela: um amigo do bar apronta de verdade
## (sprite + voz gravada), o sargento vira de costas pra ver o que foi e o Adilson corre pro próximo esconderijo.
## Tocou fora de hora ou não tocou: ele revista e desconfia. Três desconfianças e acabou. Na quinta, corre pro banheiro.

signal finished(result: Dictionary)

const BG := "res://assets/ui/minigames/fuga_bg2.png"
const D := "res://assets/ui/minigames/"
const CHAO := 352.0
const CH := 176.0
const CA := 144.0
## esconderijos no cenário 688x384
const SPOTS := {"mesa": {"n": "embaixo da mesa", "x": 328.0}, "engradado": {"n": "atrás dos engradados", "x": 548.0},
	"balcao": {"n": "atrás do balcão", "x": 112.0}, "banheiro": {"n": "no banheiro", "x": 622.0}}
## amigos: linha na folha pensao_amigos, onde ficam (x, y do pé), pra onde o sargento vai olhar
const AMIGOS := {"firmino": {"l": 0, "p": Vector2(300, 312), "olha": 240.0}, "gumercindo": {"l": 1, "p": Vector2(368, 312), "olha": 428.0},
	"osvaldo": {"l": 2, "p": Vector2(176, 304), "olha": 246.0}, "genivaldo": {"l": 3, "p": Vector2(438, 330), "olha": 392.0}}
## rodada: onde o Adilson está, quem distrai, botão, fala (texto do balão = gravação), barulho, estouro, pra onde ele corre, resposta do sargento
const RODADAS := [
	{"s": "mesa", "q": "osvaldo", "b": "OSVALDO: BATER NO BALCÃO", "f": ["Acabou! Fecha a conta e chama a polícia!", "ap5"], "sfx": "soco_mesa", "bum": "BLAM!", "vai": "engradado", "r": 0, "zona": 104.0, "vel": 104.0},
	{"s": "engradado", "q": "firmino", "b": "FIRMINO: GRITAR TRUCO", "f": ["TRUCO, marreco! Corre não, sô!", "t3b"], "sfx": "soco_mesa", "bum": "TRUCO!", "vai": "balcao", "r": -1, "zona": 96.0, "vel": 114.0},
	{"s": "balcao", "q": "genivaldo", "b": "GENIVALDO: DERRUBAR A GARRAFA", "f": ["Segura eu, senão eu caio!", "br1"], "sfx": "garrafa", "bum": "CRASH!", "vai": "mesa", "r": 1, "zona": 88.0, "vel": 124.0},
	{"s": "mesa", "q": "osvaldo", "b": "OSVALDO: COBRAR A GARRAFA", "f": ["Quebrou, vai pra caderneta!", "ap2"], "sfx": "soco_mesa", "bum": "BLAM!", "vai": "engradado", "r": -1, "zona": 80.0, "vel": 134.0},
	{"s": "engradado", "q": "gumercindo", "b": "GUMERCINDO: PEDIR TRUCO", "f": ["TRUCO, tchê! Te aprochega!", "t3a"], "sfx": "soco_mesa", "bum": "TRUCO!", "vai": "banheiro", "r": -1, "zona": 74.0, "vel": 144.0},
]
const S_ENTRA := ["Boa noite. Cadê o Adilson? Tá devendo a pensão.", "sg0"]
const S_ANDA := [["Tô sentindo cheiro de pensão atrasada.", "sg1"], ["Magrinho, bigode e devendo. Ninguém viu, né?", "sg4"]]
const S_OUVIU := [["Hã? Que gritaria é essa aí?", "sg2"], ["Opa. Quem foi que quebrou isso?", "sg3"]]
const S_REVISTA := ["Hum... esse engradado tá me olhando.", "sg5"]
const S_ACHOU := ["Achei! O mandado é da pensão, meu filho. Não é do fiado.", "sg6"]
const S_BANHEIRO := ["No banheiro desse bar eu não entro. Nem com reforço.", "sg7"]
const A_MEDO := ["Sou um engradado. Sou um engradado.", "pe00"]
const A_UFA := ["Ara, essa foi por pouco.", "pe01"]

var autoplay := false
var rnd := 0              # rodada da vez (0..4)
var suspeitas := 0
var est := "entra"        # entra | ronda | anda | revista | ouviu | costas | achou | fim
var t := 0.0              # tempo no estado
var sx := -50.0
var s_dir := 1.0
var s_alvo := 0.0
var ax := 262.0
var a_dir := 1.0
var a_vai := ""           # esconderijo pra onde está correndo
var escondido := ""       # "" = à vista
var apertou := false
var acertou := false
var zona_c := 0.0
var zona_w := 90.0
var am_t := {}            # amigo -> tempo desde que aprontou
var done := false
var _tex := {}
var _font: Font
var _k := 1.0
var _off := Vector2.ZERO
var _btn := Rect2()
var _t := 0.0
var _shake := 0.0
var _est := []
var _po := []
var _passo_t := 0.0
var _ianda := 0
var msg := "Quando ele pisar na ZONA AMARELA, toca: o bar distrai e você troca de esconderijo."
var msg_cor := UiTheme.CREAM
# balões: quem -> [texto, até quando]
var _balao := {}
var _voz_ate := 0.0
var _fila := []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	for q in [["bg", BG], ["s", D + "pensao_moreira.png"], ["am", D + "pensao_amigos.png"], ["a", D + "fuga_adilson_v2.png"], ["deitado", D + "fuga_deitado.png"],
			["espia", D + "fuga_espia.png"], ["mesa", D + "pensao_mesa.png"], ["balcao", D + "pensao_balcao.png"], ["eng", D + "engradados.png"]]:
		if ResourceLoader.exists(q[1]): _tex[q[0]] = load(q[1])
	Sfx.play("porta", -4)
	_diz("moreira", S_ENTRA)

func onde_onomato() -> Vector2: return Vector2(-1, -1)
func _hand() -> float: return float(GS.f("mg_handicap", 0.0))

# ------------------------------------------------------------ VOZES (uma por vez)
func _diz(quem: String, f: Array, fura := false) -> void:
	if fura: _fila.clear()
	elif _t < _voz_ate: _fila = [[quem, f, _t + 4.0]]; return
	var cam := "res://assets/audio/vox/%s/%s.ogg" % [quem, f[1]]
	var dur := 1.8
	if ResourceLoader.exists(cam): dur = (load(cam) as AudioStream).get_length()
	_voz_ate = _t + dur + 0.1
	_balao = {quem: [f[0], _t, _t + dur + 0.35]}
	if not autoplay or GS.demo: Sfx.say(quem, f[1])

func _estoura(txt: String, p: Vector2, fs: int, cor: Color, dur := 1.0) -> void: _est.append({"txt": txt, "p": p, "fs": fs, "cor": cor, "t": 0.0, "dur": dur})
func _avisa(m: String, c: Color) -> void: msg = m; msg_cor = c

# ------------------------------------------------------------ ROTEIRO
func _process(delta: float) -> void:
	var d := minf(delta, 0.1)
	_t += d; t += d
	_shake = maxf(0.0, _shake - d * 2.5)
	for e: Dictionary in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e: Dictionary) -> bool: return float(e["t"]) < float(e["dur"]))
	for p: Dictionary in _po: p["t"] = float(p["t"]) + d
	_po = _po.filter(func(p: Dictionary) -> bool: return float(p["t"]) < 0.5)
	for q: String in am_t: am_t[q] = float(am_t[q]) + d
	if not _fila.is_empty() and _t >= _voz_ate:
		var f: Array = _fila.pop_front()
		if _t <= float(f[2]): _diz(f[0], f[1])
	if done: queue_redraw(); return
	_corre(d)
	match est:
		"entra":      # ele aparece na porta, o Adilson se joga embaixo da mesa
			_vai_s(72.0, 70.0, d)
			if t > 0.9 and escondido == "" and a_vai == "": _foge("mesa")
			if t > 3.6 and escondido != "": _rodada()
		"ronda":      # vai até a ponta mais longe antes de voltar pra revistar
			_vai_s(s_alvo, 135.0, d)
			if absf(sx - s_alvo) < 1.0: _parte()
		"anda":
			var R: Dictionary = RODADAS[rnd]
			_vai_s(s_alvo, float(R["vel"]), d)
			if autoplay and not apertou and absf(sx - zona_c) < zona_w * 0.25: _aperta()
			if est == "anda" and absf(sx - s_alvo) < 1.0: _revista()
		"revista":
			s_dir = signf(float(SPOTS[escondido]["x"]) - sx)
			if t > 2.7 and _t >= _voz_ate and _fila.is_empty(): _de_novo()
		"ouviu":      # susto, corre pra ver o que foi
			if t > 0.45: _vai_s(s_alvo, 190.0, d)
			if t > 0.45 and absf(sx - s_alvo) < 1.0:
				est = "costas"; t = 0.0
				var r: int = RODADAS[rnd]["r"]
				if r >= 0: _diz("moreira", S_OUVIU[r])
		"costas":     # de costas pra você: agora!
			if t > 0.45 and a_vai == "" and escondido != RODADAS[rnd]["vai"]: _foge(RODADAS[rnd]["vai"])
			if t > 1.5 and escondido == RODADAS[rnd]["vai"] and _t >= _voz_ate and _fila.is_empty():
				rnd += 1
				if rnd >= RODADAS.size(): est = "banheiro"; t = 0.0; _diz("moreira", S_BANHEIRO); s_dir = 1.0; _avisa("Trancado no banheiro. O sargento não teve coragem.", UiTheme.GREEN); _estoura("ESCAPOU!", Vector2(200, 150), 44, Color("2fb457"), 2.4); Sfx.play("vitoria", -4)
				else: _rodada()
		"banheiro":
			if t > 3.4 and not done: _fim(true)
		"achou":
			if t > 4.4 and not done: _fim(false)
	queue_redraw()

func _vai_s(x: float, v: float, d: float) -> void:
	if absf(x - sx) > 1.0: s_dir = signf(x - sx)
	sx = move_toward(sx, x, v * d)

func _anda_s() -> bool: return (est in ["ronda", "anda"] or (est == "entra" and sx < 71.0) or (est == "ouviu" and t > 0.45)) and not done

func _rodada() -> void:
	apertou = false; acertou = false; t = 0.0
	var X := float(SPOTS[RODADAS[rnd]["s"]]["x"])
	if absf(sx - X) > 250.0: _parte(); return
	est = "ronda"; s_alvo = 40.0 if X > 330.0 or (X > 250.0 and sx < X) else 640.0
	if _t >= _voz_ate: _diz("moreira", S_ANDA[_ianda % 2]); _ianda += 1

func _parte() -> void:
	var R: Dictionary = RODADAS[rnd]
	est = "anda"; t = 0.0; apertou = false
	var X := float(SPOTS[R["s"]]["x"])
	s_dir = signf(X - sx); s_alvo = X - s_dir * 62.0
	zona_w = float(R["zona"]) * clampf(1.0 - 0.06 * _hand(), 0.75, 1.2)
	zona_c = lerpf(sx, s_alvo, 0.56 + 0.05 * rnd)
	_avisa("Ele vai revistar %s! Toca quando ele pisar na ZONA." % SPOTS[R["s"]]["n"], UiTheme.CREAM)

func _na_zona() -> bool: return est == "anda" and absf(sx - zona_c) <= zona_w * 0.5

func _aperta() -> void:
	if est != "anda" or apertou or done: return
	apertou = true
	var R: Dictionary = RODADAS[rnd]
	if not _na_zona():
		Sfx.play("meme_grilo", -8)
		_avisa(["Cedo demais: o sargento nem piscou.", "Fora de hora. Ninguém ouviu."][randi() % 2] if (sx - zona_c) * s_dir < 0.0 else "Tarde demais: ele já tá em cima!", UiTheme.RED)
		return
	acertou = true
	var am: Dictionary = AMIGOS[R["q"]]
	am_t[R["q"]] = 0.0
	Sfx.play(R["sfx"], -2)
	_diz(R["q"], R["f"], true)
	_estoura(R["bum"], Vector2(float(am["p"].x), 122.0), 25, Color("ff9a1f"), 1.1)
	if absf(sx - float(am["p"].x)) > 115.0: _estoura("!", Vector2(sx, CHAO - 168.0), 34, Color("ff5a3c"), 0.7)
	Input.vibrate_handheld(40)
	est = "ouviu"; t = 0.0
	s_alvo = clampf(float(am["olha"]), 60.0, 640.0); s_dir = signf(s_alvo - sx)
	_avisa("DISTRAIU! Ele virou de costas... CORRE!", UiTheme.GREEN)

func _revista() -> void:
	est = "revista"; t = 0.0
	suspeitas += 1; _shake = 1.0
	Sfx.play("fracasso", -6)
	if suspeitas >= 3:
		est = "achou"; _diz("moreira", S_ACHOU, true)
		_estoura("TE ACHEI!", Vector2(sx, CHAO - 178.0), 38, Color("ff5a3c"), 1.8); Sfx.play("meme_trombone", -4); Input.vibrate_handheld(90)
		ax = float(SPOTS[escondido]["x"]) + s_dir * 22.0; escondido = ""; a_dir = -s_dir
		_avisa("Achou! Três desconfianças e a casa caiu.", UiTheme.RED); return
	_avisa("DESCONFIOU! (%d de 3) Fica quieto..." % suspeitas, UiTheme.RED)
	if escondido == "engradado": _diz("adilson", A_MEDO, true); _diz("moreira", S_REVISTA)
	else: _diz("moreira", S_ANDA[1], true)

func _de_novo() -> void:
	est = "ronda"; t = 0.0; apertou = false
	var X := float(SPOTS[escondido]["x"])
	s_alvo = 40.0 if X > 250.0 else 640.0
	if suspeitas == 1: _diz("adilson", A_UFA)
	_avisa("Ele foi dar outra volta. Vai voltar!", UiTheme.YELLOW)

# ------------------------------------------------------------ ADILSON
func _foge(pra: String) -> void:
	if escondido != "": ax = float(SPOTS[escondido]["x"])
	escondido = ""; a_vai = pra; Sfx.play("tombo", -18)

func _corre(d: float) -> void:
	if a_vai == "": return
	var X := float(SPOTS[a_vai]["x"])
	if absf(X - ax) > 2.0: a_dir = signf(X - ax)
	ax = move_toward(ax, X, 245.0 * d)
	_passo_t += d
	if _passo_t > 0.15: _passo_t = 0.0; _po.append({"p": Vector2(ax - a_dir * 10.0, CHAO + 14.0), "t": 0.0})
	if absf(X - ax) < 1.0:
		escondido = a_vai; a_vai = ""
		Sfx.play("porta" if escondido == "banheiro" else "tombo", -12)
		if est == "costas": _avisa("Escondido %s!" % SPOTS[escondido]["n"], UiTheme.GREEN)

func _fim(win: bool) -> void:
	if done: return
	done = true
	finished.emit({"win": win, "rounds": rnd, "suspeitas": suspeitas})

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed: _aperta()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"): _aperta(); get_viewport().set_input_as_handled()

# ------------------------------------------------------------ DESENHO
func _p(v: Vector2) -> Vector2: return _off + v * _k
func _r(r: Rect2) -> Rect2: return Rect2(_p(r.position), r.size * _k)

func _draw() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0)
	_off = Vector2((W - 688.0 * _k) / 2.0, H - 384.0 * _k)
	var bw := minf(330.0, W * 0.44); _btn = Rect2(14.0 if zona_c > 330.0 else W - bw - 14, H - 62, bw, 50)      # do lado oposto da zona
	if est == "anda":      # nunca em cima da zona
		var za := _off.x + (zona_c - zona_w / 2) * _k; var zb := _off.x + (zona_c + zona_w / 2) * _k
		if zona_c > 330.0: _btn.size.x = clampf(za - 28.0, 170.0, bw)
		else: _btn.size.x = clampf(W - zb - 28.0, 170.0, bw); _btn.position.x = W - _btn.size.x - 14
	var sh := Vector2(randf_range(-4, 4), randf_range(-3, 3)) * _shake; _off += sh
	draw_rect(Rect2(0, 0, W, H), Color("14100e"))
	if _tex.has("bg"): draw_texture_rect(_tex["bg"], Rect2(_off, Vector2(688, 384) * _k), false)
	# atrás do balcão: Osvaldo e, se for a vez, o Adilson agachado
	_amigo("osvaldo")
	if escondido == "balcao" and _tex.has("espia"):
		var ab := 46.0 if _perto() else 76.0 + 2.0 * sin(_t * 3.0)
		draw_texture_rect_region(_tex["espia"], _r(Rect2(112.0 - 56.0 + _treme(), 236.0 - ab, 112, ab + 6.0)), Rect2(8, 0, 112, ab + 6.0))
	if _tex.has("balcao"): draw_texture_rect(_tex["balcao"], _r(Rect2(76, 220, 144, 126)), false)
	# roda de truco: os dois atrás da mesa, o Adilson deitado embaixo
	_amigo("firmino"); _amigo("gumercindo")
	if escondido == "mesa" and _tex.has("deitado"): draw_texture_rect(_tex["deitado"], _r(Rect2(328.0 - 66.0 + _treme(), 285, 132, 53)), false, Color(0.80, 0.78, 0.80))
	if _tex.has("mesa"): draw_texture_rect(_tex["mesa"], _r(Rect2(230, 220, 196, 116)), false)
	_amigo("genivaldo")
	# banheiro: porta encostada, fresta escura e dois olhos
	if escondido == "banheiro":
		var f := _r(Rect2(591, 150, 15, 166))
		draw_rect(f, Color("0c0806")); draw_rect(f, Color("2a1a10"), false, 2.0)
		if fmod(_t, 2.6) > 0.16:
			for i in 2:
				var o := _p(Vector2(595.0 + i * 7.0, 200.0)); draw_circle(o, 3.4 * _k, Color.WHITE); draw_circle(o - Vector2(1.2, 0) * _k, 1.6 * _k, Color.BLACK)
	# engradados: de pé atrás da pilha, espiando pela beirada
	if escondido == "engradado":
		var esp := 24.0 if _perto() else 28.0
		var q := 1 + int(_t * 4.0) % 5
		draw_set_transform(_p(Vector2(556.0 - esp + _treme(), CHAO - 6.0)), 0, Vector2(-1, 1))
		draw_texture_rect_region(_tex["a"], Rect2(-CH * 0.5 * _k, -CA * 1.05 * _k, CH * 1.05 * _k, CA * 1.05 * _k), Rect2(q * CH, CA, CH, CA), Color(0.85, 0.82, 0.8))
		draw_set_transform(Vector2.ZERO)
	if _tex.has("eng"): draw_texture_rect(_tex["eng"], _r(Rect2(548.0 - 62.0, CHAO - 163.0, 124, 177)), false)
	_zona()
	for p: Dictionary in _po: draw_circle(_p(p["p"]), (4.0 + 12.0 * float(p["t"])) * _k, Color(0.8, 0.72, 0.6, 0.4 * (1.0 - float(p["t"]) * 2.0)))
	_sargento()
	if escondido == "": _adilson()
	_off -= sh
	_etiqueta()
	_baloes()
	for e: Dictionary in _est: MgUi.estouro(self, _p(e["p"]), e["txt"], e["fs"], e["cor"], e["t"], e["dur"])
	_hud(W, H)

func _perto() -> bool: return est in ["revista", "achou"] or (est == "anda" and escondido != "" and absf(sx - float(SPOTS[escondido]["x"])) < 110.0)
func _treme() -> float: return sin(_t * 46.0) * 0.9 if _perto() else 0.0

func _amigo(q: String) -> void:
	if not _tex.has("am"): return
	var am: Dictionary = AMIGOS[q]; var pe: Vector2 = am["p"]
	var at := float(am_t.get(q, 99.0))
	var c := 0
	if at < 2.4: c = clampi(int(at * 11.0), 1, 8) if at < 0.8 else ([4, 5, 6, 5] if q != "osvaldo" else [3, 5, 6, 5])[int(at * 7.0) % 4]
	elif q == "osvaldo": c = 8
	else: c = [0, 0, 1, 0][int(_t * 1.6 + float(am["l"])) % 4]
	var pulo := absf(sin(at * 16.0)) * 5.0 if at < 0.9 else 0.0
	var e := 1.0
	if q != "genivaldo": _sombra(pe, 20.0)
	else: _sombra(pe, 24.0)
	var de := e * _k
	draw_texture_rect_region(_tex["am"], Rect2(_p(pe - Vector2(80, 141.0 + pulo)), Vector2(160, 144) * de), Rect2(c * 160, int(am["l"]) * 144, 160, 144), Color(0.96, 0.93, 0.9))
	# quem está pronto pra ajudar pisca
	if est == "anda" and not apertou and RODADAS[rnd]["q"] == q:
		var s := _p(pe + Vector2(0, -128.0 + 4.0 * sin(_t * 8.0)))
		draw_colored_polygon(PackedVector2Array([s + Vector2(-12, -14), s + Vector2(12, -14), s + Vector2(0, 4)]), UiTheme.GREEN if _na_zona() else UiTheme.YELLOW)

func _zona() -> void:
	if est != "anda" or apertou: return
	var dentro := _na_zona(); var c := UiTheme.GREEN if dentro else UiTheme.YELLOW
	var r := _r(Rect2(zona_c - zona_w / 2, CHAO - 9.0, zona_w, 22.0))
	draw_rect(r, Color(c, 0.32 + 0.14 * sin(_t * 8.0))); draw_rect(r, c, false, 3.0)
	_text("AGORA!" if dentro else "ZONA", Vector2(r.get_center().x, r.position.y - 7), 16, c)

func _sargento() -> void:
	if not _tex.has("s"): return
	var ln := 0; var q := 0
	if est == "costas": ln = 1; q = clampi(1 + int(t * 14.0), 1, 8) if t < 0.6 else 6 + int(_t * 2.0) % 3
	elif est == "revista": ln = 2; q = clampi(int(t * 9.0), 0, 8) if t < 1.0 else 5 + int(_t * 4.0) % 3
	elif est == "achou": ln = 3; q = clampi(int(t * 11.0), 0, 8) if t < 0.8 else 7 + int(_t * 6.0) % 2
	elif est == "banheiro": ln = 2; q = 3
	elif _anda_s(): q = 1 + int(_t * (13.0 if est == "ouviu" else 9.0)) % 8
	var pe := _p(Vector2(sx, CHAO + 4.0)); var s := 1.08 * _k
	_sombra(Vector2(sx, CHAO + 4.0), 32.0)
	draw_set_transform(pe - Vector2(0, (6.0 * absf(sin(t * 14.0)) * _k) if est == "ouviu" and t < 0.45 else 0.0), 0, Vector2(s_dir if est != "costas" else 1.0, 1))
	draw_texture_rect_region(_tex["s"], Rect2(-72.0 * s, -133.0 * s, 144.0 * s, 144.0 * s), Rect2(q * 144, ln * 144, 144, 144))
	draw_set_transform(Vector2.ZERO)

func _adilson() -> void:
	if not _tex.has("a"): return
	var s := 1.08 * _k; var y := CHAO + (14.0 if est == "costas" else 0.0)      # passa na frente, nas costas do sargento
	var ln := 0; var q := 0
	if a_vai != "": q = 1 + int(_t * 15.0) % 8
	elif est == "achou": ln = 2; q = 4 + int(_t * 14.0) % 3
	else: ln = 2; q = 1 + int(_t * 10.0) % 4
	_sombra(Vector2(ax, y), 24.0)
	draw_set_transform(_p(Vector2(ax, y)), 0.07 * a_dir if a_vai != "" else 0.0, Vector2(a_dir, 1))
	draw_texture_rect_region(_tex["a"], Rect2(-CH * s / 2, -(CA - 3.0) * s, CH * s, CA * s), Rect2(q * CH, ln * CA, CH, CA))
	draw_set_transform(Vector2.ZERO)

func _sombra(c: Vector2, r: float) -> void:
	draw_set_transform(_p(c), 0, Vector2(1, 0.26)); draw_circle(Vector2.ZERO, r * _k, Color(0, 0, 0, 0.4)); draw_set_transform(Vector2.ZERO)

func _etiqueta() -> void:
	if done: return
	var c := Vector2(ax, CHAO - 150.0)
	match escondido:
		"mesa": c = Vector2(328, 346)
		"balcao": c = Vector2(112, 262)
		"engradado": c = Vector2(548, 176)
		"banheiro": c = Vector2(622, 136)
	var txt := "VOCÊ"; var cor := UiTheme.YELLOW
	if _perto() and est != "achou": txt = "FICA QUIETO!" if est == "revista" else "ELE VEM AÍ!"; cor = UiTheme.RED
	var p := _p(c); var w := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var r := Rect2(p.x - w / 2 - 7, p.y - 11, w + 14, 21)
	draw_rect(r, Color(0.05, 0.03, 0.02, 0.8)); draw_rect(r, Color(cor, 0.8), false, 1.5)
	draw_string(_font, Vector2(p.x - w / 2, p.y + 5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, cor)

func _baloes() -> void:
	for q: String in _balao:
		var b: Array = _balao[q]
		if _t > float(b[2]): continue
		var c := Vector2(ax, CHAO - 132.0)
		if q == "moreira": c = Vector2(sx, CHAO - 134.0)
		elif q == "adilson":
			match escondido:
				"mesa": c = Vector2(300, 296)
				"balcao": c = Vector2(112, 206)
				"engradado": c = Vector2(530, 200)
		else: c = Vector2(AMIGOS[q]["p"]) + Vector2(0, -122)
		c.x = clampf(c.x, 70.0, 618.0)
		MgUi.balao(self, _p(c), b[0], 230.0, 15, 0, clampf((_t - float(b[1])) / 0.16, 0.0, 1.0), Color("2b3d6b") if q == "moreira" else Color("3a2012"))

func _hud(W: float, H: float) -> void:
	MgUi.faixa(self, 0, 48, W, 0.72)
	_text("ESCONDE O ADILSON!", Vector2(W / 2, 21), 19, UiTheme.YELLOW)
	var fs := MgUi.cabe(msg, W - 210, 15)
	_text(msg, Vector2(W / 2, 41), fs, msg_cor)
	for i in RODADAS.size():
		var c := Vector2(20 + i * 18, 18)
		draw_circle(c, 7, Color("2a130a")); draw_circle(c, 5, UiTheme.GREEN if i < rnd else (UiTheme.YELLOW if i == rnd else Color("5a4a3a")))
	for i in 3:
		var c2 := Vector2(W - 22 - i * 26, 18)
		draw_circle(c2, 11, Color("2a130a")); draw_circle(c2, 9, Color("e0483a") if i < suspeitas else Color("4a3a30")); _text("!", c2 + Vector2(0, 6), 15, Color.WHITE)
	if est == "anda" and not apertou:
		var on := _na_zona()
		UiTheme.desenha_botao(self, _btn.grow(4.0 * sin(_t * 10.0)) if on else _btn, RODADAS[rnd]["b"], UiTheme.B_OK if on else UiTheme.B_PERIGO, MgUi.cabe(RODADAS[rnd]["b"], _btn.size.x - 24, 18))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
