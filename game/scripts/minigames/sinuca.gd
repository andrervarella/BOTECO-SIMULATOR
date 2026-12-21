extends Control
## Sinuca de boteco, versão rápida: quem encaçapar 3 primeiro ganha.
## Sua vez: 1º toque trava a MIRA (seta que balança), 2º toque trava a FORÇA (barra que sobe e desce).
## Acerta se a mira ficou perto do centro e a força caiu na faixa verde. A "mão" (atributo) alarga a tolerância.
## O adversário joga sozinho com uma chance fixa (habilidade). Desenho todo em código: nada de sprite extra.

signal finished(result: Dictionary)

var cseq := 0
var cseq_t := 9.0
var opp_name := "Nelsinho"
var opp_skill := 0.45
var mao := 2            # nível do atributo usado (1-6)
var stake := ""
var need := 3
var me_pts := 0
var opp_pts := 0
var phase := "aim"      # aim, power, roll, opp, end
var t := 0.0
var aim_err := 0.0      # -1..1 (0 = no centro)
var power := 0.0
var msg := ""
var done := false
var autoplay := false
var _auto_t := 0.0
var _font: Font
# animação da tacada
var cue := Vector2.ZERO
var ball := Vector2.ZERO
var pocket := Vector2.ZERO
var _anim_from_c := Vector2.ZERO
var _anim_from_b := Vector2.ZERO
var _anim_to_b := Vector2.ZERO
var _anim_t := 0.0
var _anim_ok := false
var _anim_by_me := true
var _table := Rect2()
var _pockets: Array = []

func _init(p_opp: String, p_skill: float, p_mao: int, p_stake: String) -> void:
	opp_name = p_opp; opp_skill = p_skill; mao = p_mao; stake = p_stake

func _ready() -> void:
	bebado = int(GS.f("mg_bebado", 0))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	await get_tree().process_frame
	_layout()
	resized.connect(_layout)
	_new_shot()

var _bg: Texture2D
## Pano verde da mesa no cenário sinuca_bg.png (688x384).
const FELT := Rect2(128, 73, 431, 240)
func _layout() -> void:
	var W := size.x; var H := size.y
	_bg = load("res://assets/ui/minigames/sinuca_bg.png")
	var k := maxf(W / _bg.get_width(), H / _bg.get_height())
	var off := Vector2((W - _bg.get_width() * k) / 2.0, (H - _bg.get_height() * k) / 2.0)
	_table = Rect2(off + FELT.position * k, FELT.size * k)
	var tw := _table.size.x
	_pockets = []
	for yy in [_table.position.y, _table.end.y]:
		for xx in [_table.position.x, _table.position.x + tw / 2, _table.end.x]:
			_pockets.append(Vector2(xx, yy))

var bebado := 0
func _tol() -> float:
	# bebida: a mira treme (faixa menor); mas um pouco relaxa na bola decisiva
	var tol := clampf(0.16 + 0.05 * mao, 0.18, 0.5) - 0.03 * bebado
	if _decisiva():
		if bebado in [1, 2]: tol += 0.08       # relaxado: não treme na bola decisiva
		elif bebado == 0: tol -= 0.04          # sóbrio: bate o nervoso
	return maxf(0.1, tol)

## Bola decisiva: a que fecha a partida (aí o nervoso bate em quem tá sóbrio).
func _decisiva() -> bool:
	return me_pts == need - 1

func _new_shot() -> void:
	t = 0.0
	pocket = _pockets[randi() % _pockets.size()]
	var c := _table.get_center()
	ball = c + Vector2(randf_range(-0.3, 0.3) * _table.size.x, randf_range(-0.2, 0.2) * _table.size.y)
	ball = ball.lerp(pocket, 0.35)
	var dir := (ball - pocket).normalized()
	cue = ball + dir * randf_range(60, 90)
	cue.x = clampf(cue.x, _table.position.x + 14, _table.end.x - 14)
	cue.y = clampf(cue.y, _table.position.y + 14, _table.end.y - 14)

