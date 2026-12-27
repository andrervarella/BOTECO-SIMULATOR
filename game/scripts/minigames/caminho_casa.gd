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
const FAIXA_CARRO := 2.8     # centro da faixa dos carros (x do jogo)
const MURO_X := -2.3         # depois disso é o muro das casas

## falas do Genivaldo e da piazada: texto do balão = gravação (chave)
const FALAS_ANDANDO := [["Escora eu, piá!", "cm01"], ["Eta, piá véio, essa rua tá torta!", "cm02"], ["Tô de boa, daí... só tô meio cozido.", "cm03"],
	["Me dá dois pila que eu pego o ligeirinho!", "cm04"], ["Se eu chegar assim em casa, a patroa me mata, piá.", "cm05"]]
const FALAS_LEVANTA := [["Tô bem! Foi o chão que me empurrou!", "cm06"], ["Levantei! Ninguém viu. Viu?", "cm07"], ["Calma, que eu tô só descansando a vista.", "cm08"]]
const FALA_INICIO := ["Quedêle minha casa, piá? Tava aqui ontem...", "cm00"]
const FALA_BOLADA := ["Ô, piazada do capeta! Eu conheço o pai de vocês!", "cm09"]
const FALA_DESVIOU := ["Errou! Eu desviei sem querer, daí.", "cm10"]
const FALA_CHEGOU := ["Brigado, piá... amanhã eu pago tudo.", "cm11"]
## A molecada (os trigêmeos do Tonhão) espera na calçada em três pontos e chuta a bola no bêbado.
const TURMA_D := [20.0, 48.0, 77.0]
const TURMA_CHUTES := [1, 2, 2]
const K_PEDE := ["Ô tio! Pega essa!", "cg1"]
const K_ZOA := ["Ó o bêbo! Ó o bêbo!", "cg2"]
const K_OLE := ["Olé, tio! Quase!", "cg3"]
const K_ACERTOU := ["Bolada no tio! Valeu dois!", "cg4"]
const CARRO_MEIO := 15.5     # metade do comprimento do carro, em metros do jogo
const CARRO_BATE := 1.7      # daqui pra direita o carro encosta nele (antes disso só buzina)

var helper := "osvaldo"
var lives := 3
var x := 0.0
var vx := 0.0
var dist := 0.0
var obs := []                # {d, x, kind, vx (pinscher anda)}
var cars := []               # {y (m relativos ao Genivaldo), vy, tex, lane}
var msg := "Leve o Genivaldo pela SARJETA. Toque nos botões pra escorar!"
var msg_col := Color.WHITE
var line := ""
var line_t := 99.0
var turmas := []             # {d, x, chutes, est: espera|arma|livre, t, humor}
var bolas := []              # {d, x, vd, vx, t, viva}
var kfala := ""
var kfala_t := 99.0
var kfala_i := 0
var boladas := 0
var desvios := 0
var _est := []
var _voz_ate := 0.0
var _prox_voz := []          # fala que espera a outra terminar
var _piazada: Texture2D
var _bola: Texture2D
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
var _cai_esq := false
var autoplay := false
var _honk := 0.0
var _line_t := 5.0
var _ifala := randi() % 5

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
	# perto da molecada a calçada fica livre: ali o problema é a bola
	for i in TURMA_D.size(): turmas.append({"d": TURMA_D[i], "x": -1.55, "chutes": TURMA_CHUTES[i], "est": "espera", "t": 0.0, "humor": ""})
	obs = obs.filter(func(o: Dictionary) -> bool: return not TURMA_D.any(func(k: float) -> bool: return float(o["d"]) > k - 14.0 and float(o["d"]) < k + 2.5))
	_piazada = load("res://assets/ui/minigames/rua_piazada.png"); _bola = load("res://assets/ui/minigames/bola_gira.png")
	_diz.call_deferred(FALA_INICIO)

