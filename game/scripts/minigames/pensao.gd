extends Control
## ESCONDE O ADILSON: o sargento da pensão entrou no bar. O Adilson aparece inteiro, em pé, tentando
## disfarçar. O sargento vem andando até ele; no chão aparece a ZONA do bar onde alguém pode distrair.
## Aperte o botão QUANDO O SARGENTO PISAR NA ZONA: o bar apronta (truco gritado, copo no chão, rádio
## no talo...) e o Adilson corre pro próximo esconderijo. Cedo ou tarde demais = o sargento desconfia.
## Três desconfianças = pego. Última rodada: correr pro banheiro.

signal finished(result: Dictionary)

const BG := "res://assets/ui/minigames/fuga_bg2.png"
const SARG := "res://assets/ui/minigames/fuga_moreira_v2.png"
const ADI := "res://assets/chars/adilson.png"
const CHAO := 352.0
## x de cada esconderijo no cenário 688x384
const SPOTS := [{"n": "Balcão", "x": 118.0}, {"n": "Roda de truco", "x": 322.0}, {"n": "Mesa do Genivaldo", "x": 470.0}, {"n": "Banheiro", "x": 628.0}]
## rodada: botão, o que o bar apronta, voz/sons, largura da zona, tempo do sargento
const RODADAS := [
	{"b": "GRITAR TRUCO!", "ok": "O Firmino gritou TRUCO! O sargento foi conferir as cartas.", "voz": ["firmino", "truco"], "sfx": "carta", "zona": 96.0, "dur": 3.4},
	{"b": "DERRUBAR O COPO", "ok": "O Genivaldo derrubou o copo. O sargento escorregou na cachaça.", "voz": [], "sfx": "garrafa", "zona": 84.0, "dur": 3.1},
	{"b": "RÁDIO NO TALO", "ok": "O Osvaldo botou a Bira FM no talo. O sargento parou pra ouvir a dedicatória.", "voz": [], "sfx": "ooh", "zona": 74.0, "dur": 2.8},
	{"b": "PEDIR SEIS!", "ok": "O Firmino pediu SEIS, LADRÃO! O sargento quis saber quem tava roubando.", "voz": ["firmino", "seis"], "sfx": "carta", "zona": 64.0, "dur": 2.5},
	{"b": "CORRER PRO BANHEIRO", "ok": "Trancado no banheiro do bar. O sargento não teve coragem de entrar.", "voz": [], "sfx": "porta", "zona": 58.0, "dur": 2.3},
]
const FALAS := ["Cadê aquele safado?", "Tá devendo a pensão da mulher dele!", "Três meses atrasada!", "Sinto cheiro de pensão atrasada...", "Magrinho, bigode, devendo. Alguém viu?"]
const CEDO := ["Cedo demais: ninguém ouviu.", "Fora de hora. O sargento nem piscou.", "Afobado! O bar ainda não tava pronto."]
const TARDE := ["O sargento chegou perto demais...", "'Isso aí atrás do engradado é um bigode?'", "'Eu conheço essa camisa listrada.'"]

var autoplay := false
var rnd := 0
var suspeitas := 0
var phase := "intro"      # intro, anda, corre, fim
var t := 0.0
var sx := 720.0           # sargento (coordenada do cenário)
var sx0 := 720.0
var ax := 118.0           # Adilson
var ax_to := 118.0
var spot := 0
var zona_c := 0.0
var zona_w := 90.0
var apertou := false
var msg := "ESCONDE O ADILSON!"
var sub := "O sargento da pensão entrou no bar. SEGURA o dedo e SOLTA quando ele pisar na ZONA AMARELA do chão."
var fala := ""
var fala_t := 0.0
var done := false
var _bg: Texture2D
var _sg: Texture2D
var _ad: Texture2D
var _k := 1.0
var _off := Vector2.ZERO
var _font: Font
var _btn := Rect2()
var _shake := 0.0
var _anim := 0.0
var _flash := 0.0
var _sdir := -1
var _adir := 0            # 0 parado de frente, 1 direita, -1 esquerda
var _ginga := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	if ResourceLoader.exists(BG): _bg = load(BG)
	if ResourceLoader.exists(SARG): _sg = load(SARG)
	if ResourceLoader.exists(ADI): _ad = load(ADI)
	await get_tree().process_frame
	_layout()
	resized.connect(_layout)
	Sfx.play("porta", -4)
	_diz(FALAS[0])
	await get_tree().create_timer(2.4).timeout
	_nova()

