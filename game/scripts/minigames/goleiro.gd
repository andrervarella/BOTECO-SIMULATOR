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
const GENI := "res://assets/ui/minigames/geni_goleiro.png"   # 192x144: linha 0 cambaleando, 1 levou na cara, 2 pulou pro lado errado
const BOLA := "res://assets/ui/minigames/bola_gira.png"       # 12 quadros de 64: a bola girando de verdade
## onde está o nariz dele em cada quadro (pra cara arrebentada acompanhar a cabeça)
const NARIZ := [[Vector2(111, 50), Vector2(110, 51), Vector2(109, 45), Vector2(108, 40), Vector2(108, 38), Vector2(108, 42), Vector2(108, 45), Vector2(108, 42), Vector2(108, 38)],
	[Vector2(111, 50), Vector2(110, 51), Vector2(107, 43), Vector2(100, 38), Vector2(98, 37), Vector2(96, 37), Vector2(98, 37), Vector2(108, 43), Vector2(114, 53)],
	[Vector2(111, 50), Vector2(108, 49), Vector2(107, 44), Vector2(113, 44), Vector2(119, 57), Vector2(134, 96), Vector2(134, 116), Vector2(133, 114), Vector2(133, 113)]]
## falas do bêbado (texto do balão = gravação)
const FALA_ANTES := [["Goleiro, eu. Eu só vim buscar uma gelada, daí.", "gl00"], ["Tô vendo três bola, piá. Vou na do meio.", "gl01"], ["Vem, bola. Vem com o tio.", "gl02"]]
const FALA_PEGOU := [["Peguei. Peguei com o nariz, daí.", "gl03"], ["Ói... quem foi que apagou a luz?", "gl04"], ["Defendi! Isso vale uma cerveja, né?", "gl05"]]
const FALA_GOL := [["Essa eu deixei. A bola tava com pressa.", "gl06"], ["Era a outra bola, piá. A da esquerda.", "gl07"], ["A trave se mexeu. Eu vi. Ela se mexeu.", "gl08"], ["Seu juiz, a bola tá bêbada, daí.", "gl09"]]
const FALA_FIM := ["Acabou? Então cadê a minha gelada?", "gl10"]
var fala := ""
var fala_t := 99.0
var _iant := 0
var _ipeg := 0
var _igol := 0
var _pose := 0            # 0 cambaleia, 1 levou na cara, 2 caiu pro lado errado
var _pose_t := 0.0
var _espelha := false
var _bt := 0.0            # giro da bola
var _bp := Vector2.ZERO   # bola depois do lance
var _bv := Vector2.ZERO
var _bk := 1.0
var _bsolta := 0          # 0 na marca/voando, 1 rebateu na cara, 2 na rede
var _rede := 0.0
var _bola: Texture2D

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
	if ResourceLoader.exists(BOLA): _bola = load(BOLA)
	_diz(FALA_ANTES[0]); _iant = 1
	_proximo(3.9 if not autoplay else 1.3)

func _diz(f: Array) -> void:
	fala = f[0]; fala_t = 0.0; Sfx.say("genivaldo", f[1])

func _proximo(espera: float) -> void:
	fase = "espera"
	await get_tree().create_timer(espera).timeout
	if done: return
	_bsolta = 0; _pose = 0; zoa = ""
	# de vez em quando ele comenta antes da cobrança (e o batedor espera ele acabar de falar)
	if chute in [2, 4] and _iant < FALA_ANTES.size():
		_diz(FALA_ANTES[_iant]); _iant += 1
		if not autoplay: await get_tree().create_timer(2.6).timeout
		if done or not is_inside_tree(): return
	tx = randf_range(0.1, 0.9)
	# não deixa a bola ir sempre onde ele já está
	if absf(tx - gx) < 0.2: tx = clampf(gx + (0.35 if gx < 0.5 else -0.35), 0.1, 0.9)
	dur = maxf(0.85, 1.55 - 0.1 * chute - 0.06 * float(GS.f("mg_handicap", 0.0)))
	t = 0.0; mudou = false; fase = "mira"
	msg = "Cobrança %d de %d! Bota a cara!" % [chute + 1, total]; msg_col = UiTheme.YELLOW
	Sfx.play("chute_gol", -6)