## Uma voz por vez: quem chega depois espera (ou desiste, se já passou a hora).
func _diz(f: Array, quem := "genivaldo", turma := 0) -> void:
	if _t < _voz_ate - 0.05:
		if _prox_voz.is_empty() or quem != "genivaldo": _prox_voz = [f, quem, turma, _t + 2.6]
		return
	var cam := "res://assets/audio/vox/%s/%s.ogg" % [quem, f[1]]
	var dur := 1.8
	if ResourceLoader.exists(cam): dur = (load(cam) as AudioStream).get_length()
	_voz_ate = _t + dur + 0.1
	if quem == "genivaldo": line = f[0]; line_t = -dur - 0.4
	else: line_t = 99.0; kfala = f[0]; kfala_t = -dur - 0.4; kfala_i = turma
	if not autoplay or GS.demo: Sfx.say(quem, f[1])

func _estoura(txt: String, fs: int, cor: Color) -> void: _est.append({"txt": txt, "fs": fs, "cor": cor, "t": 0.0})
func onde_onomato() -> Vector2: return Vector2(-1, -1)

func _turma(delta: float) -> void:
	for i in turmas.size():
		var g: Dictionary = turmas[i]
		g["t"] = float(g["t"]) + delta
		var falta := float(g["d"]) - dist
		if g["est"] == "espera" and falta < 17.0:
			g["est"] = "livre"; g["t"] = 0.0; _diz(K_ZOA, "trigemeos", i)
		elif g["est"] == "livre" and int(g["chutes"]) > 0 and _down <= 0.0 and falta < (13.0 if int(g["chutes"]) == TURMA_CHUTES[i] else 7.5) and falta > 3.0 and not bolas.any(func(b: Dictionary) -> bool: return b["viva"]):
			g["est"] = "arma"; g["t"] = 0.0; g["chutes"] = int(g["chutes"]) - 1
			_diz(K_PEDE, "trigemeos", i); msg = "Lá vem bola! DESVIA!"; msg_col = UiTheme.YELLOW
		elif g["est"] == "arma" and float(g["t"]) >= 0.72:
			g["est"] = "livre"; g["t"] = 0.0
			# mira onde ele está agora: quem se mexe escapa
			var T := 1.15 - 0.1 * i
			var bx := float(g["x"]) + 0.35
			bolas.append({"d": float(g["d"]), "x": bx, "vx": (x - bx) / T, "vd": (dist + SPEED * T * 0.92 - float(g["d"])) / T, "t": 0.0, "viva": true, "g": i, "T": T})
			Sfx.play("chute_gol", -5)
	for b: Dictionary in bolas:
		b["t"] = float(b["t"]) + delta; b["x"] = float(b["x"]) + float(b["vx"]) * delta; b["d"] = float(b["d"]) + float(b["vd"]) * delta
		if not b["viva"]: continue
		if absf(float(b["d"]) - dist) < 1.1 and absf(float(b["x"]) - x) < 0.40 and _down <= 0.0:
			b["viva"] = false; boladas += 1; b["vx"] = -float(b["vx"]) * 0.7; b["vd"] = 5.0
			vx += 1.5 * signf(-float(b["vx"])); _stun = 0.7
			turmas[b["g"]]["humor"] = "ri"
			_estoura("BOLADA!", 34, Color("ff7a2a")); Sfx.play("meme_bonk", -2); Input.vibrate_handheld(50)
			_diz(K_ACERTOU, "trigemeos", b["g"]); _prox_voz = [FALA_BOLADA, "genivaldo", 0, _t + 5.0]
			msg = "Bolada na cabeça! Segura ele pra não ir pro asfalto!"; msg_col = UiTheme.RED
		elif float(b["t"]) > float(b["T"]) + 0.28:
			b["viva"] = false
			if _down > 0.0: continue
			desvios += 1; turmas[b["g"]]["humor"] = "pula"
			_estoura("OLÉ!", 32, Color("2fb457")); Sfx.play("combo", -6)
			_diz(K_OLE, "trigemeos", b["g"])
			if desvios % 2 == 1: _prox_voz = [FALA_DESVIOU, "genivaldo", 0, _t + 5.0]
			msg = "Desviou! Nem ele sabe como."; msg_col = UiTheme.GREEN
	bolas = bolas.filter(func(b: Dictionary) -> bool: return float(b["t"]) < 3.0)