func _layout() -> void:
	var W := size.x; var H := size.y
	if _bg:
		_k = maxf(W / _bg.get_width(), H / _bg.get_height())
		_off = Vector2((W - _bg.get_width() * _k) / 2.0, H - _bg.get_height() * _k)
	var bw := minf(300.0, W * 0.4)
	_btn = Rect2(W - bw - 16, H - 74, bw, 58)
	queue_redraw()

func _px(x: float) -> float: return _off.x + x * _k
func _py() -> float: return minf(_off.y + CHAO * _k, size.y - 20)

func _diz(s: String) -> void:
	fala = s; fala_t = 2.2

func _nova() -> void:
	if done: return
	rnd += 1
	if rnd > RODADAS.size():
		_fim(true); return
	var R: Dictionary = RODADAS[rnd - 1]
	phase = "anda"; t = 0.0; apertou = false
	sx0 = sx
	_sdir = 1 if ax > sx else -1
	zona_w = float(R["zona"])
	# a zona fica no meio do caminho, mais perto do Adilson a cada rodada (dá menos tempo de reagir)
	var f := 0.5 + 0.06 * rnd
	zona_c = lerpf(sx0, ax, f)
	msg = "RODADA %d DE %d" % [rnd, RODADAS.size()]
	sub = "Segura o dedo e SOLTA quando ele pisar na zona amarela: %s" % String(R["b"])
	_diz(FALAS[rnd % FALAS.size()])

func _dur() -> float: return float(RODADAS[rnd - 1]["dur"])

func _process(delta: float) -> void:
	_anim += delta * 9.0
	_shake = maxf(0.0, _shake - delta * 2.5)
	_flash = maxf(0.0, _flash - delta * 2.0)
	fala_t = maxf(0.0, fala_t - delta)
	if phase == "anda":
		t += delta
		var k := clampf(t / _dur(), 0.0, 1.0)
		# o sargento para a um passo do Adilson
		sx = lerpf(sx0, ax - 34.0 * _sdir, k)
		if autoplay and not apertou and absf(sx - zona_c) < zona_w * 0.25: _aperta()
		if k >= 1.0 and not apertou: _erro(false)
	elif phase == "corre":
		var d := ax_to - ax
		var passo := 230.0 * delta
		if absf(d) <= passo:
			ax = ax_to; _adir = 0
			phase = "pausa"
			get_tree().create_timer(0.9).timeout.connect(_nova)
		else:
			ax += signf(d) * passo; _adir = int(signf(d))
	queue_redraw()

func _na_zona() -> bool: return absf(sx - zona_c) <= zona_w * 0.5

func _aperta() -> void:
	if phase != "anda" or apertou or done: return
	apertou = true
	if _na_zona(): _acerto()
	else: _erro(true)

func _acerto() -> void:
	var R: Dictionary = RODADAS[rnd - 1]
	_flash = 1.0
	Sfx.play(String(R["sfx"]), -2); Sfx.play("risada", -8)
	var v: Array = R["voz"]
	if v.size() == 2: Sfx.say(String(v[0]), String(v[1]))
	msg = "DISTRAIU!"
	sub = String(R["ok"])
	_diz(["Hã? Quem gritou?", "Opa! Quem derrubou isso?", "Essa música é pra quem?", "Tem ladrão nessa mesa?", "...Aí eu não entro."][rnd - 1])
	_sdir = -_sdir   # ele olha pro outro lado
	_foge(rnd == RODADAS.size())

