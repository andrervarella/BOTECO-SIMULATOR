extends Control
## O FIADO ATACA: você é o caramelo. Junte 3 espetinhos no canteiro antes de gastar as 3 chances.
## Dois jeitos de conseguir:
##  1) ROUBAR do prato do Seu Cícero quando ele vira de costas pra assar. Se ele virar e te pegar
##     no aberto SEM espetinho: berro, o Fiado se assusta e volta correndo (perde 1 chance).
##     Se te pegar COM o espetinho na boca: PERSEGUIÇÃO, toque rápido pra fugir até o canteiro.
##     Roubo limpo: o Cícero volta e pergunta "ué, cadê o espetinho que tava aqui?".
##  2) CARINHA DE COITADO na mesa dos clientes: pare ao lado da mesa e segure a pose; a barra enche
##     e alguém te joga um pedaço (às vezes o cliente é mão de vaca e te enxota).
## Atrás do isopor ninguém te vê. Música do jogo tocando. Arte: fundo e Cícero do PixelLab
## (model sheet do repo), Fiado e clientes com os sprites do jogo.

signal finished(result: Dictionary)

const BG := "res://assets/ui/minigames/espetinho_bg.png"
const SEV_BACK := "res://assets/ui/minigames/cicero_costas.png"
const SEV_FRONT := "res://assets/ui/minigames/cicero_frente.png"
const SEV_RUN := "res://assets/ui/minigames/cicero_corre.png"
const DOG := "res://assets/chars/fiado.png"
const HOME := 0.04
const COVER := [0.22, 0.31]      # isopor
const TABLE := 0.47              # mesa dos clientes
const PLATE := 0.80              # prato de espetinhos ao lado da brasa

var cseq := 0
var cseq_t := 9.0
var got := 0
var need := 3
var lives := 3
var x := HOME
var carrying := false
var holding := false
var sev := "costas"              # costas, hmm, olhando, berro, perseguindo, procurando
var t_state := 0.0
var t_next := 2.0
var plate := 6                   # espetinhos no prato
var _stole_unseen := false
var coitado := 0.0               # barra da carinha de coitado (0..1)
var _coitado_lock := 0.0
var _k_cade := 0
var chase := 0.0                 # 0..1: quanto o Cícero já te alcançou
var sev_x := 0.86
var msg := ""
var sub := ""
var done := false
var autoplay := false
var _auto_t := 0.0
var _font: Font
var _tex := {}
var _flash := 0.0
var _freeze := 0.0
var _anim := 0.0
var _smoke: Array = []
var _pop := 0.0
var _pop_txt := ""
var _prev_music := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	for k in ["bg:" + BG, "back:" + SEV_BACK, "front:" + SEV_FRONT, "run:" + SEV_RUN, "dog:" + DOG,
			"dog2:res://assets/ui/minigames/fiado_sheet.png", "mesa:res://assets/ui/minigames/mesa_clientes.png",
			"mesa_c:res://assets/ui/minigames/mesa_comendo.png", "mesa_d:res://assets/ui/minigames/mesa_dando.png",
			"isopor:res://assets/ui/minigames/isopor.png", "prato:res://assets/ui/minigames/prato_espetinho.png"]:
		var a: PackedStringArray = k.split(":", true, 1)
		if ResourceLoader.exists(a[1]): _tex[a[0]] = load(a[1])
	_prev_music = Sfx.current_music
	Sfx.music("forro")
	msg = "O FIADO ATACA!"
	sub = "Segure pra andar. Roube do prato quando o Cícero virar pra brasa, ou faça carinha de coitado na mesa dos clientes."
	_plan("costas")

func _exit_tree() -> void:
	if _prev_music != "": Sfx.music(_prev_music)

func _plan(s: String) -> void:
	sev = s; t_state = 0.0
	match s:
		"costas": t_next = randf_range(1.6, 3.0) - 0.2 * got
		"hmm": t_next = maxf(0.35, 0.65 - 0.08 * got)
		"olhando": t_next = randf_range(1.0, 1.6)
		"procurando": t_next = 1.8
		"berro": t_next = 1.3

func _hidden() -> bool:
	return x >= COVER[0] and x <= COVER[1]

func _visible_to_sev() -> bool:
	return not _hidden() and x > COVER[1] - 0.02   # do isopor pra trás ele nem enxerga