func _bebado() -> float:
	return 0.75 + 0.75 * clampf(dist / DIST, 0.0, 1.0)     # vai ficando mais bêbado no caminho

func _process(delta: float) -> void:
	if _done:
		queue_redraw(); return
	_t += delta; line_t += delta; kfala_t += delta
	for e: Dictionary in _est: e["t"] = float(e["t"]) + delta
	_est = _est.filter(func(e: Dictionary) -> bool: return float(e["t"]) < 1.0)
	if not _prox_voz.is_empty() and _t >= _voz_ate:
		var pv := _prox_voz; _prox_voz = []
		if _t <= float(pv[3]): _diz(pv[0], pv[1], pv[2])
	_turma(delta)
	_flash[0] = maxf(0.0, _flash[0] - delta * 4); _flash[1] = maxf(0.0, _flash[1] - delta * 4)
	_dupla = maxf(0.0, _dupla - delta)
	_honk = maxf(0.0, _honk - delta)
	var b := _bebado()
	if _down > 0.0:
		_down -= delta
		if _down <= 0.0:
			_cai_esq = false
			_diz(FALAS_LEVANTA[randi() % FALAS_LEVANTA.size()])
		_move_cars(delta)
		queue_redraw(); return
	_line_t -= delta
	if _line_t <= 0.0:
		_line_t = randf_range(6.0, 9.0)
		if not turmas.any(func(g: Dictionary) -> bool: return absf(float(g["d"]) - dist) < 17.0): _diz(FALAS_ANDANDO[_ifala % FALAS_ANDANDO.size()]); _ifala += 1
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
	if dist > DIST * 0.945 and x > 0.1 and _down <= 0.0:      # o carro parado na porta de casa
		x = 0.1; vx = -absf(vx) * 0.5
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
	if _next_car <= 0.0 and cars.any(func(c: Dictionary) -> bool: return float(c["y"]) > -14.0): _next_car = 0.2      # um carro de cada vez: não passa por dentro do outro
	if _next_car <= 0.0:
		_next_car = randf_range(3.2, 5.2) / (0.7 + 0.4 * clampf(dist / DIST, 0, 1))
		var tx: Texture2D = _car_tex[randi() % _car_tex.size()] if _car_tex.size() > 0 else null
		cars.append({"y": 46.0, "vy": -randf_range(22.0, 27.0), "tex": tx, "lane": FAIXA_CARRO + randf_range(-0.08, 0.08), "hit": false})
	for c in cars:
		if c.get("parou", false) and _down <= 0.0: c["parou"] = false; c["vy"] = -24.0
		c["y"] = float(c["y"]) + float(c["vy"]) * delta
		if not c["hit"] and float(c["y"]) < 42.0 and float(c["y"]) > 0.0 and x > RUA_X and _honk <= 0.0 and _down <= 0.0:
			_honk = 1.2
			Sfx.play("meme_apito", -8)
			msg = "CARRO! Tira ele do asfalto!"; msg_col = UiTheme.RED
		if not c["hit"] and absf(float(c["y"])) < CARRO_MEIO and x > CARRO_BATE and _down <= 0.0:
			c["hit"] = true
			c["vy"] = 0.0; c["parou"] = true; _cai_esq = true; x = 1.2          # freou em cima; ele senta pro lado da sarjeta
			_tombo(["O motorista freou, buzinou e gritou: 'Sai da rua, pinguço!'. O Genivaldo sentou de susto.",
				"Cantada de pneu! O Genivaldo sentou no asfalto e pediu carona pro motorista.",
				"O carro parou a um palmo. 'Vai dormir, cachaceiro!' 'Tô indo, piá, tô indo...'"][randi() % 3])
	cars = cars.filter(func(c): return float(c["y"]) > -26.0)