func _process(delta: float) -> void:
	_shk = maxf(0.0, _shk - delta * 4.0)
	cseq_t += delta
	t += delta
	match phase:
		"aim": aim_err = sin(t * (2.6 + 0.5 * bebado)) + (0.18 * bebado * sin(t * 7.3) if bebado > 0 else 0.0)
		"power": power = 0.5 - 0.5 * cos(t * 3.2)
		"roll", "opp":
			_anim_t += delta * 1.4
			if _anim_t >= 1.0:
				_anim_t = 1.0
				_end_shot()
	if autoplay and not done and phase in ["aim", "power"]:
		_auto_t += delta
		if _auto_t > 0.5 and (randf() < 0.06):
			_auto_t = 0.0
			_tap()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_tap(); accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"):
		_tap(); get_viewport().set_input_as_handled()

func _tap() -> void:
	if done: return
	if phase == "aim":
		phase = "power"; t = 0.0
		Sfx.play("clique", -8)
	elif phase == "power":
		var ok_aim := absf(aim_err) <= _tol()
		var ok_pow := power >= 0.45 and power <= 0.85
		_shoot(ok_aim and ok_pow, true)
		if not ok_aim: msg = ["Mirou na bola, acertou na fé!", "Torto que nem a mesa!"][randi() % 2]
		elif not ok_pow: msg = ["Fraquinho... a bola desistiu no caminho." if power < 0.45 else "Força demais! A bola quase foi pra rua."][0]
		else: msg = ["Na caçapa!", "Bonita, porra!", "Encaçapou!"][randi() % 3]

func _shoot(ok: bool, by_me: bool) -> void:
	_anim_ok = ok; _anim_by_me = by_me
	_anim_from_c = cue; _anim_from_b = ball; _anim_t = 0.0
	if ok:
		_anim_to_b = pocket
	else:
		var d := (pocket - ball).rotated(randf_range(0.35, 0.7) * (1 if randf() < 0.5 else -1))
		_anim_to_b = ball + d * 0.8
		_anim_to_b.x = clampf(_anim_to_b.x, _table.position.x + 10, _table.end.x - 10)
		_anim_to_b.y = clampf(_anim_to_b.y, _table.position.y + 10, _table.end.y - 10)
	phase = "roll" if by_me else "opp"
	Sfx.play("tacada", -2)
	_impacto(0.35)

func _end_shot() -> void:
	var was := phase
	phase = "wait"
	if _anim_ok:
		Sfx.play("cacapa", -2)
		_impacto(0.8)
		if _anim_by_me:
			me_pts += 1
			cseq += 1; cseq_t = 0.0
			if cseq >= 2: Sfx.play("combo", -6)
		else: opp_pts += 1
	elif _anim_by_me:
		cseq = 0
	await get_tree().create_timer(0.7).timeout
	if me_pts >= need or opp_pts >= need:
		done = true; phase = "end"
		var win := me_pts >= need
		msg = "GANHOU! %s paga!" % opp_name if win else "%s levou. Vai ter que pagar." % opp_name
		Sfx.play("vitoria" if win else "fracasso", -2)
		await get_tree().create_timer(1.4).timeout
		finished.emit({"win": win, "me": me_pts, "opp": opp_pts})
		return
	_new_shot()
	if was == "roll":
		# vez do adversário
		msg = "Vez do %s..." % opp_name
		phase = "wait"
		await get_tree().create_timer(0.6).timeout
		var ok := randf() < opp_skill
		_shoot(ok, false)
		msg = ("%s encaçapou. Sorte de quem não paga conta." % opp_name) if ok else ("%s errou! Riu de nervoso." % opp_name)
	else:
		_new_shot()
		phase = "aim"; t = 0.0
		msg = "Sua vez: toque pra travar a MIRA."

