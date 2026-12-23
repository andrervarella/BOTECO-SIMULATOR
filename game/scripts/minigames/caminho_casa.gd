extends Control
## Achar o caminho de casa: o Genivaldo (paranaense, cozido de cachaça) volta pela SARJETA.
## Física de bêbado: ele balança no ritmo do passo, embala pra um lado sem avisar, soluça e dá
## um tranco, e demora a reagir quando você escora (botões esquerda/direita). Corrigir demais faz
## ele embalar pro outro lado. Na rua passam carros: se ele estiver no asfalto, leva o susto e cai.
## Na calçada tem lixo, cone, bueiro e um pinscher folgado. Três tombos e ele dorme na rua.
## Falas: gíria de boteco e do Paraná (piá, cozido, pila, goró, "quedêle", "eta piá véio").

signal finished(result: Dictionary)

const DIST := 110.0          # metros até o portão
const SPEED := 3.7           # metros por segundo andando
const SARJETA := 244.0       # x da sarjeta na imagem (384x688)
const FAIXA := 40.0          # 1,0 do jogo = 40 px da imagem
const RUA_X := 1.05          # a partir daqui é asfalto
const FAIXA_CARRO := 1.9     # centro da faixa dos carros (x do jogo)
const MURO_X := -2.3         # depois disso é o muro das casas

const FALAS_ANDANDO := ["Escora eu, piá!", "Eta, piá véio, essa rua tá torta!", "Quedêle minha casa? Tava aqui ontem...",
	"Mais um goró e eu vou embora, juro!", "Tô de boa... só tô meio cozido.", "Me dá dois pila que eu pego o ligeirinho!",
	"~ Ô Nega, abre o portão, que o teu véio chegou ~", "Se eu chegar assim em casa a patroa me mata, piá."]
const FALAS_LEVANTA := ["Tô bem! Foi o chão que me empurrou!", "Puta la merda... quem botou isso aí?", "Levantei! Ninguém viu. Viu?",
	"Ô Osvaldo, segura eu, que eu tô sem freio!", "Calma que eu tô só descansando a vista."]

var helper := "osvaldo"
var lives := 3
var x := 0.0
var vx := 0.0
var dist := 0.0
var obs := []                # {d, x, kind, vx (pinscher anda)}
var cars := []               # {y (m relativos ao Genivaldo), vy, tex, lane}
var msg := "Leve o Genivaldo pela SARJETA. Toque nos botões pra escorar!"
var msg_col := Color.WHITE
var line := "Quedêle minha casa, piá? Tô cozido..."
var _font: Font
var _tex: Texture2D
var _bg: Texture2D
var _drunk: Texture2D
var _obj := {}
var _car_tex := []
var _t := 0.0
var _phase := 0.0
var _wander := [0.0, 0.0, 0.0]
var _stun := 0.0
var _down := 0.0
var _hic := 4.0
var _hic_warn := 0.0
var _queue := []
var _flash := [0.0, 0.0]
var _dupla := 0.0
var _next_car := 2.5
var _na_linha := 0.0
var _done := false
var autoplay := false
var _honk := 0.0
var _line_t := 3.0

func _init(p_helper := "osvaldo") -> void:
	helper = p_helper

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_tex = load("res://assets/chars/genivaldo.png")
	_bg = load("res://assets/ui/minigames/rua_noite.png")
	_drunk = load("res://assets/ui/minigames/genivaldo_bebado.png")    # andar de bêbado (PixelLab, 8 quadros)
	for k in ["bueiro", "lixo", "cone", "pinscher"]:
		_obj[k] = load("res://assets/ui/minigames/rua_%s.png" % k)
	for k in ["carro1", "carro2", "carro3"]:
		var p := "res://assets/ui/minigames/rua_%s.png" % k
		if ResourceLoader.exists(p): _car_tex.append(load(p))
	for i in 3: _wander[i] = randf() * TAU
	var kinds := ["bueiro", "lixo", "cone", "pinscher", "bueiro", "cone", "lixo"]
	var d := 12.0
	while d < DIST - 8:
		var kind: String = kinds[randi() % kinds.size()]
		var ox := randf_range(-0.8, 0.7)
		if kind == "lixo": ox = randf_range(-1.6, -0.6)
		var pv := 0.0
		if kind == "pinscher": pv = randf_range(0.5, 0.9) * (1.0 if randf() < 0.5 else -1.0)
		obs.append({"d": d, "x": ox, "kind": kind, "vx": pv})
		d += randf_range(8.0, 12.0)