func _process(delta: float) -> void:
	_tempo += delta
	seq_t += delta; fala_t += delta; _pose_t += delta
	_rede = maxf(0.0, _rede - delta * 1.6)
	if fase == "mira": _bt += delta * 16.0
	elif _bsolta > 0:
		_bv.y += 900.0 * delta; _bp += _bv * delta; _bt += _bv.x * delta * 0.05
		var ch := _g.end.y + (40.0 if _bsolta == 1 else 2.0)
		if _bp.y > ch and _bv.y > 0.0: _bp.y = ch; _bv = Vector2(_bv.x * 0.6, -_bv.y * 0.45)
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
		Sfx.play("torcida_gol", -9)
		_pose = 1; _pose_t = 0.0; _bsolta = 1; _bp = _alvo(); _bv = Vector2(randf_range(120, 260) * (1.0 if randf() < 0.5 else -1.0), -330.0)
		_diz(FALA_PEGOU[_ipeg % FALA_PEGOU.size()]); _ipeg += 1
		msg = ["NA CARA! DEFENDEU!", "PEGOU DE NARIZ! QUE GOLEIRO!", "A CARA SALVOU DE NOVO!", "DEFESA DE TESTA! SEM QUERER!", "NO OLHO! MAS NÃO ENTROU!", "ELE NEM VIU! MAS PEGOU!"][mini(dano - 1, 5)]
		msg_col = UiTheme.GREEN
		zoa = ZOA_PEGOU[randi() % ZOA_PEGOU.size()]
	else:
		zoa = ZOA_GOL[randi() % ZOA_GOL.size()]
		Sfx.play("torcida_uuh", -9)
		_pose = 2; _pose_t = 0.0; _espelha = tx > _real_x(); _bsolta = 2; _rede = 1.0; _bp = _alvo(); _bv = Vector2(0, 40)
		_diz(FALA_GOL[_igol % FALA_GOL.size()]); _igol += 1
		seq = 0
		msg = ["Gol do Real Matismo... o Genivaldo tava olhando a latinha.", "Passou! Ele pulou pro lado da cerveja.", "Gol deles. O Genivaldo acenou pra bola."][randi() % 3]
		msg_col = UiTheme.RED
	fase = "fim"
	if chute >= total:
		done = true
		await get_tree().create_timer(2.9).timeout
		_pose = 0; _diz(FALA_FIM)
		msg = "%d defesas com a cara! %s" % [defesas, "HERÓI!" if defesas >= 3 else "Pelo menos tentou."]; msg_col = UiTheme.YELLOW
		queue_redraw()
		await get_tree().create_timer(2.5).timeout
		finished.emit({"defesas": defesas, "win": defesas >= 3, "score": defesas})
		return
	_proximo(1.25 if autoplay else 3.0)

func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0) or e is InputEventScreenDrag or (e is InputEventScreenTouch and e.pressed):
		if _g.size.x > 0.0: quer = clampf((e.position.x - _g.position.x) / _g.size.x, 0.0, 1.0)
		accept_event()

func _alvo() -> Vector2: return Vector2(_g.position.x + _g.size.x * tx, _g.position.y + _g.size.y * 0.16)
func onde_onomato() -> Vector2: return Vector2(-1, -1)

