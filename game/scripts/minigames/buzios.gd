extends Control
## BÚZIOS DA DONA ZULEIDE (refeito em 23/12/2026 a pedido do André): visão do Adilson, sentado na frente dela.
## Ela está do outro lado da mesa (sprite animado, voz gravada), joga as conchas na peneira e elas "falam" numa ordem.
## Repita a ordem tocando nas conchas (a mão do Adilson vai junto). 3 rodadas (3, 4 e 5). Dois erros seguidos na rodada e acabou.

signal finished(result: Dictionary)

const D := "res://assets/ui/minigames/"
const CORES := [Color(1.0, 0.95, 0.82), Color(0.80, 0.93, 1.0), Color(1.0, 0.80, 0.78), Color(0.84, 1.0, 0.80)]
const BRILHO := [Color("ffd24a"), Color("5ab8ff"), Color("ff6a5a"), Color("6ae06a")]
const TOM := [0.8, 1.0, 1.22, 1.5]      # cada concha tem a sua nota
## onde as quatro caem na peneira (px da imagem 688x384)
const LUGAR := [Vector2(252, 312), Vector2(312, 334), Vector2(378, 308), Vector2(438, 332)]
const GIRO := [0.35, -0.3, 0.15, -0.5]
const VELAS := [Vector2(262, 78), Vector2(348, 78), Vector2(550, 196), Vector2(565, 200), Vector2(636, 210), Vector2(655, 214), Vector2(44, 186), Vector2(222, 212), Vector2(644, 96)]
## linhas da folha da Zuleide
const JOGA := 0
const FALA := 1
const RI := 2
const TRISTE := 3
const F_OLHA := ["Olha as conchas falando, meu filho. Guarda a ordem.", "bz_olha"]
const F_VEZ := ["Agora é tu. Repete o que elas disseram.", "bz_vez"]
const F_BOM := ["Isso, meu filho. Elas gostaram de tu.", "bz_bom"]
const F_ERRO := ["Ih... tu escutou errado. Vou jogar de novo.", "bz_erro"]
const F_FIM := ["Abriu! Caminho limpo, meu filho. Só não passa pelo Del Rey.", "bz_fim"]
const F_RUIM := ["Viraram de costas. Cinquenta anos e eu nunca vi isso.", "bz_ruim"]

var seq: Array = []
var pos := 0
var rodada := 0
var fase := "joga_conchas"    # joga_conchas | mostra | joga | espera | fim
var t := 0.0
var show_i := -1
var aceso := -1
var aceso_t := 9.0
var erros := 0
var msg := ""
var msg_col := Color.WHITE
var done := false
var autoplay := false
var _auto_t := 0.0
var _t := 0.0
var _esp := 0.0               # quanto falta na fase "espera"
var _depois := Callable()
var _font: Font
var _tex := {}
var _k := 1.0
var _off := Vector2.ZERO
var _pose := JOGA
var _pose_t := 0.0
var _fala := ""
var _fala_t := 99.0
var _fala_d := 0.0
var _voz_ate := 0.0
var _mao := Vector2(512, 336)
var _mao_alvo := Vector2(512, 336)
var _mao_t := 9.0
var _nota: AudioStreamPlayer
var _primeira := true

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	for q in [["sala", "buzios_sala"], ["peneira", "buzios_peneira"], ["zu", "buzios_zuleide"], ["concha", "buzios_conchas"], ["maos", "buzios_maos"]]:
		if ResourceLoader.exists(D + q[1] + ".png"): _tex[q[0]] = load(D + q[1] + ".png")
	_nota = AudioStreamPlayer.new(); add_child(_nota)
	if ResourceLoader.exists("res://assets/audio/sfx/combo.ogg"): _nota.stream = load("res://assets/audio/sfx/combo.ogg")
	_nova()

func onde_onomato() -> Vector2: return Vector2(-1, -1)

