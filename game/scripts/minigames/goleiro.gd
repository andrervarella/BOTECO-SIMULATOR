extends Control
## GENIVALDO NO GOL: o Real Matismo bate os pênaltis e você posiciona o Genivaldo
## (arraste o dedo pros lados) pra bola pegar NA CARA dele. Cada defesa deixa a cara
## mais arrebentada (olho roxo, galo, nariz inchado, esparadrapo). Sem sangue: é desenho animado.
## Ele é bêbado: anda devagar e balança. Nas últimas cobranças o batedor muda o canto no meio.

signal finished(result: Dictionary)

## a arquibancada (dois caixotes e um muro) comenta cada bola
const ZOA_PEGOU := ["'Esse aí pega até conta de luz!'", "'Bebeu, mas tá jogando mais que o time todo!'", "'Dá um contrato pra ele! De gari!'", "'A cara dele já era feia mesmo, vai fundo!'", "'Genivaldo na seleção! Na seleção do bar!'"]
const ZOA_GOL := ["'Ô Genivaldo, a bola é a redonda!'", "'Tira a latinha da mão, desgraça!'", "'Meu avô pegava essa. E ele tá morto!'", "'Frangueiro! Isso aí é goleiro de totó!'", "'Acorda ele que o jogo já começou!'"]
var zoa := ""

const BG := "res://assets/ui/cenas/campo_varzea.png"
const GENI := "res://assets/chars/genivaldo.png"

var total := 6
var chute := 0
var defesas := 0
var dano := 0
var gx := 0.5            # posição do Genivaldo no gol (0..1)
var quer := 0.5          # onde o dedo mandou ir
var tx := 0.5            # onde a bola vai
var t := 0.0
var dur := 1.5
var fase := "espera"     # espera | mira | fim
var mudou := false
var msg := "Arraste o dedo: bote a CARA do Genivaldo na frente da bola!"
var msg_col := Color.WHITE
var flash := 0.0
var treme := 0.0
var done := false
var autoplay := false
var placar: Array = []
var _font: Font
var _bg: Texture2D
var _gk: Texture2D
var _g := Rect2()
var _tempo := 0.0
var seq := 0
var seq_t := 9.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(BG): _bg = load(BG)
	if ResourceLoader.exists(GENI): _gk = load(GENI)
	_proximo(1.3)

func _proximo(espera: float) -> void:
	fase = "espera"
	await get_tree().create_timer(espera).timeout
	if done: return
	tx = randf_range(0.1, 0.9)
	# não deixa a bola ir sempre onde ele já está
	if absf(tx - gx) < 0.2: tx = clampf(gx + (0.35 if gx < 0.5 else -0.35), 0.1, 0.9)
	dur = maxf(0.85, 1.55 - 0.1 * chute - 0.06 * float(GS.f("mg_handicap", 0.0)))
	t = 0.0; mudou = false; fase = "mira"
	msg = "Cobrança %d de %d! Bota a cara!" % [chute + 1, total]; msg_col = UiTheme.YELLOW
	Sfx.play("chute_gol", -6)

func _process(delta: float) -> void:
	_tempo += delta
	seq_t += delta
	flash = maxf(0.0, flash - delta * 2.5)
	treme = maxf(0.0, treme - delta * 3.0)
	if done:
		queue_redraw(); return
	if Input.is_action_pressed("ui_left"): quer = clampf(quer - delta * 1.2, 0.0, 1.0)
	if Input.is_action_pressed("ui_right"): quer = clampf(quer + delta * 1.2, 0.0, 1.0)
	if autoplay and fase == "mira": quer = tx + (0.16 if (chute % 3 == 2) else 0.0)
	# o Genivaldo anda devagar e cambaleia (bêbado)
	var vel := 0.95 - 0.04 * dano
	gx = move_toward(gx, quer, vel * delta)
	if fase == "mira":
		t += delta
		# finta: nas últimas, o batedor muda o canto no meio do caminho
		if chute >= 3 and not mudou and t > dur * 0.45:
			mudou = true
			if randf() < 0.6: tx = clampf(1.0 - tx + randf_range(-0.1, 0.1), 0.1, 0.9)
		if t >= dur: _chegou()
	queue_redraw()

func _real_x() -> float:
	return clampf(gx + 0.035 * sin(_tempo * 2.3) + 0.02 * sin(_tempo * 5.1), 0.03, 0.97)