func _erro(cedo: bool) -> void:
	suspeitas += 1
	_shake = 1.0
	Sfx.play("fracasso", -4)
	msg = "DESCONFIOU! (%d de 3)" % suspeitas
	sub = String((CEDO if cedo else TARDE)[randi() % 3])
	_diz("Hmmm..." if cedo else "ACHEI! ...Não. É o Genivaldo.")
	if suspeitas >= 3:
		phase = "pausa"
		_diz("Adilson! O mandado é da pensão, não é do fiado!")
		get_tree().create_timer(1.6).timeout.connect(func(): _fim(false))
		return
	_foge(false)

## O Adilson corre (sprite inteiro, andando) pro esconderijo mais longe do sargento; na última, pro banheiro.
func _foge(banheiro: bool) -> void:
	var melhor := spot; var dist := -1.0
	for i in SPOTS.size():
		if i == spot: continue
		var d := absf(float(SPOTS[i]["x"]) - sx)
		if d > dist: dist = d; melhor = i
	if banheiro: melhor = SPOTS.size() - 1
	spot = melhor
	ax_to = float(SPOTS[spot]["x"])
	phase = "corre"

func _fim(win: bool) -> void:
	if done: return
	done = true; phase = "fim"
	finished.emit({"win": win, "rounds": rnd, "suspeitas": suspeitas})

## (21/12, gesto) SEGURA o dedo pra armar a bagunça e SOLTA quando o sargento pisar na zona.
var segurando := false
var _sub_antes := ""
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed and phase == "anda" and not apertou and not done:
			segurando = true; _sub_antes = sub
			sub = "Segurando... SOLTA quando ele pisar na zona!"
			Sfx.play("clique", -12)
		elif not e.pressed and segurando:
			segurando = false
			if sub == "Segurando... SOLTA quando ele pisar na zona!": sub = _sub_antes
			_aperta()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_SPACE or e.keycode == KEY_ENTER): _aperta()

# ------------------------------------------------------------------ DESENHO
func _boneco(tex: Texture2D, x: float, row: int, col: int, esc: float, nome: String, cor: Color, ginga := 0.0) -> Rect2:
	var pe := Vector2(_px(x), _py())
	var sz := Vector2(64, 64) * esc
	var dst := Rect2(pe.x - sz.x / 2 + ginga, pe.y - 62 * esc - absf(ginga) * 0.8, sz.x, sz.y)
	draw_set_transform(pe, 0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 20 * esc, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)
	if tex: draw_texture_rect_region(tex, dst, Rect2(col * 64, row * 64, 64, 64))
	var w := _font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	var tp := Vector2(pe.x - w / 2, dst.position.y + 2 * esc)
	draw_string_outline(_font, tp, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.9))
	draw_string(_font, tp, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, cor)
	return dst

