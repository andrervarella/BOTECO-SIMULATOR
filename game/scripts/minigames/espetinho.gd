extends Control
## O FIADO ATACA: você é o caramelo. Junte 3 espetinhos no canteiro antes de gastar as 3 chances.
## Dois jeitos de conseguir:
##  1) ROUBAR do prato do Seu Cícero quando ele vira de costas pra assar. Quando ele olha, PARE: Fiado parado vira
##     estátua e ele não vê. Se te pegar andando: berro (perde 1 chance). Com o espetinho na boca: PERSEGUIÇÃO.
##  2) CARINHA DE COITADO na mesa (refeito em 23/12, pedido do André): o Genivaldo amolece e baixa o espetinho.
##     TOQUE quando a mão estiver embaixo (faixa verde) pro Fiado dar o bote. Errou, ele puxa a mão; não perde chance.
## Atrás do isopor ninguém te vê. Bote, fuga e lanche são animados (fiado_rouba.png), Cícero também se mexe.

signal finished(result: Dictionary)

const BG := "res://assets/ui/minigames/espetinho_bg.png"
const SEV_BACK := "res://assets/ui/minigames/cicero_costas.png"
const SEV_FRONT := "res://assets/ui/minigames/cicero_frente.png"
const SEV_RUN := "res://assets/ui/minigames/cicero_corre.png"
const DOG := "res://assets/chars/fiado.png"
const HOME := 0.04
const COVER := [0.22, 0.31]      # isopor
const LADO := 0.055                # o Fiado senta um pouco à direita da mão do Genivaldo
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
var fase := ""                   # "", oferta, bote, come (o Fiado está em cena animada, não anda)
var _ft := 0.0
var _of := 0.0                   # tempo da oferta: a mão do Genivaldo sobe e desce
var _bote_ok := false
var _bote_prato := false
var _mao_vazia := 0.0
var _coracoes: Array = []
var _come_txt := ""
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
			"rouba:res://assets/ui/minigames/fiado_rouba.png", "cos:res://assets/ui/minigames/cicero_costas_anim.png", "fre:res://assets/ui/minigames/cicero_frente_anim.png", "cor:res://assets/ui/minigames/cicero_corre_anim.png",
			"vazia:res://assets/ui/minigames/mesa_mao_vazia.png", "canteiro:res://assets/ui/minigames/canteiro.png", "pata:res://assets/ui/minigames/pata.png", "coracao:res://assets/ui/minigames/coracao.png",
			"isopor:res://assets/ui/minigames/isopor.png", "prato:res://assets/ui/minigames/prato_espetinho.png"]:
		var a: PackedStringArray = k.split(":", true, 1)
		if ResourceLoader.exists(a[1]): _tex[a[0]] = load(a[1])
	_prev_music = Sfx.current_music
	Sfx.music("forro")
	msg = "O FIADO ATACA!"
	sub = "Segure pra andar. Pare na mesa e faça carinha de coitado, ou roube do prato do Cícero."
	_plan("costas")

func _exit_tree() -> void:
	if _prev_music != "": Sfx.music(_prev_music)