func _chegou() -> void:
	var pegou := absf(_real_x() - tx) < 0.115
	chute += 1
	placar.append(pegou)
	if pegou:
		defesas += 1; dano += 1
		seq += 1; seq_t = 0.0
		if seq >= 2: Sfx.play("combo", -6)
		flash = 1.0; treme = 1.0
		Sfx.play("soco_mesa", -1)
		Sfx.play("torcida_gol", -3)
		msg = ["NA CARA! DEFENDEU!", "PEGOU DE NARIZ! QUE GOLEIRO!", "A CARA SALVOU DE NOVO!", "DEFESA DE TESTA! SEM QUERER!", "NO OLHO! MAS NÃO ENTROU!", "ELE NEM VIU! MAS PEGOU!"][mini(dano - 1, 5)]
		msg_col = UiTheme.GREEN
		zoa = ZOA_PEGOU[randi() % ZOA_PEGOU.size()]
	else:
		zoa = ZOA_GOL[randi() % ZOA_GOL.size()]
		Sfx.play("torcida_uuh", -3)
		seq = 0
		msg = ["Gol do Real Matismo... o Genivaldo tava olhando a latinha.", "Passou! Ele pulou pro lado da cerveja.", "Gol deles. O Genivaldo acenou pra bola."][randi() % 3]
		msg_col = UiTheme.RED
	fase = "fim"
	if chute >= total:
		done = true
		await get_tree().create_timer(1.6).timeout
		msg = "%d defesas com a cara! %s" % [defesas, "HERÓI!" if defesas >= 3 else "Pelo menos tentou."]; msg_col = UiTheme.YELLOW
		queue_redraw()
		await get_tree().create_timer(1.6).timeout
		finished.emit({"defesas": defesas, "win": defesas >= 3, "score": defesas})
		return
	_proximo(1.25)

func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0) or e is InputEventScreenDrag or (e is InputEventScreenTouch and e.pressed):
		if _g.size.x > 0.0: quer = clampf((e.position.x - _g.position.x) / _g.size.x, 0.0, 1.0)
		accept_event()