## Cara arrebentada por cima do sprite, presa no nariz (n = nariz na tela, k = pixels de tela por pixel do sprite, e = espelho).
func _cara(n: Vector2, k: float, e: float) -> void:
	var P := func(x: float, y: float) -> Vector2: return n + Vector2(x * e, y) * k
	var roxo := Color(0.36, 0.13, 0.50, 0.62)
	if dano >= 1:
		draw_circle(P.call(-9.0, -5.0), 4.6 * k, roxo); draw_arc(P.call(-9.0, -5.0), 4.6 * k, 0, TAU, 18, Color(0.18, 0.06, 0.28, 0.9), 1.0 * k, true)
	if dano >= 2:
		draw_circle(P.call(-4.0, -20.0), 4.2 * k, Color("2a130a")); draw_circle(P.call(-4.0, -20.0), 3.4 * k, Color("e0606c")); draw_circle(P.call(-5.0, -21.2), 1.2 * k, Color("ffd0d0"))
	if dano >= 3:
		draw_circle(P.call(2.0, -6.0), 4.2 * k, roxo); draw_arc(P.call(2.0, -6.0), 4.2 * k, 0, TAU, 18, Color(0.18, 0.06, 0.28, 0.9), 1.0 * k, true)
	if dano >= 4:   # nariz inchado
		draw_circle(P.call(1.0, 1.0), 6.2 * k, Color("2a130a")); draw_circle(P.call(1.0, 1.0), 5.2 * k, Color("f0412c")); draw_circle(P.call(-0.8, -1.0), 1.6 * k, Color("ffb0a0"))
	if dano >= 5: _curativo(P.call(-13.0, -13.0), 0.5 * e, k)
	if dano >= 6: _curativo(P.call(-11.0, 5.0), -0.45 * e, k)
	if dano >= 1:
		var ne := mini(dano + 1, 6)
		for i in ne:
			var a := _tempo * 3.0 + TAU * i / float(ne)
			var c: Vector2 = P.call(-4.0, -31.0) + Vector2(cos(a) * 22.0, sin(a) * 6.0) * k
			var pts := PackedVector2Array()
			for q in 10: pts.append(c + Vector2.from_angle(TAU * q / 10.0 - PI / 2) * (4.6 if q % 2 == 0 else 2.0) * k)
			draw_colored_polygon(pts, Color("ffd93b")); pts.append(pts[0]); draw_polyline(pts, Color("3a2012"), 1.4, true)

func _curativo(c: Vector2, ang: float, k: float) -> void:
	for a in [ang, ang + 1.3]:
		var d := Vector2.from_angle(a)
		draw_line(c - d * 5.0 * k, c + d * 5.0 * k, Color("2a130a"), 4.2 * k); draw_line(c - d * 4.4 * k, c + d * 4.4 * k, Color("f4e2b8"), 3.0 * k)