func _plan(s: String) -> void:
	sev = s; t_state = 0.0
	match s:
		"costas": t_next = randf_range(3.0, 4.6) - 0.15 * got   # dava pra pouco: ele virava rápido demais
		"hmm": t_next = maxf(0.9, 1.15 - 0.08 * got)
		"olhando": t_next = randf_range(0.9, 1.4)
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
	_mao_vazia = maxf(0.0, _mao_vazia - delta)
	for h in _coracoes: h[2] += delta
	_coracoes = _coracoes.filter(func(h): return h[2] < 1.3)
	if fase != "":
		_tick_fase(delta); queue_redraw(); return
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
	if sev == "olhando" and t_state > 0.35 and _visible_to_sev() and holding:   # parou, passou: vale também com o espetinho na boca
		_flagra(); queue_redraw(); return
	if autoplay: _auto(delta)
	if holding:
		var dir := -1.0 if carrying else 1.0
		x = clampf(x + dir * delta * (0.44 if carrying else 0.36), HOME, PLATE)
		coitado = 0.0
		if not carrying and x >= PLATE and sev in ["costas", "hmm"] and plate > 0:
			_bote_ok = true; _bote_prato = true; _muda("bote")
		elif carrying and x <= HOME + 0.005:
			_lanche("Roubo limpo! O Fiado jantou no canteiro.")
	else:
		# carinha de coitado: parado ao lado da mesa, sem nada na boca
		if not carrying and x > TABLE - 0.07 and x < TABLE + LADO + 0.05 and _coitado_lock <= 0:
			x = move_toward(x, TABLE + LADO, delta * 0.2)
			coitado += delta * 0.7
			if coitado >= 1.0:
				_muda("oferta"); _of = 0.0
				Sfx.play("meme_boing", -12)
				sub = ["O Genivaldo amoleceu: \"Ele tem cara de quem perdeu tudo... igual eu.\"", "O Seu Firmino: \"Ô dó, sô. Dá um pedaço pro minino!\"", "O Genivaldo: \"Vem cá, piá. Só um. Só um!\""][randi() % 3]
		else:
			coitado = maxf(0.0, coitado - delta)
	queue_redraw()

var _f_recent_theft := false

func _muda(f: String) -> void: fase = f; _ft = 0.0; holding = false

## 0 = mão lá em cima, 1 = espetinho na altura da boca. A cada espetinho ganho a mão fica um pouco mais ligeira.
func _altura() -> float:
	return 0.5 - 0.5 * cos(_of * TAU / maxf(1.35, 2.0 - 0.22 * got))
const VERDE := 0.62   # daqui pra cima o bote pega (perto de 40% do tempo)

func _bote() -> void:
	if fase != "oferta": return
	_bote_ok = _altura() >= VERDE; _bote_prato = false
	_muda("bote")

func _tick_fase(d: float) -> void:
	_ft += d
	match fase:
		"oferta":
			_of += d
			if autoplay and _altura() > 0.9: _bote()
			elif _of > 9.0:   # cansou de esperar
				_muda(""); coitado = 0.3; sub = "\"Tá sem fome, é? Então deixa que eu como.\""
		"bote":
			if _ft - d < 0.34 and _ft >= 0.34:   # a dentada
				if _bote_ok:
					carrying = true; _pop = 0.9; _pop_txt = "NHAC!"
					_impacto(0.6); Sfx.play("meme_boing", -4); Input.vibrate_handheld(30)
					if _bote_prato: plate -= 1; _f_recent_theft = true
					else:
						_mao_vazia = 1.3
						for i in 4: _coracoes.append([randf_range(-50, 50), randf_range(-20, 10), -0.12 * i])
						sub = ["Limpo! O Genivaldo ficou conferindo se os dedos vieram todos.", "\"Que fofinho!\" Fofinho nada. Profissional.", "O Firmino bateu palma. Com a mão do copo."][randi() % 3]
				else:
					_pop = 0.7; _pop_txt = "CLAC!"; Sfx.play("meme_scratch", -6); _impacto(0.4)
					sub = ["Mordeu o vento! \"Êpa! Quase levou meu dedo!\"", "Cedo demais! O Genivaldo puxou a mão e contou os dedos.", "\"Calma, caramelo! Educação!\", disse o homem mais bêbado da mesa."][randi() % 3]
			if _ft >= 0.62:
				_muda("")
				if not _bote_ok: coitado = 0.55; _coitado_lock = 0.35
				elif _bote_prato: holding = _dedo   # o dedo que já estava na tela continua valendo
		"come":
			if _ft >= 1.0: _muda(""); _deposit(_come_txt)