func _diz(f: Array, pose := FALA) -> void:
	var cam := "res://assets/audio/vox/zuleide/%s.ogg" % f[1]
	var dur := 2.5
	if ResourceLoader.exists(cam): dur = (load(cam) as AudioStream).get_length()
	_fala = f[0]; _fala_t = 0.0; _fala_d = dur + 0.3; _voz_ate = _t + dur
	if pose >= 0: _pose = pose; _pose_t = 0.0
	if not autoplay or GS.demo: Sfx.say("zuleide", f[1])

func _nova() -> void:
	seq = []
	for i in 3 + rodada: seq.append(randi() % 4)
	pos = 0; fase = "joga_conchas"; t = 0.0; show_i = -1; aceso = -1
	_pose = JOGA; _pose_t = 0.0
	msg = "Olha a ordem das conchas..."; msg_col = Color.WHITE

func _passo() -> float: return maxf(0.46, 0.78 - 0.06 * rodada - 0.04 * float(GS.f("mg_handicap", 0.0)))

func _process(delta: float) -> void:
	_t += delta; aceso_t += delta; _pose_t += delta; _fala_t += delta; _mao_t += delta
	_mao = _mao.lerp(_mao_alvo if _mao_t < 0.32 else Vector2(512, 336), minf(1.0, delta * 18.0))
	queue_redraw()
	if fase == "fim":
		_esp -= delta
		if _esp <= 0.0 and not done: done = true; finished.emit({"win": rodada >= 3, "score": rodada})
		return
	match fase:
		"joga_conchas":
			t += delta
			if t - delta < 0.45 and t >= 0.45: Sfx.play("carta", -4)
			if t > 1.25 and _primeira: _primeira = false; _diz(F_OLHA)
			if t > 1.25 and _t >= _voz_ate: fase = "mostra"; t = 0.25
		"mostra":
			t += delta
			if t >= _passo():
				t = 0.0; show_i += 1
				if show_i >= seq.size():
					fase = "joga"; msg = "Sua vez: toca nas conchas na mesma ordem!"; msg_col = UiTheme.YELLOW
					if rodada == 0 and erros == 0: _diz(F_VEZ)
				else: _acende(int(seq[show_i]))
		"joga":
			if autoplay:
				_auto_t += delta
				if _auto_t > 0.5: _auto_t = 0.0; _toque(int(seq[pos]))
		"espera":
			_esp -= delta
			if _esp <= 0.0: _nova()

func _acende(i: int) -> void:
	aceso = i; aceso_t = 0.0
	if _nota.stream and not (autoplay and not GS.demo):
		_nota.pitch_scale = TOM[i]; _nota.volume_db = -7.0 + Sfx.g("Efeitos"); _nota.play()

func _concha(i: int) -> Vector2: return _off + Vector2(LUGAR[i]) * _k

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if fase != "joga": return
		var best := -1; var bd := 1e9
		for i in 4:
			var d: float = _concha(i).distance_to(e.position)
			if d < bd: bd = d; best = i
		if bd < 78.0 * _k: _toque(best)

func _toque(i: int) -> void:
	_acende(i); _mao_t = 0.0; _mao_alvo = Vector2(LUGAR[i]) + Vector2(12, 4)
	if i == int(seq[pos]):
		pos += 1
		if pos >= seq.size():
			rodada += 1; erros = 0
			if rodada >= 3: _acaba(true); return
			msg = "Isso! Rodada %d de 3 feita." % rodada; msg_col = UiTheme.GREEN
			_diz(F_BOM, RI); fase = "espera"; _esp = maxf(1.6, _voz_ate - _t)
	else:
		Sfx.play("fracasso", -10); erros += 1
		if erros >= 2: _acaba(false); return
		msg = "Errou a ordem. Mais uma chance!"; msg_col = UiTheme.RED
		_diz(F_ERRO, TRISTE); fase = "espera"; _esp = maxf(1.6, _voz_ate - _t)