func _draw() -> void:
	var W := size.x; var H := size.y
	var sh := Vector2(randf_range(-3, 3), randf_range(-2, 2)) * _shake
	draw_rect(Rect2(0, 0, W, H), Color("14100e"))
	if _bg: draw_texture_rect(_bg, Rect2(_off + sh, Vector2(_bg.get_width(), _bg.get_height()) * _k), false, Color(0.86, 0.84, 0.82))
	var tt := Time.get_ticks_msec() / 1000.0
	var esc := 2.0 * _k
	# zona de distração no chão
	if phase == "anda":
		var dentro := _na_zona()
		var zr := Rect2(_px(zona_c - zona_w / 2), _py() - 10 * _k, zona_w * _k, 22 * _k)
		var zc := UiTheme.GREEN if dentro else UiTheme.YELLOW
		draw_rect(zr, Color(zc, 0.30 + 0.15 * sin(tt * 8.0)))
		draw_rect(zr, zc, false, 3.0)
		var zt := "AGORA!" if dentro else "ZONA"
		var zw := _font.get_string_size(zt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string_outline(_font, Vector2(zr.get_center().x - zw / 2, zr.position.y - 6), zt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0, 0, 0, 0.9))
		draw_string(_font, Vector2(zr.get_center().x - zw / 2, zr.position.y - 6), zt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, zc)
	# quem está mais no fundo desenha primeiro (os dois no mesmo chão: ordem pelo x só pra não piscar)
	var arow := 0; var acol := 0
	if _adir == 1: arow = 1; acol = int(_anim) % 5
	elif _adir == -1: arow = 3; acol = int(_anim) % 5
	var treme := sin(tt * 22.0) * 1.5 * _k if (phase == "anda" and absf(sx - ax) < 110.0) else 0.0
	# 22/12: folha nova com caminhada de lado e pernas (PixelLab); parado, de frente
	var srow := 0; var scol := 1 if (phase != "anda" and apertou and _flash > 0.0) else 0
	if phase == "anda":
		srow = 1 if _sdir == 1 else 2; scol = int(_anim) % 6
	_ginga = 0.0
	var sr := _boneco(_sg, sx, srow, scol, esc * 1.06, "SARGENTO MOREIRA", UiTheme.RED, _ginga)
	var ar := _boneco(_ad, ax + treme / _k, arow, acol, esc, "VOCÊ", UiTheme.YELLOW)
	if fala_t > 0.0 and fala != "":
		MgUi.balao(self, Vector2(sr.get_center().x, sr.position.y + 6), fala, 250.0, 13)
	if phase == "anda" and absf(sx - ax) < 110.0:
		MgUi.balao(self, Vector2(ar.get_center().x, ar.position.y + 6), "Sou um engradado. Sou um engradado.", 200.0, 12)
	# faixa de cima
	MgUi.faixa(self, 0, 76, W)
	draw_string_outline(_font, Vector2(0, 28) + sh, msg, HORIZONTAL_ALIGNMENT_CENTER, W, 24, 4, Color(0, 0, 0, 0.8))
	draw_string(_font, Vector2(0, 28) + sh, msg, HORIZONTAL_ALIGNMENT_CENTER, W, 24, UiTheme.GREEN if _flash > 0.0 else UiTheme.YELLOW)
	draw_multiline_string(ThemeDB.fallback_font, Vector2(20, 50), sub, HORIZONTAL_ALIGNMENT_CENTER, W - 40, 13, 2, UiTheme.CREAM)
	# rodadas e desconfianças
	for i in RODADAS.size():
		var c := Vector2(W / 2 - (RODADAS.size() - 1) * 9 + i * 18, 86)
		draw_circle(c, 5, Color(0, 0, 0, 0.6))
		draw_circle(c, 4, UiTheme.GREEN if i < rnd - 1 else (UiTheme.YELLOW if i == rnd - 1 else Color(UiTheme.CREAM, 0.25)))
	var st := "Desconfiança: %s" % ("! ".repeat(suspeitas) + "· ".repeat(3 - suspeitas)).strip_edges()
	draw_string_outline(_font, Vector2(14, 100), st, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color(0, 0, 0, 0.85))
	draw_string(_font, Vector2(14, 100), st, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiTheme.RED if suspeitas > 0 else UiTheme.CREAM)
	# botão da vez (toque em qualquer lugar também vale)
	if phase == "anda" and rnd >= 1:
		var on := _na_zona()
		var bc := Color("1f6b2a") if on else Color("7a1f1f")
		var br := _btn.grow(4.0 * sin(tt * 10.0)) if on else _btn
		draw_rect(br, bc); draw_rect(br, UiTheme.YELLOW, false, 3.0)
		var bt := String(RODADAS[rnd - 1]["b"])
		var fs := 20
		var bw := _font.get_string_size(bt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if bw > br.size.x - 16: fs = 16; bw = _font.get_string_size(bt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(_font, Vector2(br.position.x + (br.size.x - bw) / 2, br.position.y + br.size.y / 2 + fs * 0.35), bt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTheme.CREAM)
		draw_string(ThemeDB.fallback_font, Vector2(16, H - 14), "segura o dedo e solta na hora certa (qualquer lugar)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(UiTheme.CREAM, 0.85))