## Chegou no canteiro: come ali mesmo e enterra o palito.
func _lanche(texto: String) -> void:
	carrying = false; _come_txt = texto; _muda("come"); Sfx.play("meme_tada", -10)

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
		sev = "perseguindo"; chase = 0.1; sev_x = 0.86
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
	chase += delta * (0.15 + 0.03 * got)
	sev_x = lerpf(sev_x, x + 0.12, delta * 1.2)
	if autoplay:
		_auto_t += delta
		if _auto_t > 0.12: _auto_t = 0.0; _run_step()
	if x <= HOME + 0.005:
		_plan("costas"); sev_x = 0.86
		_lanche("Fugiu com o espetinho na boca! O Cícero ficou sem fôlego e sem espeto.")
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
	if carrying: holding = sev != "olhando" or _hidden() or not _visible_to_sev()
	elif got == 1 and plate > 0:   # um do prato, os outros na carinha de coitado
		holding = (sev == "costas" and (t_state < 0.5 or x > COVER[1])) or (sev == "hmm" and x > COVER[1]) or x < COVER[0]
	else: holding = x < TABLE - 0.02 and sev != "olhando"

var _dedo := false
func _aperta(on: bool) -> void:
	_dedo = on
	if on and fase == "oferta": _bote(); return
	holding = on and fase == ""
	if on: _run_step()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch: _so_toque = true; _aperta(e.pressed); accept_event()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if not _so_toque: _aperta(e.pressed)   # o toque também chega como mouse: vale um só
		accept_event()
var _so_toque := false

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and not e.echo and e.keycode in [KEY_SPACE, KEY_E, KEY_D, KEY_RIGHT, KEY_A, KEY_LEFT]: _aperta(e.pressed)

# ------------------------------------------------------------------ DESENHO
func _px(v: float) -> float:
	return lerpf(size.x * 0.05, size.x * 0.95, v)

func _sheet(key: String, row: int, col: int, cell: int, r: Rect2, mod := Color.WHITE) -> void:
	if not _tex.has(key): return
	draw_texture_rect_region(_tex[key], r, Rect2(col * cell, row * cell, cell, cell), mod)