func _acaba(win: bool) -> void:
	fase = "fim"
	msg = "As conchas abriram o caminho!" if win else "As conchas viraram de costas pra você."
	msg_col = UiTheme.GREEN if win else UiTheme.RED
	Sfx.play("vitoria" if win else "meme_grilo", -8)
	_diz(F_FIM if win else F_RUIM, RI if win else TRISTE); _esp = maxf(2.4, _voz_ate - _t + 0.4)

# ------------------------------------------------------------ DESENHO
func _r(r: Rect2) -> Rect2: return Rect2(_off + r.position * _k, r.size * _k)

func _draw() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0)
	_off = Vector2((W - 688.0 * _k) / 2.0, H - 384.0 * _k)
	draw_rect(Rect2(0, 0, W, H), Color("1a1216"))
	if _tex.has("sala"): draw_texture_rect(_tex["sala"], Rect2(_off, Vector2(688, 384) * _k), false)
	for i in VELAS.size():      # velas tremendo
		var f := 0.75 + 0.25 * sin(_t * (7.0 + i) + i * 2.0)
		for n in 3: draw_circle(_off + Vector2(VELAS[i]) * _k, (7.0 + 8.0 * n) * f * _k, Color(1.0, 0.72, 0.3, 0.07))
	# a Dona Zuleide do outro lado da mesa: atrás da toalha
	if _tex.has("zu"):
		var q := 0
		match _pose:
			JOGA: q = clampi(int(_pose_t * 8.0), 0, 8)
			FALA: q = ([1, 3, 4, 2, 5, 3][int(_t * 7.0) % 6]) if _fala_t < _fala_d - 0.35 else 7 + int(_t * 0.7) % 2
			RI: q = mini(1 + int(_pose_t * 10.0), 3) if _pose_t < 0.3 else 3 + int(_t * 8.0) % 6
			TRISTE: q = clampi(int(_pose_t * 7.0), 0, 8)
		var resp := 1.2 * sin(_t * 1.8)
		draw_texture_rect_region(_tex["zu"], _r(Rect2(344.0 - 113.0, 292.0 - 211.0 + resp, 226, 211)), Rect2(q * 256, _pose * 240, 256, 240))
		# a borda da mesa passa na frente dela
		_mesa_na_frente()
	if _tex.has("peneira"): draw_texture_rect(_tex["peneira"], _r(Rect2(344.0 - 166.0, 316.0 - 78.0 * 0.84 + 0.0, 332, 141)), false)
	for i in [0, 2, 1, 3]: _des_concha(i)
	_maos()
	if _fala_t < _fala_d: MgUi.balao(self, _off + Vector2(398, 142) * _k, _fala, 240.0, 16, 1, clampf(_fala_t / 0.16, 0.0, 1.0), Color("8a4a1a"))
	# placa pequena nos cantos: o rosto dela fica livre
	_placa(Vector2(10, 8), "BÚZIOS  •  rodada %d de 3" % mini(rodada + 1, 3), UiTheme.YELLOW, 16)
	for i in seq.size():
		var c := Vector2(24 + i * 24, 54)
		draw_circle(c, 9, Color("2a130a")); draw_circle(c, 7, UiTheme.GREEN if i < pos else Color("6a5a4a"))
	var fs := 16; var mw := _font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_placa(Vector2(W - mw - 34, 8), msg, msg_col, fs)

## recorta o pedaço da toalha (elipse da mesa) e desenha por cima dela
func _mesa_na_frente() -> void:
	if not _tex.has("sala"): return
	var pts := PackedVector2Array(); var uv := PackedVector2Array()
	for i in 25:
		var x := lerpf(200.0, 488.0, i / 24.0)
		var y := 330.0 - 62.0 * sqrt(maxf(0.0, 1.0 - pow((x - 341.0) / 240.0, 2.0)))
		pts.append(_off + Vector2(x, y) * _k); uv.append(Vector2(x / 688.0, y / 384.0))
	for v: Vector2 in [Vector2(488, 384), Vector2(200, 384)]: pts.append(_off + v * _k); uv.append(v / Vector2(688, 384))
	draw_colored_polygon(pts, Color.WHITE, uv, _tex["sala"])