func _process(delta: float) -> void:
	_shk = maxf(0.0, _shk - delta * 4.0)
	_flash = maxf(0.0, _flash - delta * 3)
	_pop = maxf(0.0, _pop - delta)
	cseq_t += delta
	_coitado_lock = maxf(0.0, _coitado_lock - delta)
	_anim += delta
	if randf() < delta * 3: _smoke.append([randf_range(-10, 10), 0.0])
	for s in _smoke: s[1] += delta
	_smoke = _smoke.filter(func(s): return s[1] < 2.0)
	if done:
		queue_redraw(); return
	if _freeze > 0:
		_freeze -= delta; queue_redraw(); return
	if sev == "perseguindo":
		_tick_chase(delta); queue_redraw(); return
	t_state += delta
	if t_state >= t_next:
		match sev:
			"costas": _plan("hmm")
			"hmm":
				_plan("olhando"); Sfx.play("meme_boom", -10)
				_impacto(1.0)
				if _stole_unseen:
					_stole_unseen = false
			"olhando":
				if plate < 6 and _f_recent_theft:
					_f_recent_theft = false
					_plan("procurando")
					sub = ["\"Eita, chama! Cadê o espetinho que tava aqui, papai?!\"", "\"Óia! Sumiu mais um! Tem alma penada nessa praça, visse!\"", "\"Visse? Contei seis, agora tem três. Matemática da praça.\""][_k_cade]
					if _k_cade == 0: Sfx.say("cicero", "cade")   # só a primeira tem voz gravada (texto = áudio)
					_k_cade = (_k_cade + 1) % 3
				else:
					_plan("costas")
			"procurando": _plan("costas")
			"berro": _plan("costas")
	# o Cícero virou e você tá no aberto, se mexendo ou perto do prato
	if sev == "olhando" and _visible_to_sev() and (holding or x > PLATE - 0.08):
		_flagra(); queue_redraw(); return
	if autoplay: _auto(delta)
	if holding:
		var dir := -1.0 if carrying else 1.0
		x = clampf(x + dir * delta * 0.32, HOME, PLATE)
		coitado = 0.0
		if not carrying and x >= PLATE and sev in ["costas", "hmm"] and plate > 0:
			carrying = true; plate -= 1; _f_recent_theft = true
			_pop = 0.8; _pop_txt = "NHAC!"; Sfx.play("meme_boing", -6)
		elif carrying and x <= HOME + 0.005:
			_deposit("Roubo limpo! Enterrado no canteiro.")
	else:
		# carinha de coitado: parado ao lado da mesa, sem nada na boca
		if not carrying and absf(x - TABLE) < 0.05 and _coitado_lock <= 0:
			coitado += delta * 0.45
			if coitado >= 1.0:
				coitado = 0.0
				if randf() < 0.72:
					carrying = true
					_pop = 0.9; _pop_txt = "Ownnn!"; Sfx.play("meme_tada", -8)
					sub = ["O Genivaldo chorou: \"Ele tem cara de quem perdeu tudo... igual eu.\" Deu meio espetinho.", "O Seu Firmino: \"Ô dó, sô. Toma, minino.\" Lá vai um espetinho.", "Uma moça na mesa: \"Que fofinho!\" Espetinho grátis."][randi() % 3]
				else:
					_coitado_lock = 2.0
					Sfx.play("meme_scratch", -6)
					_impacto(0.7)
					sub = ["\"Sai pra lá, cachorro! Esse aqui eu paguei!\"", "\"Coitado é eu, que tô devendo o Osvaldo.\""][randi() % 2]
		else:
			coitado = maxf(0.0, coitado - delta)
	queue_redraw()

var _f_recent_theft := false

func _deposit(texto: String) -> void:
	carrying = false; got += 1
	cseq += 1; cseq_t = 0.0
	if cseq >= 2: Sfx.play("combo", -6)
	_pop = 0.9; _pop_txt = "+1 ESPETINHO"
	Sfx.play("meme_tada", -6)
	sub = texto
	if got >= need: _end(true)