func _tombo(t: String) -> void:
	lives -= 1
	_down = 1.3
	_stun = 0.4
	vx = 0.0
	msg = t; msg_col = UiTheme.RED
	Sfx.play("tombo", -6)

func _nudge(dir: int, forca := 1.0) -> void:
	if _done or _down > 0.0: return
	_flash[0 if dir < 0 else 1] = 1.0
	_queue.append({"t": 0.12, "dir": dir * forca})

func _auto() -> void:
	var alvo := 0.0
	for b: Dictionary in bolas:
		if b["viva"]: alvo = x + (0.9 if x < 0.2 else -0.9)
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
	if pos.x < 0: return
	_nudge(-1 if pos.x < size.x / 2 else 1, 1.7)      # antes o toque chegava em dobro no celular; a força que ele aprovou fica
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
	_prox_voz = []; _voz_ate = 0.0; _est.clear(); line_t = 99.0; kfala_t = 99.0
	if win: _diz(FALA_CHEGOU)
	Sfx.play("vitoria" if win else "meme_trombone", -6)
	await get_tree().create_timer(2.8).timeout
	finished.emit({"win": win, "lives": lives, "dist": dist, "linha": pct, "boladas": boladas, "desvios": desvios})

# ------------------------------------------------------------------ DESENHO
func _draw() -> void:
	var W := size.x; var H := size.y
	var k := clampf(W / 384.0, 1.0, 2.6)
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
	for i in turmas.size(): _des_turma(turmas[i], ox, gy, m2px, k, H)
	for c in cars:
		var sy := gy - float(c["y"]) * m2px
		var sx := ox + (SARJETA + float(c["lane"]) * FAIXA) * k
		var tx: Texture2D = c["tex"]
		var cw := 100.0 * k; var ch := 160.0 * k      # mesmo tamanho do carro parado no cenário
		var beam := PackedVector2Array([Vector2(sx - cw * 0.38, sy + ch * 0.38), Vector2(sx + cw * 0.28, sy + ch * 0.42), Vector2(sx + cw * 0.5, sy + ch * 0.95), Vector2(sx - cw * 0.66, sy + ch * 0.95)])
		draw_colored_polygon(beam, Color(1.0, 0.95, 0.6, 0.18))
		if tx:
			draw_texture_rect(tx, Rect2(sx - cw / 2, sy - ch / 2, cw, ch), false)
		else:
			draw_rect(Rect2(sx - cw / 2, sy - ch / 2, cw, ch), Color("b8a27a"))
		if sy < -ch * 0.4 and sy > -H * 1.5:      # farol chegando lá em cima
			for l in 2: draw_circle(Vector2(sx - 40 + l * 52, 62), 8, Color(1, 0.95, 0.6, 0.55 + 0.35 * sin(_t * 14.0)))
	var gx := ox + (SARJETA + x * FAIXA) * k
	var sc := 0.75 * k
	if _tex:
		if _down > 0.0:
			draw_set_transform(Vector2(gx, gy), PI / 2 * (1.0 if x >= 0 and not _cai_esq else -1.0), Vector2.ONE)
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
	for b: Dictionary in bolas: _des_bola(b, ox, gy, m2px, k)
	for e: Dictionary in _est: MgUi.estouro(self, Vector2(gx, gy - 66 * sc - 10), e["txt"], e["fs"], e["cor"], e["t"], 0.95)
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
	var mw := _font.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	draw_rect(Rect2(W / 2 - mw / 2 - 10, 57, mw + 20, 24), Color(0.05, 0.03, 0.05, 0.72))
	_text(msg, Vector2(W / 2, 74), 14, msg_col)
	if line_t < 0.0: MgUi.balao(self, Vector2(gx, gy - 58 * sc), line, 230.0, 15)
	if kfala_t < 0.0:
		var g: Dictionary = turmas[kfala_i]
		var kp := Vector2(ox + (SARJETA + float(g["x"]) * FAIXA) * k, gy - (float(g["d"]) - dist) * m2px)
		if kp.y > 60.0 and kp.y < H + 40.0: MgUi.balao(self, Vector2(kp.x - 10 * k, maxf(kp.y - 44 * k, 150.0)), kfala, 220.0, 15, 0, 1.0, Color("2f78a8"))
	var pulse := fposmod(_t * 1.2, 1.0)
	MgUi.cap(self, Vector2(62, H - 80), 36, Color("2f78a8"), _flash[0], pulse, "left", "ESCORA")
	MgUi.cap(self, Vector2(W - 62, H - 80), 36, Color("2f78a8"), _flash[1], pulse, "right", "ESCORA")