func _bebado() -> float:
	return 0.75 + 0.75 * clampf(dist / DIST, 0.0, 1.0)     # vai ficando mais bêbado no caminho

func _process(delta: float) -> void:
	if _done:
		queue_redraw(); return
	_t += delta
	_flash[0] = maxf(0.0, _flash[0] - delta * 4); _flash[1] = maxf(0.0, _flash[1] - delta * 4)
	_dupla = maxf(0.0, _dupla - delta)
	_honk = maxf(0.0, _honk - delta)
	var b := _bebado()
	if _down > 0.0:
		_down -= delta
		if _down <= 0.0:
			line = FALAS_LEVANTA[randi() % FALAS_LEVANTA.size()]
		_move_cars(delta)
		queue_redraw(); return
	_line_t -= delta
	if _line_t <= 0.0:
		_line_t = randf_range(4.0, 7.0)
		line = FALAS_ANDANDO[randi() % FALAS_ANDANDO.size()]
	# escoradas chegam com atraso: o corpo do bêbado demora pra obedecer
	for q in _queue:
		q["t"] = float(q["t"]) - delta
		if float(q["t"]) <= 0.0:
			vx += float(q["dir"]) * 1.05
	_queue = _queue.filter(func(q): return float(q["t"]) > 0.0)
	# passo: embala pra um lado a cada passada
	var prev := _phase
	_phase += delta * 2.2 * PI
	if int(prev / PI) != int(_phase / PI):
		vx += (0.22 * b) * (1.0 if int(_phase / PI) % 2 == 0 else -1.0)
	# deriva lenta (vontade própria): soma de senos com fases sorteadas
	var w: float = sin(_t * 0.7 + _wander[0]) * 0.6 + sin(_t * 1.3 + _wander[1]) * 0.3 + sin(_t * 2.9 + _wander[2]) * 0.15
	vx += w * b * 0.9 * delta
	# soluço: avisa e dá o tranco
	_hic -= delta
	if _hic <= 0.6 and _hic_warn <= 0.0 and _hic > 0.0:
		_hic_warn = 0.6
		line = "HIC!"
	if _hic_warn > 0.0:
		_hic_warn -= delta
		if _hic_warn <= 0.0:
			vx += (1.0 if randf() < 0.5 else -1.0) * (0.9 + 0.5 * b)
			_hic = randf_range(3.5, 6.5) / b
			if randf() < 0.3 and dist > DIST * 0.35:
				_dupla = 3.5
				msg = "VISÃO DUPLA! Agora tem duas sarjetas, piá."; msg_col = UiTheme.YELLOW
	vx *= pow(0.55, delta)       # pouco amortecimento: ele embala
	x += vx * delta
	if autoplay: _auto()
	if absf(x) < 0.45: _na_linha += delta
	if _stun <= 0.0:
		dist += SPEED * delta * (0.85 + 0.15 * cos(_phase * 2.0))
	_stun = maxf(0.0, _stun - delta)
	if x < MURO_X:
		_tombo("Abraçou o portão do vizinho e chamou de 'meu amor'. O cachorro do vizinho acordou o quarteirão.")
		x = MURO_X + 0.6; vx = 0.6
	if x > 2.9:
		_tombo("Atravessou a rua inteira e foi cumprimentar o poste do outro lado.")
		x = 0.4; vx = 0.0
	for o in obs:
		if o["kind"] == "pinscher" and absf(float(o["d"]) - dist) < 9.0:
			o["x"] = float(o["x"]) + float(o["vx"]) * delta
			if float(o["x"]) > 0.9: o["vx"] = -absf(float(o["vx"]))
			if float(o["x"]) < -1.8: o["vx"] = absf(float(o["vx"]))
		if o.get("hit", false): continue
		if absf(float(o["d"]) - dist) < 1.0 and absf(float(o["x"]) - x) < 0.42:
			o["hit"] = true
			var t: String = {"bueiro": "Enfiou o pé no bueiro sem tampa! Perdeu o chinelo e a dignidade.",
				"lixo": "Caiu em cima do lixo. Chamou o saco de Neide e pediu em casamento.",
				"cone": "Brigou com o cone. O cone venceu por pontos.",
				"pinscher": "O pinscher mordeu a barra da calça. Saiu com a calça e sem a barra."}.get(o["kind"], "Tombo!")
			_tombo(t)
	_move_cars(delta)
	if dist >= DIST or lives <= 0:
		_finish()
	queue_redraw()