func _flagra() -> void:
	_flash = 1.0
	cseq = 0
	if carrying:
		sev = "perseguindo"; chase = 0.15; sev_x = 0.86
		Sfx.play("meme_apito", -4)
		sub = "\"VOLTA AQUI, PIRANGUEIRO!\" TOQUE RÁPIDO pra fugir até o canteiro!"
	else:
		lives -= 1
		Sfx.play("meme_scratch", -4)
		sub = ["\"SAI, CARAMELO!\" O berro foi tão alto que o Fiado voltou de ré.", "\"VAI PRA CASA, ABESTADO!\" O Fiado saiu ganindo.", "\"CUIDA, PAPAI!\" Até o carvão pulou. O Fiado correu sem nada."][clampi(2 - lives, 0, 2)]
		x = HOME; holding = false
		_plan("berro"); _freeze = 1.0
		if lives <= 0: _lose()

func _tick_chase(delta: float) -> void:
	# o Fiado foge pela esquerda; cada toque é uma passada. O Cícero corre atrás.
	chase += delta * (0.22 + 0.04 * got)
	sev_x = lerpf(sev_x, x + 0.12, delta * 1.2)
	if autoplay:
		_auto_t += delta
		if _auto_t > 0.12: _auto_t = 0.0; _run_step()
	if x <= HOME + 0.005:
		_deposit("Fugiu com o espetinho na boca! O Cícero ficou sem fôlego e sem espeto.")
		_plan("costas"); sev_x = 0.86
		return
	if chase >= 1.0:
		lives -= 1; carrying = false; plate = mini(plate + 1, 6)
		Sfx.play("meme_trombone", -4)
		sub = "Pegou o rabo! O espetinho voltou pro prato com marca de dente. O Cícero jura que vende assim mesmo."
		x = HOME; _freeze = 1.4; sev_x = 0.86
		_plan("berro")
		if lives <= 0: _lose()

func _run_step() -> void:
	if sev != "perseguindo": return
	x = maxf(HOME, x - 0.035)
	chase = maxf(0.0, chase - 0.025)

func _lose() -> void:
	done = true
	await get_tree().create_timer(1.3).timeout
	finished.emit({"win": false, "got": got})

func _end(win: bool) -> void:
	if done: return
	done = true
	await get_tree().create_timer(0.9).timeout
	finished.emit({"win": win, "got": got})

func _auto(delta: float) -> void:
	_auto_t += delta
	if carrying:
		holding = not (sev == "olhando" and _visible_to_sev()) and sev != "hmm" or _hidden()
	elif got == 0 and plate > 0:
		holding = sev == "costas" or (_hidden() and sev == "costas")
		if sev != "costas" and not _hidden(): holding = false
	else:
		holding = x < TABLE - 0.04  # vai pra mesa fazer carinha de coitado

func _gui_input(e: InputEvent) -> void:
	var pressed := false
	if e is InputEventScreenTouch: pressed = e.pressed; holding = e.pressed; accept_event()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: pressed = e.pressed; holding = e.pressed; accept_event()
	if pressed: _run_step()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and not e.echo and e.keycode in [KEY_SPACE, KEY_E, KEY_D, KEY_RIGHT, KEY_A, KEY_LEFT]:
		holding = e.pressed
		if e.pressed: _run_step()

# ------------------------------------------------------------------ DESENHO
func _px(v: float) -> float:
	return lerpf(size.x * 0.05, size.x * 0.95, v)

func _sheet(key: String, row: int, col: int, cell: int, r: Rect2, mod := Color.WHITE) -> void:
	if not _tex.has(key): return
	draw_texture_rect_region(_tex[key], r, Rect2(col * cell, row * cell, cell, cell), mod)