func _desenha_bola(c: Vector2, r: float) -> void:
	if _bola: draw_texture_rect_region(_bola, Rect2(c - Vector2(r, r) * 1.06, Vector2(r, r) * 2.12), Rect2(posmod(int(_bt), 12) * 64, 0, 64, 64))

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
		var alvo := Vector2(g.position.x + gw * tx, g.position.y + gh * 0.16)
		draw_arc(alvo, lerpf(46.0, 14.0, f), 0, TAU, 28, Color(UiTheme.RED, 0.5 + 0.5 * f), 4.0, true)
		draw_line(alvo - Vector2(10, 0), alvo + Vector2(10, 0), Color(UiTheme.RED, 0.9), 2.0)
		draw_line(alvo - Vector2(0, 10), alvo + Vector2(0, 10), Color(UiTheme.RED, 0.9), 2.0)
	# rede balançando no gol tomado
	if _rede > 0.0 and _bsolta == 2:
		var rc := _alvo()
		for i in 5: draw_arc(rc, 12.0 + i * 11.0 + (1.0 - _rede) * 22.0, 0, TAU, 26, Color(1, 1, 1, 0.38 * _rede * (1.0 - i * 0.16)), 2.0, true)
	if _bsolta == 2: _desenha_bola(_bp, 12.0)      # na rede, atrás dele
	# Genivaldo de luvas (maior que o gol é exagero de propósito: a cara precisa aparecer)
	var k := gh / 121.0 * 1.22
	var rx := _real_x()
	var pe := Vector2(g.position.x + gw * rx, g.end.y + 12.0)
	var q := 0
	if _pose == 0: q = 1 + int(_tempo * 7.0) % 8
	elif _pose == 1: q = clampi(int(_pose_t * 11.0), 0, 6) if _pose_t < 0.9 else (7 + int(_tempo * 2.0) % 2)
	else: q = mini(int(_pose_t * 13.0), 8)
	var e := -1.0 if (_pose == 2 and _espelha) else 1.0
	var incl := (0.05 * sin(_tempo * 2.3) if _pose == 0 else 0.0) - 0.30 * flash * float(_pose == 1)
	draw_circle(pe + Vector2(0, 1), 30.0 * k, Color(0, 0, 0, 0.12))
	draw_set_transform(sh + pe, incl, Vector2(e, 1))
	if _gk: draw_texture_rect_region(_gk, Rect2(-96.0 * k, -140.0 * k, 192.0 * k, 144.0 * k), Rect2(q * 192, _pose * 144, 192, 144))
	_cara((Vector2(NARIZ[_pose][q]) - Vector2(96, 140)) * k, k, 1.0)
	draw_set_transform(sh, 0.0, Vector2.ONE)
	_cab = pe + (Vector2(NARIZ[_pose][q]) - Vector2(96, 140)) * Vector2(e, 1) * k
	# a bola: parada na marca, depois vem girando e diminuindo até o gol
	var b0 := Vector2(g.get_center().x, H * 0.84)
	if fase == "espera" and _bsolta == 0: _somb(b0, 19.0); _desenha_bola(b0, 19.0)
	elif fase == "mira":
		var f2 := clampf(t / dur, 0.0, 1.0)
		var bp := b0.lerp(_alvo(), f2 * f2 * 0.35 + f2 * 0.65)
		_somb(Vector2(bp.x, lerpf(b0.y, g.end.y + 6.0, f2)), lerpf(19.0, 11.0, f2))
		bp.y -= sin(f2 * PI) * 34.0
		_desenha_bola(bp, lerpf(19.0, 12.0, f2))
	elif _bsolta == 1: _somb(Vector2(_bp.x, g.end.y + 50.0), 12.0); _desenha_bola(_bp, 14.0)
	if flash > 0.0:
		var c := Vector2(g.position.x + gw * tx, g.position.y + gh * 0.16)
		for i in 8:
			var a2 := TAU * i / 8.0
			draw_line(c + Vector2.from_angle(a2) * 20.0, c + Vector2.from_angle(a2) * (20.0 + 46.0 * flash), Color(UiTheme.YELLOW, flash), 5.0)
		MgUi.estouro(self, c + Vector2(0, -gh * 0.16), "POW!", 38, Color("ff5a3c"), (1.0 - flash) * 0.4, 0.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	MgUi.combo(self, Vector2(W * 0.14, H * 0.5), seq, seq_t)
	MgUi.faixa(self, 0, 46, W)
	_text("GENIVALDO NO GOL  •  defenda com a cara (as luvas são só enfeite)", Vector2(W / 2, 20), 16, UiTheme.YELLOW)
	var px := W / 2 - total * 13.0
	for i in total:
		var c2 := Color(1, 1, 1, 0.25)
		if i < placar.size(): c2 = UiTheme.GREEN if placar[i] else UiTheme.RED
		draw_circle(Vector2(px + i * 26 + 13, 36), 7, c2)
	MgUi.faixa(self, H - 42, 42, W, 0.6)
	_text(msg, Vector2(W / 2, H - 18), 15, msg_col)
	if fala_t < 3.4: MgUi.balao(self, _cab + Vector2(10, -34), fala, 220.0, 15, 0, clampf(fala_t / 0.16, 0.0, 1.0))
	elif zoa != "" and fase != "mira": MgUi.balao(self, Vector2(W * 0.84, H * 0.52), zoa, 200.0, 14)

var _cab := Vector2(400, 150)
func _somb(c: Vector2, r: float) -> void:
	draw_set_transform(c + Vector2(0, r), 0.0, Vector2(1, 0.32)); draw_circle(Vector2.ZERO, r, Color(0, 0, 0, 0.35)); draw_set_transform(Vector2.ZERO)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