func _move_cars(delta: float) -> void:
	_next_car -= delta
	if _next_car <= 0.0:
		_next_car = randf_range(1.8, 3.4) / (0.7 + 0.4 * clampf(dist / DIST, 0, 1))
		var tx: Texture2D = _car_tex[randi() % _car_tex.size()] if _car_tex.size() > 0 else null
		cars.append({"y": 18.0, "vy": -randf_range(11.0, 15.0), "tex": tx, "lane": FAIXA_CARRO + randf_range(-0.2, 0.2), "hit": false})
	for c in cars:
		c["y"] = float(c["y"]) + float(c["vy"]) * delta
		if not c["hit"] and float(c["y"]) < 6.0 and float(c["y"]) > 0.0 and x > RUA_X and _honk <= 0.0 and _down <= 0.0:
			_honk = 1.2
			Sfx.play("meme_apito", -8)
			msg = "CARRO! Tira ele do asfalto!"; msg_col = UiTheme.RED
		if not c["hit"] and absf(float(c["y"])) < 1.2 and x > RUA_X and _down <= 0.0:
			c["hit"] = true
			c["vy"] = float(c["vy"]) * 0.25          # freiou em cima
			_tombo(["O motorista freou, buzinou e gritou: 'Sai da rua, pinguço!'. O Genivaldo sentou de susto.",
				"Cantada de pneu! O Genivaldo sentou no asfalto e pediu carona pro motorista.",
				"O carro parou a um palmo. 'Vai dormir, cachaceiro!' 'Tô indo, piá, tô indo...'"][randi() % 3])
	cars = cars.filter(func(c): return float(c["y"]) > -14.0)

func _tombo(t: String) -> void:
	lives -= 1
	_down = 1.3
	_stun = 0.4
	vx = 0.0
	msg = t; msg_col = UiTheme.RED
	line = "Ai... zzz..."
	Sfx.play("tombo", -6)

func _nudge(dir: int) -> void:
	if _done or _down > 0.0: return
	_flash[0 if dir < 0 else 1] = 1.0
	_queue.append({"t": 0.12, "dir": dir})

func _auto() -> void:
	var alvo := 0.0
	for o in obs:
		var ahead: float = float(o["d"]) - dist
		if ahead > 0 and ahead < 7 and absf(float(o["x"]) - x) < 0.6:
			alvo = float(o["x"]) - 0.9 if float(o["x"]) > -0.6 else float(o["x"]) + 0.9
	var pred := x + vx * 0.6
	if randf() < 0.12:
		if pred < alvo - 0.25: _nudge(1)
		elif pred > alvo + 0.25: _nudge(-1)