## Cara arrebentada, desenhada por cima do sprite (coordenadas do sprite de 64px).
func _cara(o: Vector2, k: float) -> void:
	var roxo := Color(0.42, 0.18, 0.55, 0.85)
	if dano >= 1:
		draw_circle(o + Vector2(24.6, 16.4) * k, 2.7 * k, roxo)
		draw_arc(o + Vector2(24.6, 16.4) * k, 2.7 * k, 0, TAU, 14, Color(0.2, 0.08, 0.3), 0.5 * k, true)
	if dano >= 2:
		draw_circle(o + Vector2(30.5, 8.4) * k, 2.6 * k, Color("e0707a"))
		draw_circle(o + Vector2(29.8, 7.6) * k, 0.9 * k, Color("ffd0d0"))
	if dano >= 3:
		draw_circle(o + Vector2(32.2, 16.4) * k, 2.7 * k, roxo)
		draw_arc(o + Vector2(32.2, 16.4) * k, 2.7 * k, 0, TAU, 14, Color(0.2, 0.08, 0.3), 0.5 * k, true)
	if dano >= 4:
		draw_circle(o + Vector2(28.4, 20.0) * k, 3.0 * k, Color("e83a2a"))
		draw_circle(o + Vector2(27.6, 19.0) * k, 0.9 * k, Color("ffb0a0"))
		draw_set_transform(o + Vector2(35.0, 21.5) * k, 0.5, Vector2.ONE)
		draw_rect(Rect2(-2.6 * k, -0.9 * k, 5.2 * k, 1.8 * k), Color("f4ead0"))
		draw_rect(Rect2(-0.8 * k, -0.9 * k, 1.6 * k, 1.8 * k), Color("d8c8a0"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if dano >= 5:
		draw_circle(o + Vector2(23.0, 7.6) * k, 2.3 * k, Color("e0707a"))
		draw_rect(Rect2(o + Vector2(27.6, 23.6) * k, Vector2(1.6, 1.4) * k), Color("1a1010"))
	if dano >= 6:
		draw_set_transform(o + Vector2(21.0, 21.0) * k, -0.4, Vector2.ONE)
		draw_rect(Rect2(-2.4 * k, -0.8 * k, 4.8 * k, 1.6 * k), Color("f4ead0"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if dano >= 1:   # estrelinhas girando: quanto mais bolada, mais estrela
		for i in mini(dano + 1, 6):
			var a := _tempo * 3.0 + TAU * i / float(mini(dano + 1, 6))
			var sp := o + Vector2(28.5, 4.0) * k + Vector2(cos(a) * 9.0 * k, sin(a) * 2.6 * k)
			draw_circle(sp, 1.0 * k, UiTheme.YELLOW)
			draw_line(sp - Vector2(1.6 * k, 0), sp + Vector2(1.6 * k, 0), UiTheme.YELLOW, 0.5 * k)
			draw_line(sp - Vector2(0, 1.6 * k), sp + Vector2(0, 1.6 * k), UiTheme.YELLOW, 0.5 * k)

func _draw() -> void:
	var W := size.x; var H := size.y
	var gw := minf(W * 0.56, 520.0); var gh := gw * 0.36
	var g := Rect2((W - gw) / 2, H * 0.2, gw, gh)
	var sh := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 7.0 * treme
	draw_set_transform(sh, 0.0, Vector2.ONE)
	if _bg:
		var cv: Array = MgUi.cover(self, _bg, W, H)
		var k0: float = cv[0]; var off: Vector2 = cv[1]
		g = Rect2(off + Vector2(221, 136) * k0, Vector2(252, 118) * k0)
		gw = g.size.x; gh = g.size.y
	else:
		draw_rect(Rect2(0, 0, W, H), Color("6b4a2e"))
		draw_rect(g, Color(0, 0, 0, 0.3)); draw_rect(g, Color("e8e0d0"), false, 5.0)
	_g = g
	# aviso de onde a bola vai (cresce conforme ela chega)
	if fase == "mira":
		var f := clampf(t / dur, 0.0, 1.0)
		var alvo := Vector2(g.position.x + gw * tx, g.position.y + gh * 0.42)
		draw_arc(alvo, lerpf(46.0, 14.0, f), 0, TAU, 28, Color(UiTheme.RED, 0.5 + 0.5 * f), 4.0, true)
		draw_line(alvo - Vector2(10, 0), alvo + Vector2(10, 0), Color(UiTheme.RED, 0.9), 2.0)
		draw_line(alvo - Vector2(0, 10), alvo + Vector2(0, 10), Color(UiTheme.RED, 0.9), 2.0)
	# Genivaldo (maior que o gol é exagero de propósito: a cara precisa aparecer)
	var k := gh / 64.0 * 1.28
	var rx := _real_x()
	var pe := Vector2(g.position.x + gw * rx, g.end.y + 6.0)
	var o := Vector2(pe.x - 29.0 * k, pe.y - 62.0 * k)
	var incl := 0.07 * sin(_tempo * 2.3) + (0.25 * flash)
	draw_set_transform(sh + pe, incl, Vector2.ONE)
	var ol := o - pe
	if _gk: draw_texture_rect_region(_gk, Rect2(ol, Vector2(64, 64) * k), Rect2(0, 0, 64, 64))
	else: draw_rect(Rect2(ol + Vector2(18, 4) * k, Vector2(24, 58) * k), Color("c8a83a"))
	_cara(ol, k)
	# a latinha que ele não larga
	draw_rect(Rect2(ol + Vector2(16.0, 43.0) * k, Vector2(4.0, 6.5) * k), Color("d8d8d8"))
	draw_rect(Rect2(ol + Vector2(16.0, 45.0) * k, Vector2(4.0, 2.0) * k), Color("c83a2a"))
	draw_set_transform(sh, 0.0, Vector2.ONE)
	# bola chegando
	if fase == "mira":
		var f2 := clampf((t - dur * 0.45) / (dur * 0.55), 0.0, 1.0)
		if f2 > 0.0:
			var b0 := Vector2(g.get_center().x, H * 0.95)
			var b1 := Vector2(g.position.x + gw * tx, g.position.y + gh * 0.42)
			var bp := b0.lerp(b1, f2); bp.y -= sin(f2 * PI) * 30.0
			var br := lerpf(26.0, 11.0, f2)
			draw_circle(bp + Vector2(2, 3), br, Color(0, 0, 0, 0.4))
			draw_circle(bp, br, Color("f4f0e6")); draw_arc(bp, br, 0, TAU, 20, Color("2a2a2a"), 2.0, true)
			draw_circle(bp, br * 0.32, Color("2a2a2a"))
	if flash > 0.0:
		var c := Vector2(g.position.x + gw * tx, g.position.y + gh * 0.42)
		for i in 8:
			var a2 := TAU * i / 8.0
			draw_line(c + Vector2.from_angle(a2) * 20.0, c + Vector2.from_angle(a2) * (20.0 + 46.0 * flash), Color(UiTheme.YELLOW, flash), 5.0)
		_text("POW!", c + Vector2(0, -gh * 0.5), 34, Color(UiTheme.YELLOW, flash))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	MgUi.combo(self, Vector2(W * 0.14, H * 0.5), seq, seq_t)
	MgUi.faixa(self, 0, 46, W)
	_text("GENIVALDO NO GOL  •  defenda com a cara", Vector2(W / 2, 20), 16, UiTheme.YELLOW)
	var px := W / 2 - total * 13.0
	for i in total:
		var c2 := Color(1, 1, 1, 0.25)
		if i < placar.size(): c2 = UiTheme.GREEN if placar[i] else UiTheme.RED
		draw_circle(Vector2(px + i * 26 + 13, 36), 7, c2)
	MgUi.faixa(self, H - 42, 42, W, 0.6)
	_text(msg, Vector2(W / 2, H - 18), 15, msg_col)
	if zoa != "" and fase == "fim": MgUi.balao(self, Vector2(W * 0.84, H * 0.52), "TORCIDA: " + zoa, 230.0, 12)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