func onde_onomato() -> Vector2:   # na hora do bote a barra tem que ficar livre
	return Vector2(-1, -1) if fase != "" or _pop > 0.0 else size * Vector2(0.5, 0.38)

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
	if _tex.has("canteiro"):
		draw_texture_rect_region(_tex["canteiro"], Rect2(_px(HOME) - 46, ground - 62, 76, 76), Rect2(64 if got > 0 else 0, 0, 64, 64))
	# isopor (esconderijo)
	var ix := _px((COVER[0] + COVER[1]) / 2.0)
	_prop("isopor", ix, ground, H * 0.15, 4)
	# mesa dos clientes: Genivaldo e Firmino sentados comendo espetinho
	# animados: comendo e rindo; quando o Fiado faz carinha de coitado, olham pra ele com dó
	var mk := "mesa_d" if (coitado > 0.0 and not carrying) or fase == "oferta" or (fase == "bote" and not _bote_prato) else "mesa_c"
	if _mao_vazia > 0.0: mk = "vazia"
	if _tex.has(mk):
		var mt: Texture2D = _tex[mk]
		var mh := H * 0.46; var ks := mh / 192.0; var mw := 256.0 * ks
		var fi := 0
		if mk == "mesa_d": fi = 1 + int(round(_altura() * 4.0)) if fase == "oferta" or (fase == "bote" and _bote_ok) else mini(int(coitado * 2.0), 1)
		elif mk == "mesa_c": fi = (int(_anim * 5.0) % 16 if int(_anim * 5.0) % 16 < 9 else 16 - int(_anim * 5.0) % 16)
		draw_texture_rect_region(mt, Rect2(_px(TABLE) - mw / 2, ground - mh + 3 * ks, mw, mh), Rect2(fi * 256, 0, 256, 192))
	else:
		_prop("mesa", _px(TABLE), ground, H * 0.46, 3)
	# prato de espetinhos (num banquinho ao lado da brasa)
	var px := _px(PLATE) + 6
	_prop("prato", px, ground, H * 0.17, 11)
	draw_string(_font, Vector2(px - 40, ground - H * 0.17 - 4), "x%d" % plate, HORIZONTAL_ALIGNMENT_CENTER, 80, 14, UiTheme.CREAM)
	# Cícero
	var key := "cos"
	match sev:
		"olhando", "berro", "procurando": key = "fre"
		"perseguindo": key = "cor"
	var sx := _px(sev_x if sev == "perseguindo" else 0.9)
	if _tex.has(key):
		var hh := H * 0.48
		var ec := hh / 124.0
		var shake := 3.0 * sin(_anim * 30) if sev in ["hmm", "berro"] else 0.0
		var fc := int(_anim * {"cos": 6.0, "fre": 8.0, "cor": 13.0}[key]) % 8
		draw_texture_rect_region(_tex[key], Rect2(sx - 72 * ec + shake, ground - 140 * ec, 144 * ec, 144 * ec), Rect2(fc * 144, 0, 144, 144))
		match sev:
			"hmm": _balao(Vector2(sx, ground - hh - 6), "VAI VIRAR! PARA!", UiTheme.YELLOW)
			"olhando": _balao(Vector2(sx, ground - hh - 6), "TÔ VENDO!", UiTheme.RED)
			"berro": _balao(Vector2(sx, ground - hh - 6), "SAI, CARAMELO!", UiTheme.RED)
			"procurando": _balao(Vector2(sx, ground - hh - 6), "UÉ?! CADÊ?", UiTheme.ORANGE)
			"perseguindo": _balao(Vector2(sx, ground - hh - 6), "VOLTA AQUI!", UiTheme.RED)
	for s in _smoke:
		draw_circle(Vector2(_px(0.93) + s[0], ground - 140 - s[1] * 50), 6 + s[1] * 8, Color(0.85, 0.85, 0.85, 0.3 * (1.0 - s[1] / 2.0)))
	# Fiado (caramelo do PixelLab: andar, correr, se esgueirar, parado e carinha de coitado)
	if _tex.has("rouba") and (fase in ["bote", "come"] or (carrying and _freeze <= 0.0)):
		_fiado_novo(ground, H)
	elif _tex.has("dog2"):
		var left := carrying or sev == "perseguindo" or (sev == "berro")
		var moving := (holding or sev == "perseguindo") and _freeze <= 0 and not done
		var sitting := (coitado > 0.0 or fase == "oferta") and not carrying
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
		if sitting and fase == "":
			draw_rect(Rect2(dx - 40, top - 14, 80, 8), Color("120f0d"))
			draw_rect(Rect2(dx - 40, top - 14, 80 * minf(coitado, 1.0), 8), UiTheme.BLUE)
			draw_string_outline(_font, Vector2(dx - 80, top - 20), "carinha de coitado...", HORIZONTAL_ALIGNMENT_CENTER, 160, 15, 6, Color(0, 0, 0, 0.85))
			draw_string(_font, Vector2(dx - 80, top - 20), "carinha de coitado...", HORIZONTAL_ALIGNMENT_CENTER, 160, 15, UiTheme.BLUE.lightened(0.45))
		if _hidden() and sev != "costas":
			draw_string(_font, Vector2(dx - 60, top - 6), "escondido", HORIZONTAL_ALIGNMENT_CENTER, 120, 14, UiTheme.GREEN)
	for h in _coracoes:
		if h[2] > 0.0 and _tex.has("coracao"): draw_texture_rect(_tex["coracao"], Rect2(_px(x) + h[0], ground - H * 0.3 + h[1] - h[2] * 50.0, 24, 24), false, Color(1, 1, 1, 1.0 - h[2] / 1.3))
	if fase == "oferta": _barra_bote(W, H, ground)
	if sev == "perseguindo":
		draw_rect(Rect2(W * 0.3, 100, W * 0.4, 12), Color("120f0d"))
		draw_rect(Rect2(W * 0.3, 100, W * 0.4 * chase, 12), UiTheme.RED)
		draw_string(_font, Vector2(0, 132), Pc.t("TOQUE RÁPIDO! TOQUE RÁPIDO!"), HORIZONTAL_ALIGNMENT_CENTER, W, 18, UiTheme.YELLOW)
	draw_string(_font, Vector2(0, 30), Pc.t(msg), HORIZONTAL_ALIGNMENT_CENTER, W, 24, UiTheme.YELLOW)
	draw_string(ThemeDB.fallback_font, Vector2(20, 54), sub, HORIZONTAL_ALIGNMENT_CENTER, W - 40, MgUi.cabe(sub, W - 44, 14), UiTheme.CREAM)
	draw_string(_font, Vector2(16, 84), "Espetinhos: %d/%d" % [got, need], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiTheme.GREEN)
	draw_string(_font, Vector2(W - 120, 84), "Chances: %d" % lives, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiTheme.RED)
	if _pop > 0:
		MgUi.estouro(self, Vector2(_px(x), ground - 150), _pop_txt, 28, Color("8a4ce0") if _pop_txt == "CLAC!" else Color("ff5a3c") if _pop_txt == "NHAC!" else Color("2fb457"), 0.9 - _pop, 0.92)
	if _flash > 0:
		draw_rect(Rect2(0, 0, W, H), Color(1, 0.2, 0.1, _flash * 0.3))
	draw_string(ThemeDB.fallback_font, Vector2(0, H - 8), Pc.t("SEGURE pra andar  •  ele olhou? PARE!  •  na mesa: TOQUE na hora do bote"), HORIZONTAL_ALIGNMENT_CENTER, W, 14, Color(UiTheme.CREAM, 0.85))
	MgUi.combo(self, Vector2(size.x / 2, size.y * 0.30), cseq, cseq_t)