func _gui_input(e: InputEvent) -> void:
	var pos := Vector2(-1, -1)
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: pos = e.position
	elif e is InputEventScreenTouch and e.pressed: pos = e.position
	if pos.x < 0: return
	_nudge(-1 if pos.x < size.x / 2 else 1)
	accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_left"):
		_nudge(-1); get_viewport().set_input_as_handled()
	elif e.is_action_pressed("ui_right"):
		_nudge(1); get_viewport().set_input_as_handled()

func _finish() -> void:
	_done = true
	var win := lives > 0
	var pct := int(100.0 * _na_linha / maxf(1.0, _t))
	msg = ("Chegou! Dormiu no capacho. %d%% do caminho na sarjeta." % pct) if win else "Dormiu na calçada abraçado num cone."
	msg_col = UiTheme.YELLOW if win else UiTheme.RED
	line = "Brigado, piá... amanhã eu pago tudo. Juro pela minha mãe." if win else "Zzzz... saideira... zzzz"
	Sfx.play("vitoria" if win else "meme_trombone", -6)
	await get_tree().create_timer(1.8).timeout
	finished.emit({"win": win, "lives": lives, "dist": dist, "linha": pct})

# ------------------------------------------------------------------ DESENHO
func _draw() -> void:
	var W := size.x; var H := size.y
	var k := clampf(W / 384.0, 1.0, 2.0)
	var vh := H / k
	var prog := clampf(dist / DIST, 0.0, 1.0)
	var top := (688.0 - vh) * (1.0 - prog)
	var ox := (W - 384.0 * k) / 2.0
	draw_rect(Rect2(0, 0, W, H), Color("0e0d14"))
	if _bg:
		draw_texture_rect_region(_bg, Rect2(ox, 0, 384 * k, H), Rect2(0, top, 384, vh))
		if _dupla > 0.0:
			var sh := 18.0 * sin(_t * 3.0)
			draw_texture_rect_region(_bg, Rect2(ox + sh, 6, 384 * k, H), Rect2(0, top, 384, vh), Color(1, 1, 1, 0.35))
	var gy := 0.72 * H
	var m2px := (688.0 - vh) / DIST * k
	draw_rect(Rect2(ox + (SARJETA - 14) * k, 0, 28 * k, H), Color(0.5, 1.0, 0.4, 0.06 + 0.04 * sin(_t * 4.0)))
	for o in obs:
		var sy := gy - (float(o["d"]) - dist) * m2px
		if sy < -60 or sy > H + 60: continue
		var sx := ox + (SARJETA + float(o["x"]) * FAIXA) * k
		var tx: Texture2D = _obj.get(o["kind"])
		if tx:
			var sz := Vector2(tx.get_width(), tx.get_height()) * 0.5 * k
			var r := Rect2(Vector2(sx, sy) - Vector2(sz.x / 2, sz.y * 0.75), sz)
			if o["kind"] == "pinscher" and float(o["vx"]) > 0:
				r = Rect2(r.position + Vector2(r.size.x, 0), Vector2(-r.size.x, r.size.y))
			draw_texture_rect(tx, r, false, Color(1, 1, 1, 0.5) if o.get("hit", false) else Color.WHITE)
			if o["kind"] == "pinscher" and absf(float(o["d"]) - dist) < 9.0 and int(_t * 4) % 2 == 0:
				_text("AU! AU!", Vector2(sx, sy - sz.y), 11, UiTheme.CREAM)
	for c in cars:
		var sy := gy - float(c["y"]) * m2px
		var sx := ox + (SARJETA + float(c["lane"]) * FAIXA) * k
		var tx: Texture2D = c["tex"]
		var cw := 50.0 * k; var ch := 88.0 * k
		var beam := PackedVector2Array([Vector2(sx - cw * 0.35, sy + ch * 0.45), Vector2(sx + cw * 0.35, sy + ch * 0.45), Vector2(sx + cw * 0.9, sy + ch * 1.6), Vector2(sx - cw * 0.9, sy + ch * 1.6)])
		draw_colored_polygon(beam, Color(1.0, 0.95, 0.6, 0.18))
		if tx:
			draw_texture_rect(tx, Rect2(sx - cw / 2, sy - ch / 2, cw, ch), false)
		else:
			draw_rect(Rect2(sx - cw / 2, sy - ch / 2, cw, ch), Color("b8a27a"))
		if sy < 0 and sy > -H * 1.5:
			draw_circle(Vector2(sx - 12, 58), 6, Color(1, 0.95, 0.6, 0.9))
			draw_circle(Vector2(sx + 12, 58), 6, Color(1, 0.95, 0.6, 0.9))
	var gx := ox + (SARJETA + x * FAIXA) * k
	var sc := 0.75 * k
	if _tex:
		if _down > 0.0:
			draw_set_transform(Vector2(gx, gy), PI / 2 * (1.0 if x >= 0 else -1.0), Vector2.ONE)
			draw_texture_rect_region(_tex, Rect2(-32 * sc, -60 * sc, 64 * sc, 64 * sc), Rect2(0, 2 * 64, 64, 64))
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
			for i in 3:
				var a := _t * 5.0 + i * TAU / 3.0
				draw_circle(Vector2(gx, gy - 16 * k) + Vector2(cos(a), sin(a) * 0.4) * 22, 4, UiTheme.YELLOW)
		else:
			var bob := absf(sin(_phase)) * 3.0
			var lean := clampf(vx * 0.22, -0.45, 0.45) + 0.05 * sin(_phase)
			draw_set_transform(Vector2(gx, gy - bob), lean, Vector2.ONE)
			if _drunk:
				var fr8 := int(_phase / (PI / 4.0)) % 8
				draw_texture_rect_region(_drunk, Rect2(-32 * sc, -62 * sc, 64 * sc, 64 * sc), Rect2(fr8 * 128, 0, 128, 128))
			else:
				var fr := int(_phase / (PI / 2.0)) % 4 + 1
				draw_texture_rect_region(_tex, Rect2(-32 * sc, -60 * sc, 64 * sc, 64 * sc), Rect2(fr * 64, 2 * 64, 64, 64))
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if _hic_warn > 0.0:
			_text("HIC!", Vector2(gx + 26, gy - 54 * sc), 18, UiTheme.YELLOW)
	_text("CALÇADA", Vector2(ox + (SARJETA - 70) * k, H - 92), 11, Color(UiTheme.CREAM, 0.55))
	_text("SARJETA", Vector2(ox + SARJETA * k, H - 92), 12, Color(0.6, 1.0, 0.5, 0.9))
	_text("RUA", Vector2(ox + (SARJETA + 70) * k, H - 92), 11, Color(UiTheme.RED, 0.75))
	draw_rect(Rect2(0, 0, W, 52), Color(0, 0, 0, 0.55))
	_text("ACHAR O CAMINHO DE CASA PELA SARJETA", Vector2(W / 2, 22), 17, UiTheme.YELLOW)
	var pw := minf(300.0, W - 200)
	draw_rect(Rect2(W / 2 - pw / 2, 32, pw, 10), Color("3a302a"))
	draw_rect(Rect2(W / 2 - pw / 2, 32, pw * prog, 10), UiTheme.GREEN)
	draw_rect(Rect2(W / 2 - pw / 2, 32, pw, 10), UiTheme.CREAM, false, 1.0)
	for i in 3:
		draw_circle(Vector2(W - 24 - i * 22, 26), 8, UiTheme.RED if i < lives else Color("444"))
	_text(msg, Vector2(W / 2, 74), 14, msg_col)
	_text("Genivaldo: \"%s\"" % line, Vector2(W / 2, H - 14), 13, Color("ffd9a0"))
	var pulse := fposmod(_t * 1.2, 1.0)
	MgUi.cap(self, Vector2(62, H - 80), 36, Color("2f78a8"), _flash[0], pulse, "left", "ESCORA")
	MgUi.cap(self, Vector2(W - 62, H - 80), 36, Color("2f78a8"), _flash[1], pulse, "right", "ESCORA")

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