func _draw() -> void:
	if _shk > 0.0: draw_set_transform(Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shk * 6.0)
	else: draw_set_transform(Vector2.ZERO)
	var W := size.x; var H := size.y
	if _bg: MgUi.cover(self, _bg, W, H)
	else: draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.05, 0.05, 0.9))
	MgUi.faixa(self, 0, H * 0.1 + 30, W)
	_text("SINUCA — valendo %s" % stake, Vector2(W / 2, H * 0.1), 17, UiTheme.YELLOW)
	_text("Você %d  x  %d %s   (primeiro a %d)" % [me_pts, opp_pts, opp_name, need], Vector2(W / 2, H * 0.1 + 20), 12, UiTheme.CREAM)
	if _table.size == Vector2.ZERO: return
	# a mesa é a do cenário (pano, tabelas e caçapas desenhados no sinuca_bg.png)
	# bolas
	var c_pos := cue; var b_pos := ball
	if phase in ["roll", "opp", "wait"] and _anim_t > 0.0:
		var k := minf(_anim_t * 2.0, 1.0)
		var contact := _anim_from_b + (_anim_from_c - _anim_from_b).normalized() * 12
		c_pos = _anim_from_c.lerp(contact, k)
		var k2 := clampf(_anim_t * 2.0 - 1.0, 0.0, 1.0)
		b_pos = _anim_from_b.lerp(_anim_to_b, ease(k2, 0.5))
	if not (_anim_ok and _anim_t >= 1.0 and phase == "wait"):
		draw_circle(b_pos + Vector2(1, 2), 7, Color(0, 0, 0, 0.35))
		draw_circle(b_pos, 9, Color("d9442b"))
		draw_circle(b_pos + Vector2(-2, -2), 2, Color(1, 1, 1, 0.6))
	draw_circle(c_pos + Vector2(1, 2), 7, Color(0, 0, 0, 0.35))
	draw_circle(c_pos, 9, Color("f4efe0"))
	# mira: linha ideal (bola -> caçapa) e a seta que balança
	if phase in ["aim", "power"]:
		var ideal := (ball - cue).normalized()
		var ang := aim_err * 0.55
		var dir := ideal.rotated(ang)
		draw_dashed_line(ball, pocket, Color(1, 1, 1, 0.25), 1.0, 4.0)
		var good := absf(aim_err) <= _tol()
		# mira: pontilhado fino saindo da FRENTE da bola (não atravessa a bola)
		draw_dashed_line(cue + dir * 16, cue + dir * 120, UiTheme.GREEN if good else UiTheme.YELLOW, 2.0, 7.0)
		draw_circle(pocket, 12, Color(UiTheme.YELLOW, 0.25))
		# taco: fica ATRÁS da bola, com folga que aumenta conforme a força (puxa pra bater)
		var folga := 20.0 + power * 34.0
		var t0 := cue - dir * folga
		var t1 := cue - dir * (folga + 150.0)
		draw_line(t0 + Vector2(2, 3), t1 + Vector2(2, 3), Color(0, 0, 0, 0.35), 7.0)
		draw_line(t0, t1, Color("c8a46a"), 6.0)
		draw_line(t0 + (t1 - t0) * 0.62, t1, Color("5a2f1a"), 7.0)
		draw_line(t0, t0 - dir * -7.0, Color("e8e2d0"), 6.0)
		draw_circle(t0, 3.2, Color("3f7fbf"))
	# barra de força
	var bx := _table.end.x + 30; var by := _table.position.y; var bh := _table.size.y
	draw_rect(Rect2(bx, by, 18, bh), Color("3a302a"))
	draw_rect(Rect2(bx, by + bh * (1 - 0.85), 18, bh * 0.4), Color(UiTheme.GREEN, 0.7))
	if phase == "power":
		var py := by + bh * (1 - power)
		draw_rect(Rect2(bx - 4, py - 2, 26, 4), UiTheme.YELLOW)
	draw_rect(Rect2(bx, by, 18, bh), UiTheme.CREAM, false, 1.5)
	_text("FORÇA", Vector2(bx + 9, by + bh + 14), 9, UiTheme.CREAM)
	var hint := ""
	match phase:
		"aim": hint = "Toque pra travar a MIRA (verde = certo)"
		"power": hint = "Toque pra travar a FORÇA (faixa verde)"
	MgUi.faixa(self, H - 44, 44, W, 0.6)
	_text(msg, Vector2(W / 2, H - 25), 14, UiTheme.CREAM)
	_text(hint, Vector2(W / 2, H - 8), 11, Color(UiTheme.CREAM, 0.7))
	MgUi.combo(self, Vector2(size.x / 2, size.y * 0.30), cseq, cseq_t)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

## Impacto (aprendizados 1.3): pausa curtinha no tempo do jogo + tremida do painel do minigame.
var _shk := 0.0
func _impacto(forca: float) -> void:
	_shk = maxf(_shk, 0.6 * forca)
	Impacto.hit_stop(get_tree(), 0.035 * forca)