func _des_concha(i: int) -> void:
	if not _tex.has("concha"): return
	var p := Vector2(LUGAR[i]); var esc := 0.86; var g: float = GIRO[i]; var alto := 0.0
	if fase == "joga_conchas":      # saindo da mão dela e quicando na peneira
		var u := clampf((t - 0.42 - 0.05 * i) / 0.5, 0.0, 1.0)
		if u <= 0.0: return
		p = Vector2(344, 268).lerp(p, u); alto = sin(u * PI) * 44.0; g += (1.0 - u) * 9.0; esc *= lerpf(0.45, 1.0, u)
		if u >= 1.0: alto = maxf(0.0, sin((t - 0.92 - 0.05 * i) * 14.0)) * 7.0 * clampf(1.3 - t, 0.0, 1.0)
	var on := aceso == i and aceso_t < 0.42
	if on: alto += sin(aceso_t / 0.42 * PI) * 16.0; esc *= 1.22; g += sin(aceso_t * 40.0) * 0.12
	var c := _off + p * _k
	draw_set_transform(c + Vector2(0, 12.0 * _k), 0, Vector2(1, 0.4)); draw_circle(Vector2.ZERO, 22.0 * esc * _k, Color(0.12, 0.05, 0.02, 0.45)); draw_set_transform(Vector2.ZERO)
	if on:
		for n in 4: draw_circle(c - Vector2(0, alto * _k), (26.0 + 9.0 * n) * _k, Color(BRILHO[i], 0.20))
		for n in 8:
			var a := TAU * n / 8.0 + aceso_t * 2.0; var r0 := (34.0 + 40.0 * aceso_t) * _k
			draw_line(c - Vector2(0, alto * _k) + Vector2.from_angle(a) * r0, c - Vector2(0, alto * _k) + Vector2.from_angle(a) * (r0 + 11.0 * _k), Color(BRILHO[i], 1.0 - aceso_t / 0.42), 4.0, true)
	draw_set_transform(c - Vector2(0, alto * _k), g, Vector2.ONE)
	var s := 64.0 * esc * _k
	draw_texture_rect_region(_tex["concha"], Rect2(-s / 2, -s / 2, s, s), Rect2(i * 64, 0, 64, 64), CORES[i] if not on else Color(1.25, 1.2, 1.1))
	draw_set_transform(Vector2.ZERO)

## As mãos do Adilson, vistas por ele: a esquerda na mesa, a direita vai até a concha tocada.
func _maos() -> void:
	if not _tex.has("maos"): return
	var s := 0.86
	var resp := 1.5 * sin(_t * 2.1)
	# ponta dos dedos na folha: esquerda (140,84), direita (207,84)
	draw_texture_rect_region(_tex["maos"], _r(Rect2(Vector2(172, 336 + resp) - Vector2(140, 84) * s, Vector2(172, 192) * s)), Rect2(0, 0, 172, 192))
	draw_texture_rect_region(_tex["maos"], _r(Rect2(_mao + Vector2(0, resp) - Vector2(35, 84) * s, Vector2(172, 192) * s)), Rect2(172, 0, 172, 192))

func _placa(p: Vector2, s: String, col: Color, fs: int) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var st := StyleBoxFlat.new(); st.bg_color = Color(0.10, 0.05, 0.05, 0.82); st.set_corner_radius_all(9); st.border_color = Color("8a5a2a"); st.set_border_width_all(2)
	draw_style_box(st, Rect2(p, Vector2(w + 24, 30)))
	draw_string(_font, p + Vector2(12, 21), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