func _draw() -> void:
	if _shk > 0.0: draw_set_transform(Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shk * 6.0)
	else: draw_set_transform(Vector2.ZERO)
	var W := size.x; var H := size.y
	var ground := H * 0.86
	if _tex.has("bg"):
		var bg: Texture2D = _tex["bg"]
		var k := maxf(W / bg.get_width(), H / bg.get_height())
		var sz := bg.get_size() * k
		draw_texture_rect(bg, Rect2((W - sz.x) / 2, H - sz.y, sz.x, sz.y), false)
	draw_rect(Rect2(0, 0, W, 96), Color(0.08, 0.05, 0.04, 0.75))
	# canteiro
	draw_rect(Rect2(_px(HOME) - 30, ground - 4, 70, 12), Color("5a3a22"))
	for k in got: draw_line(Vector2(_px(HOME) - 20 + k * 14, ground - 4), Vector2(_px(HOME) - 14 + k * 14, ground - 26), Color("c9a77a"), 3.0)
	# isopor (esconderijo)
	var ix := _px((COVER[0] + COVER[1]) / 2.0)
	_prop("isopor", ix, ground, H * 0.15, 4)
	# mesa dos clientes: Genivaldo e Firmino sentados comendo espetinho
	# animados: comendo e rindo; quando o Fiado faz carinha de coitado, olham pra ele com dó
	var mk := "mesa_d" if (coitado > 0.0 and not carrying) else "mesa_c"
	if _tex.has(mk):
		var mt: Texture2D = _tex[mk]
		var mh := H * 0.46; var ks := mh / 192.0; var mw := 256.0 * ks
		var fi := mini(int(coitado * 8.0), 8) if mk == "mesa_d" else (int(_anim * 5.0) % 16 if int(_anim * 5.0) % 16 < 9 else 16 - int(_anim * 5.0) % 16)
		draw_texture_rect_region(mt, Rect2(_px(TABLE) - mw / 2, ground - mh + 3 * ks, mw, mh), Rect2(fi * 256, 0, 256, 192))
	else:
		_prop("mesa", _px(TABLE), ground, H * 0.46, 3)
	# prato de espetinhos (num banquinho ao lado da brasa)
	var px := _px(PLATE) + 6
	_prop("prato", px, ground, H * 0.17, 11)
	draw_string(_font, Vector2(px - 40, ground - H * 0.17 - 4), "x%d" % plate, HORIZONTAL_ALIGNMENT_CENTER, 80, 14, UiTheme.CREAM)
	# Cícero
	var key := "back"
	match sev:
		"olhando", "berro", "procurando": key = "front"
		"perseguindo": key = "run"
	var sx := _px(sev_x if sev == "perseguindo" else 0.9)
	if _tex.has(key):
		var tex: Texture2D = _tex[key]
		var hh := H * 0.48
		var w := hh * tex.get_width() / tex.get_height()
		var shake := 3.0 * sin(_anim * 30) if sev in ["hmm", "berro"] else 0.0
		var bob := 4.0 * absf(sin(_anim * 14)) if sev == "perseguindo" else 0.0
		draw_texture_rect(tex, Rect2(sx - w / 2 + shake, ground - hh - bob, w, hh), false)
		match sev:
			"hmm": _balao(Vector2(sx, ground - hh - 6), "hmm...?", UiTheme.YELLOW)
			"olhando": _balao(Vector2(sx, ground - hh - 6), "TÔ VENDO!", UiTheme.RED)
			"berro": _balao(Vector2(sx, ground - hh - 6), "SAI, CARAMELO!", UiTheme.RED)
			"procurando": _balao(Vector2(sx, ground - hh - 6), "UÉ?! CADÊ?", UiTheme.ORANGE)
			"perseguindo": _balao(Vector2(sx, ground - hh - 6), "VOLTA AQUI!", UiTheme.RED)
	for s in _smoke:
		draw_circle(Vector2(_px(0.93) + s[0], ground - 140 - s[1] * 50), 6 + s[1] * 8, Color(0.85, 0.85, 0.85, 0.3 * (1.0 - s[1] / 2.0)))
	# Fiado (caramelo do PixelLab: andar, correr, se esgueirar, parado e carinha de coitado)
	if _tex.has("dog2"):
		var left := carrying or sev == "perseguindo" or (sev == "berro")
		var moving := (holding or sev == "perseguindo") and _freeze <= 0 and not done
		var sitting := coitado > 0.0 and not carrying
		var row := 6; var n := 8; var fps := 6.0
		if sitting:
			row = 8; n = 9; fps = 7.0
		elif moving and (sev == "perseguindo" or carrying):
			row = 2; n = 6; fps = 14.0
		elif moving and sev == "costas":
			row = 0; n = 6; fps = 10.0
		elif moving:
			row = 4; n = 8; fps = 9.0
		if not sitting and left: row += 1
		var col := int(_anim * fps) % n
		var dw := H * 0.34
		var dx := _px(x)
		var mod := Color(1, 1, 1, 0.5) if _hidden() else Color.WHITE
		_sheet("dog2", row, col, 96, Rect2(dx - dw / 2, ground - dw + 13.0 * dw / 96.0, dw, dw), mod)
		var top := ground - dw * 0.55
		if carrying:
			var mx := dx + (-dw * 0.3 if left else dw * 0.3)
			draw_line(Vector2(mx - 14, top + 30), Vector2(mx + 14, top + 24), Color("c9a77a"), 3.0)
			draw_rect(Rect2(mx - 6, top + 20, 12, 8), Color("8a3b1c"))
		if sitting:
			draw_rect(Rect2(dx - 40, top - 14, 80, 8), Color("120f0d"))
			draw_rect(Rect2(dx - 40, top - 14, 80 * coitado, 8), UiTheme.BLUE)
			draw_string(_font, Vector2(dx - 80, top - 20), "carinha de coitado...", HORIZONTAL_ALIGNMENT_CENTER, 160, 11, UiTheme.BLUE)
		if _hidden() and sev != "costas":
			draw_string(_font, Vector2(dx - 60, top - 6), "escondido", HORIZONTAL_ALIGNMENT_CENTER, 120, 12, UiTheme.GREEN)
	if sev == "perseguindo":
		draw_rect(Rect2(W * 0.3, 100, W * 0.4, 12), Color("120f0d"))
		draw_rect(Rect2(W * 0.3, 100, W * 0.4 * chase, 12), UiTheme.RED)
		draw_string(_font, Vector2(0, 132), "TOQUE RÁPIDO! TOQUE RÁPIDO!", HORIZONTAL_ALIGNMENT_CENTER, W, 18, UiTheme.YELLOW)
	draw_string(_font, Vector2(0, 30), msg, HORIZONTAL_ALIGNMENT_CENTER, W, 24, UiTheme.YELLOW)
	draw_string(ThemeDB.fallback_font, Vector2(20, 54), sub, HORIZONTAL_ALIGNMENT_CENTER, W - 40, 12, UiTheme.CREAM)
	draw_string(_font, Vector2(16, 84), "Espetinhos: %d/%d" % [got, need], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiTheme.GREEN)
	draw_string(_font, Vector2(W - 120, 84), "Chances: %d" % lives, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiTheme.RED)
	if _pop > 0:
		draw_string(_font, Vector2(_px(x) - 100, ground - 150 - (1.0 - _pop) * 30), _pop_txt, HORIZONTAL_ALIGNMENT_CENTER, 200, 26, UiTheme.YELLOW)
	if _flash > 0:
		draw_rect(Rect2(0, 0, W, H), Color(1, 0.2, 0.1, _flash * 0.3))
	draw_string(ThemeDB.fallback_font, Vector2(0, H - 8), "SEGURE pra andar  •  pare na mesa pra fazer carinha de coitado  •  atrás do isopor ninguém te vê", HORIZONTAL_ALIGNMENT_CENTER, W, 11, Color(UiTheme.CREAM, 0.85))
	MgUi.combo(self, Vector2(size.x / 2, size.y * 0.30), cseq, cseq_t)

func _prop(key: String, cx: float, ground: float, h: float, pad_bottom: int) -> void:
	# desenha uma imagem pela altura, com o pé no chão (pad_bottom = linhas transparentes embaixo)
	if not _tex.has(key): return
	var t: Texture2D = _tex[key]
	var k := h / t.get_height()
	var w := t.get_width() * k
	draw_texture_rect(t, Rect2(cx - w / 2, ground - h + pad_bottom * k, w, h), false)

func _balao(p: Vector2, t: String, c: Color) -> void:
	var r := Rect2(p.x - 74, p.y - 30, 148, 26)
	draw_rect(r, Color(0.1, 0.07, 0.06, 0.92)); draw_rect(r, c, false, 2.0)
	draw_string(_font, Vector2(r.position.x, r.position.y + 19), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 15, c)

## Impacto (aprendizados 1.3): pausa curtinha no tempo do jogo + tremida do painel do minigame.
var _shk := 0.0
func _impacto(forca: float) -> void:
	_shk = maxf(_shk, 0.6 * forca)
	Impacto.hit_stop(get_tree(), 0.035 * forca)