## Fiado com o espetinho: bote (pra direita no prato, pra esquerda na mesa), fuga e lanche. Quadro de 104, pé na linha 79.
func _fiado_novo(ground: float, H: float) -> void:
	var e := H * 0.34 / 96.0
	var lin := 4; var col := int(_anim * 13.0) % 6
	if fase == "bote":
		lin = (3 if _bote_prato else 2) if _bote_ok else 0
		col = mini(int(_ft / 0.62 * 9.0), 8)
	elif fase == "come":
		lin = 5; col = mini(int(_ft * 9.0), 8)
	elif not holding and sev != "perseguindo": lin = 2; col = 8   # parado com o espetinho na boca
	draw_texture_rect_region(_tex["rouba"], Rect2(_px(x) - 52 * e, ground - 79 * e, 104 * e, 104 * e), Rect2(col * 104, lin * 104, 104, 104), Color(1, 1, 1, 0.5) if _hidden() else Color.WHITE)

## Barra do bote + tampinha com a pata: acende quando a mão do Genivaldo está embaixo.
func _barra_bote(W: float, H: float, ground: float) -> void:
	var p := _altura(); var bom := p >= VERDE
	var bw := 210.0; var bx := clampf(_px(TABLE) - bw / 2, 10, W - bw - 10); var by := ground - H * 0.46 - 34.0
	draw_rect(Rect2(bx - 3, by - 3, bw + 6, 22), Color("120f0d"))
	draw_rect(Rect2(bx, by, bw * VERDE, 16), Color("6a3a2a"))
	draw_rect(Rect2(bx + bw * VERDE, by, bw * (1.0 - VERDE), 16), UiTheme.GREEN if bom else UiTheme.GREEN.darkened(0.35))
	draw_rect(Rect2(bx + bw * p - 3, by - 5, 6, 26), UiTheme.CREAM)
	var c := Vector2(W - 74, H - 92)
	MgUi.cap(self, c, 42, Color("3f8f3a") if bom else Color("8a5a2a"), 0.6 if bom else 0.0, fposmod(_anim * 2.0, 1.0) if bom else 0.0)
	if _tex.has("pata"): draw_texture_rect(_tex["pata"], Rect2(c.x - 21, c.y - 22, 42, 42), false)
	var t := "AGORA!" if bom else "ESPERA..."
	var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	draw_string_outline(_font, Vector2(c.x - w / 2, c.y - 50), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 6, Color(0, 0, 0, 0.9))
	draw_string(_font, Vector2(c.x - w / 2, c.y - 50), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.GREEN if bom else UiTheme.CREAM)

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