## Os três na calçada: o de amarelo chuta, o de vermelho aponta e ri, o de verde pula.
func _des_turma(g: Dictionary, ox: float, gy: float, m2px: float, k: float, H: float) -> void:
	if _piazada == null: return
	for i in 3:
		var of: Vector2 = [Vector2(0.0, 0.0), Vector2(-0.62, 2.2), Vector2(-0.2, 4.6)][i]
		var p := Vector2(ox + (SARJETA + (float(g["x"]) + of.x) * FAIXA) * k, gy - (float(g["d"]) + of.y - dist) * m2px)
		if p.y < -20.0 or p.y > H + 80.0: continue
		var q := 0
		if i == 0:
			if g["est"] == "arma": q = clampi(int(float(g["t"]) / 0.72 * 7.0), 0, 6)
			elif float(g["t"]) < 0.45 and int(g["chutes"]) < 2 and not bolas.is_empty(): q = 7 + int(float(g["t"]) * 8.0) % 2
			else: q = int(_t * 3.0) % 3
		elif i == 1: q = 3 + int(_t * 7.0) % 6
		else: q = 1 + int(_t * 9.0) % 8
		var s := 0.75 * k
		draw_set_transform(p, 0, Vector2(1, 0.3)); draw_circle(Vector2.ZERO, 11.0 * k, Color(0, 0, 0, 0.35)); draw_set_transform(Vector2.ZERO)
		draw_texture_rect_region(_piazada, Rect2(p.x - 48.0 * s, p.y - 76.0 * s, 96.0 * s, 80.0 * s), Rect2(q * 96, i * 80, 96, 80))
		if i == 0 and int(g["chutes"]) > 0 and g["est"] != "arma" or (i == 0 and g["est"] == "arma"): _redonda(p + Vector2(14.0 * k, -5.0 * k), 6.0 * k, 0)

func _redonda(c: Vector2, r: float, q: int) -> void:
	if _bola: draw_texture_rect_region(_bola, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), Rect2(posmod(q, 12) * 64, 0, 64, 64))

func _des_bola(b: Dictionary, ox: float, gy: float, m2px: float, k: float) -> void:
	var ch := Vector2(ox + (SARJETA + float(b["x"]) * FAIXA) * k, gy - (float(b["d"]) - dist) * m2px)
	var f := clampf(float(b["t"]) / float(b["T"]), 0.0, 1.0)
	var alt := (sin(f * PI) * 26.0 + f * 20.0) * k if b["viva"] else maxf(0.0, 20.0 - 60.0 * (float(b["t"]) - float(b["T"]))) * k
	draw_set_transform(ch, 0, Vector2(1, 0.4)); draw_circle(Vector2.ZERO, 7.0 * k, Color(0, 0, 0, 0.45)); draw_set_transform(Vector2.ZERO)
	if b["viva"]:      # onde ela vai cair: dá tempo de sair da frente
		var alvo := Vector2(ox + (SARJETA + (float(b["x"]) + float(b["vx"]) * (float(b["T"]) - float(b["t"]))) * FAIXA) * k, gy)
		draw_set_transform(alvo, 0, Vector2(1, 0.4)); draw_arc(Vector2.ZERO, lerpf(26.0, 13.0, f) * k, 0, TAU, 28, Color(UiTheme.RED, 0.5 + 0.5 * f), 4.0, true); draw_set_transform(Vector2.ZERO)
	_redonda(ch - Vector2(0, alt + 5.0 * k), 6.0 * k, int(float(b["t"]) * 22.0))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
