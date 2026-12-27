extends Control
## Hora do rush na brasa do Seu Cícero. Quatro espetinhos na grelha, cada um com dois lados.
## (refeito em 23/12/2026 a pedido do André) Dois dedos: UM SEGURA o espeto pelo cabo, o OUTRO toca do lado de lá da tela e VIRA.
## No ponto dos dois lados: arrasta o espeto pro prato, embaixo. Queimou: joga pro Fiado (ele some por um tempo) ou pro prato (vai pro lixo).
## O Fiado aparece DE FRENTE, com as patas na beirada de trás da churrasqueira, e escolhe um espeto: toque nele pra espantar.
## Teclado 1-4 e robô de teste continuam com a ação automática (_toque).

signal finished(result: Dictionary)

const DONE_MIN := 0.75
const PERF_MIN := 0.85
const PERF_MAX := 1.15
const BURNT := 1.45
const GUARDA := 0.12   # toque guardado: tocar até 0,12 s antes do ponto já serve (não vira à toa)

var meta := 8
var tempo := 50.0
var gambi := 3
var sk := []          # {a, b (cozimento de cada lado), up (lado de cima: 0 = a), rate, pop}
var served := 0
var perfect := 0
var burnt := 0
var msg := "SEGURA o espeto com um dedo e VIRA com o outro!"
var msg_col := Color.WHITE
var sev_line := "Bora, que a fila tá dobrando a esquina, visse! Avexe!"
var _font: Font
var _bg: Texture2D
var _mao: Texture2D
var _prato: Texture2D
var _hand_x := 0.5          # posição da mão (0..1 sobre a grelha)
var _hand_goal := 0.5
var _grab := 0.0
var _t := 0.0
var _done := false
var _smoke := []
var autoplay := false
var _dog: Texture2D
var _esp: Texture2D
## Fiado: est = fora | espia | quer | morde | come | foge ; x na imagem; vis 0..1 (quanto aparece)
var cao := {"est": "fora", "t": 0.0, "dur": 8.0, "x": 200.0, "vis": 0.0, "i": 0, "carvao": false}
var _fiado_tome := 0
var seg_i := -1             # espeto na mão
var seg_id := -99
var seg_de := Vector2.ZERO
var seg_p := Vector2.ZERO
var _outro := -99           # o dedo que vira
var _so_toque := false
var _seg_t := 0.0
var _fogo := [0.0, 0.0, 0.0, 0.0]
var _est := []
var _viradas := 0
var _auto := 0.0

func _init(p_meta := 8, p_gambi := 3) -> void:
	meta = p_meta; gambi = p_gambi

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load("res://assets/ui/minigames/brasa_bg.png")
	_bgv = Vivo.fundo(self, _bg, "brasa")
	_mao = load("res://assets/ui/minigames/mao_pegador.png")
	_prato = load("res://assets/ui/minigames/prato_espetinho.png")
	_dog = load("res://assets/ui/minigames/fiado_frente.png")
	_esp = load("res://assets/ui/minigames/espeto_brasa.png")
	var h := float(GS.f("mg_handicap", 0.0))
	tempo -= 6.0 * h                      # ressaca/fome: menos tempo
	for i in 4:
		sk.append(_novo())
	Sfx.play("embaralhar", -12)

func _novo() -> Dictionary:
	return {"a": 0.0, "b": 0.0, "up": 0, "rate": randf_range(0.17, 0.27) * (1.0 + 0.15 * float(GS.f("mg_handicap", 0.0))), "pop": 0.0, "giro": 0.0}

func _process(delta: float) -> void:
	if _done:
		queue_redraw(); return
	_t += delta
	for s in sk:
		var k := "b" if s["up"] == 0 else "a"   # lado de baixo é o que cozinha
		s[k] = s[k] + s["rate"] * delta * (0.5 if sk.find(s) == seg_i else 1.0) * (1.0 - 0.04 * clampi(gambi, 0, 6))
		s["pop"] = maxf(0.0, s["pop"] - delta * 3)
		if s[k] > BURNT and randf() < delta * 2.5:
			_smoke.append({"p": Vector2.ZERO, "i": sk.find(s), "life": 1.0, "dx": randf_range(-8, 8)})
	_hand_x = lerpf(_hand_x, _hand_goal, minf(1.0, delta * 14.0))
	_grab = maxf(0.0, _grab - delta * 4.0)
	for m in _smoke:
		m["life"] -= delta * 0.8
	_smoke = _smoke.filter(func(m): return m["life"] > 0)
	_fiado(delta)
	_anima(delta)
	if autoplay:
		if cao["est"] == "quer" and float(cao["t"]) > 1.2 and randf() < 0.1: _enxota()
		_auto += delta
		if _auto > 0.35:
			_auto = 0.0
			for i in sk.size():
				var s: Dictionary = sk[i]
				var k := "b" if s["up"] == 0 else "a"
				if s[k] >= 0.95 or s[k] > BURNT:
					_toque(i); break
	if served >= meta or _t >= tempo:
		_finish()
	queue_redraw()

func onde_onomato() -> Vector2: return Vector2(-1, -1)
func _estoura(txt: String, p: Vector2, fs: int, cor: Color, dur := 0.9) -> void:
	_est.append({"txt": txt, "p": p, "fs": fs, "cor": cor, "t": 0.0, "dur": dur})

func _anima(d: float) -> void:
	_seg_t += d
	for e in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e): return float(e["t"]) <= float(e["dur"]))
	for i in 4: _fogo[i] = maxf(0.0, float(_fogo[i]) - d * 1.6)
	for s in sk: s["giro"] = maxf(0.0, float(s.get("giro", 0.0)) - d * 4.2)
	if seg_i >= 0: _hand_goal = (seg_i + 0.5) / 4.0; _grab = 1.0

## Vira o espeto i: o outro lado vai pro fogo, a gordura pinga e a chama sobe.
func _vira(i: int) -> void:
	var s: Dictionary = sk[i]
	s["up"] = 1 - int(s["up"]); s["pop"] = 1.0; s["giro"] = 1.0; _viradas += 1
	_fogo[i] = 1.0
	Sfx.play("chia", -9)
	if _viradas % 4 == 1: _estoura("TSSS!", Vector2(_cx(i), 150), 24, Color("ff7a2a"), 0.7)

func _larga(i: int) -> void:
	if seg_i == i: seg_i = -1; seg_id = -99

# ------------------------------------------------------------ O FIADO
func _fiado(d: float) -> void:
	cao["t"] = float(cao["t"]) + d
	var t: float = cao["t"]
	var alvo := 1.0
	match cao["est"]:
		"fora":
			alvo = 0.0
			if t > float(cao["dur"]):
				cao["i"] = randi() % 4; cao["x"] = _cx(cao["i"]); _cao("espia")
		"espia":      # só a cabeça e os olhos, sondando
			alvo = 0.55
			if t > 1.1:
				_cao("quer"); Sfx.play("latido", -6)
				sev_line = ["Eita, chama! Olha o Fiado, visse! Enxota esse cabra!", "Ê, o caramelo tá de olho! Bota ele pra correr!"][randi() % 2]
		"quer":
			if t > 2.6 + 0.3 * float(4 - mini(served, 4)):
				_cao("morde"); Sfx.play("mastiga", -3)
				_larga(cao["i"]); sk[int(cao["i"])] = _novo(); _fiado_tome += 1
				_estoura("NHAC!", Vector2(float(cao["x"]) + (105.0 if float(cao["x"]) < 344.0 else -105.0), 96), 40, Color("ff5a3c"))
				msg = "O Fiado levou um espetinho! Saiu de fininho."; msg_col = UiTheme.RED
				sev_line = ["Vixe Maria! O bicho levou com palito e tudo!", "Esse cachorro é mais rápido que fiscal da prefeitura, visse!"][randi() % 2]
		"morde", "come":
			if t > 1.5: _cao("foge", 12.0 if cao["est"] == "come" else 7.0)
		"foge":
			alvo = 0.0
			if float(cao["vis"]) <= 0.01: cao["est"] = "fora"; cao["t"] = 0.0
	cao["vis"] = move_toward(float(cao["vis"]), alvo, d * (5.0 if cao["est"] == "foge" else 3.2))

func _cao(e: String, dur := 0.0) -> void:
	cao["est"] = e; cao["t"] = 0.0
	if dur > 0.0: cao["dur"] = dur

func _enxota() -> void:
	if not cao["est"] in ["espia", "quer"]: return
	_cao("foge", randf_range(6.0, 9.0))
	Sfx.play("meme_boing", -6)
	_estoura("XÔ!", Vector2(float(cao["x"]), 110), 36, Color("3f9fe0"))
	msg = "Xô, Fiado! Espetinho salvo."; msg_col = UiTheme.GREEN
	sev_line = ["Isso, cabra! Cachorro abusado da peste!", "Arretado! Esse aí só come se pagar, visse!"][randi() % 2]

func _cao_rect() -> Rect2:
	var v: float = cao["vis"]
	var k: float = _xf()[0]
	return Rect2(_img(Vector2(float(cao["x"]) - 72.0, 176.0 - 121.0 * v)), Vector2(144, 121.0 * v) * k)

## O espeto queimado vira lanche: o Fiado come e some por um bom tempo.
func _da_pro_fiado(i: int) -> void:
	var s: Dictionary = sk[i]
	var queimado: bool = s["a"] > BURNT or s["b"] > BURNT
	_larga(i); sk[i] = _novo()
	_cao("come"); Sfx.play("mastiga", -3)
	_estoura("NHAC!", Vector2(float(cao["x"]) + (105.0 if float(cao["x"]) < 344.0 else -105.0), 96), 36, Color("2fb457") if queimado else Color("ff5a3c"))
	if queimado:
		burnt += 1; msg = "Esse foi pro Fiado. Ele adorou e vai sossegar."; msg_col = UiTheme.GREEN
	else:
		_fiado_tome += 1; msg = "Deu espeto bom pro cachorro! Seu Cícero chorou."; msg_col = UiTheme.RED

# ------------------------------------------------------------ TOQUE (um segura, o outro vira)
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or _done: return
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: return      # eco do toque: o Godot manda o "clique" antes do toque
	if e is InputEventScreenTouch: _so_toque = true; _dedo(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag: _arrasta(e.index, e.position)
	elif _so_toque: return
	elif e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]: _dedo(-e.button_index, e.position, e.pressed)
	elif e is InputEventMouseMotion: _arrasta(-MOUSE_BUTTON_LEFT, e.position)

## Trocou de app ou a tela perdeu o foco: nenhum dedo fica preso.
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT: seg_i = -1; seg_id = -99; _outro = -99

func _dedo(id: int, p: Vector2, on: bool) -> void:
	if _done: return
	if on:
		if seg_i >= 0 and id != seg_id:      # segundo dedo, em qualquer lugar: vira o que está na mão
			_outro = id
			if sk[seg_i]["a"] > BURNT or sk[seg_i]["b"] > BURNT: msg = "Esse já era! Joga pro Fiado ou larga embaixo."; msg_col = UiTheme.RED
			else: _vira(seg_i)
			return
		if float(cao["vis"]) > 0.3 and _cao_rect().has_point(p) and cao["est"] in ["espia", "quer"]: _enxota(); return
		for i in sk.size():
			if _slot(i).grow_individual(20, 10, 20, 34).has_point(p):
				seg_i = i; seg_id = id; seg_de = p; seg_p = p; _seg_t = 0.0
				Sfx.play("catraca", -16); return
	elif id == seg_id: _solta()
	elif id == _outro: _outro = -99

func _arrasta(id: int, p: Vector2) -> void:
	if id == seg_id: seg_p = p

func _solta() -> void:
	var i := seg_i; seg_i = -1; seg_id = -99
	if i < 0: return
	var s: Dictionary = sk[i]
	var queimado: bool = s["a"] > BURNT or s["b"] > BURNT
	var y: float = (seg_p.y - _img(Vector2.ZERO).y) / float(_xf()[0])
	if float(cao["vis"]) > 0.5 and _cao_rect().has_point(seg_p) and seg_p.distance_to(seg_de) > 40.0: _da_pro_fiado(i); return
	if y > 296.0 and seg_p.y - seg_de.y > 26.0:
		if queimado or _pronto(s): _toque(i)
		else:
			msg = "Tá cru ainda! Doura os dois lados primeiro."; msg_col = UiTheme.YELLOW
			sev_line = "Cru? Quer matar o freguês, visse?"; Sfx.play("meme_bonk", -10)
	elif _seg_t < 0.25 and _viradas < 3:
		msg = "Não solta! SEGURA com um dedo e toca com o OUTRO pra virar."; msg_col = UiTheme.CREAM

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_SPACE and seg_i >= 0: _dedo(-77, Vector2.ZERO, true); _dedo(-77, Vector2.ZERO, false); get_viewport().set_input_as_handled(); return
	for i in 4:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_1 + i:
			_toque(i); get_viewport().set_input_as_handled()

func _toque(i: int) -> void:
	if _done: return
	_hand_goal = (i + 0.5) / 4.0
	_grab = 1.0
	var s: Dictionary = sk[i]
	if s["a"] > BURNT or s["b"] > BURNT:
		burnt += 1
		Sfx.play("fracasso", -10)
		msg = ["Virou carvão!", "Esse foi pro Fiado.", "Tostado demais até pra estilo."][randi() % 3]; msg_col = UiTheme.RED
		sev_line = ["Óia! Queimou meu lucro, papai!", "Espetinho tostado é estilo... mas esse aí é crime, visse!", "Virou tição! Vai vender pra quem, pro capeta?"][randi() % 3]
		_larga(i); sk[i] = _novo()
		return
	if _pronto(s):
		served += 1
		var pf: bool = s["a"] >= PERF_MIN and s["a"] <= PERF_MAX and s["b"] >= PERF_MIN and s["b"] <= PERF_MAX
		if pf: perfect += 1
		_estoura("NO PONTO!" if pf else "SAIU!", Vector2(150, 296), 34 if pf else 26, Color("ff9a1f") if pf else Color("2fb457"))
		_larga(i)
		Sfx.play("moedas", -8)
		msg = ("NO PONTO! " if pf else "Saiu! ") + "%d de %d" % [served, meta]; msg_col = UiTheme.YELLOW if pf else UiTheme.GREEN
		sev_line = ["Ê, mainha! Assim que é!", "Tá aprendendo, cabra!", "Esse aí eu cobro dobrado, visse!", "Bonito que só!", "Arretado! Tá melhor que meu genro!", "Bote pra torar, que a fila tá avexada!"][randi() % 6]
		sk[i] = _novo()
		sk[i]["pop"] = 1.0
		return
	_vira(i)

## Pronto pra servir: os dois lados no ponto, ou o lado de baixo chega lá em até GUARDA segundos.
func _pronto(s: Dictionary) -> bool:
	var baixo := "b" if s["up"] == 0 else "a"
	var cima := "a" if baixo == "b" else "b"
	return s[cima] >= DONE_MIN and s[baixo] >= DONE_MIN - float(s["rate"]) * GUARDA

func _finish() -> void:
	_done = true
	var win := served >= meta
	msg = ("FILA ZERADA! %d espetinhos, %d no ponto." if win else "Acabou o carvão. %d espetinhos, %d no ponto.") % [served, perfect]
	msg_col = UiTheme.YELLOW if win else UiTheme.RED
	sev_line = "Arretado! Volta amanhã, visse?" if win else "Vai ter que treinar mais, cabra. Mas tá pago."
	await get_tree().create_timer(1.8).timeout
	finished.emit({"win": win, "fiado": _fiado_tome, "served": served, "perfect": perfect, "burnt": burnt})

## A imagem de fundo (688x384) cobre a tela; a grelha ocupa x 85..605, y 150..285 da imagem.
func _xf() -> Array:
	var k := maxf(size.x / 688.0, size.y / 384.0)
	var off := (size - Vector2(688, 384) * k) / 2.0
	return [k, off]

func _img(p: Vector2) -> Vector2:
	var t := _xf()
	return t[1] + p * float(t[0])

func _cx(i: int) -> float: return 95.0 + (i + 0.5) * 125.0
func _slot(i: int) -> Rect2:
	return Rect2(_img(Vector2(_cx(i) - 26.0, 140.0)), Vector2(52, 152) * float(_xf()[0]))

func _cor(v: float) -> Color:
	if v > BURNT: return Color("5a4a44")
	if v < DONE_MIN: return Color("ff9a8a").lerp(Color("e08a4a"), v / DONE_MIN)
	if v <= PERF_MAX: return Color("4fd06a")
	return Color("e8a030").lerp(Color("c03a1a"), (v - PERF_MAX) / (BURNT - PERF_MAX))

## Onde o espeto i está (centro, na tela): na grelha, ou acompanhando o dedo.
func _pos(i: int) -> Vector2:
	var c := _slot(i).get_center()
	c.y -= 34.0 * sin(float(sk[i]["pop"]) * PI) * float(_xf()[0])
	if i == seg_i:
		var d := seg_p - seg_de
		c += Vector2(0, -8) + (d if d.length() > 16.0 else Vector2.ZERO)
	return c

func _espeto(i: int) -> void:
	var s: Dictionary = sk[i]; var k: float = _xf()[0]
	var c := _pos(i)
	var g: float = s.get("giro", 0.0)
	var larg := absf(cos(g * PI)) if g > 0.0 else 1.0          # rodando no próprio eixo
	var lado: int = s["up"] if g < 0.5 else 1 - int(s["up"])
	var v: float = s["a"] if lado == 0 else s["b"]
	var sz := Vector2(64.0 * maxf(0.16, larg), 160.0) * k
	if lado == 1: sz.x = -sz.x
	var r := Rect2(c - Vector2(absf(sz.x), sz.y) / 2.0, sz)
	var cru := clampf(v / DONE_MIN, 0.0, 1.0)
	if i == seg_i: draw_circle(c + Vector2(0, 52) * k, 15.0 * k, Color(1, 0.85, 0.3, 0.35))
	# o lado de baixo aparece na beirada: dá pra ver se está dourando ou virando carvão
	var vb: float = s["b"] if lado == 0 else s["a"]
	if g <= 0.0:
		var rb := Rect2(r.position + Vector2(6, 3) * k, r.size)
		draw_texture_rect_region(_esp, rb, Rect2(128 if vb > BURNT else (64 if vb >= DONE_MIN * 0.7 else 0), 0, 64, 160), Color(0.62, 0.56, 0.54))
	if v <= BURNT:
		draw_texture_rect_region(_esp, r, Rect2(0, 0, 64, 160))
		draw_texture_rect_region(_esp, r, Rect2(64, 0, 64, 160), Color(1, 1, 1, cru))
		if v > PERF_MAX: draw_texture_rect_region(_esp, r, Rect2(128, 0, 64, 160), Color(1, 1, 1, (v - PERF_MAX) / (BURNT - PERF_MAX) * 0.75))
	else: draw_texture_rect_region(_esp, r, Rect2(128, 0, 64, 160))

## Chama em blocos, no traço do cenário: sobe quando a gordura pinga e lambe quando está queimando.
func _chama(i: int, f: float) -> void:
	if f <= 0.02: return
	var k: float = _xf()[0]
	for j in 9:
		var h := f * (30.0 + 46.0 * absf(sin(_t * 9.0 + j * 1.9))) * (1.0 - absf(j - 4) * 0.13)
		var x := _cx(i) - 36.0 + j * 8.0
		for n in int(h / 4.0):
			var q := float(n) / maxf(1.0, h / 4.0)
			draw_rect(Rect2(_img(Vector2(roundf(x + 2.0 * sin(_t * 14.0 + n + j)), 262.0 - n * 4.0)), Vector2(8.0 - 4.0 * q, 4.2) * k), Color("ffe27a").lerp(Color("f0401a"), q) * Color(1, 1, 1, 0.85 * (1.0 - q * 0.5)))

var _bgv: Vivo.Fundo
func _draw() -> void:
	var W := size.x; var H := size.y
	var x := _xf(); var k: float = x[0]; var off: Vector2 = x[1]
	_bgv.poe(off, k)
	Vivo.passante(self, "naldo", 150.0, 1.5, k, off, _t, 6.0, 34.0, 60.0, 640.0, Color(0.36, 0.30, 0.34), 64.0, Rect2(84, 42, 520, 120)); Vivo.passante(self, "rosi", 150.0, 1.5, k, off, _t + 11.0, 9.0, 26.0, 60.0, 640.0, Color(0.36, 0.30, 0.34), 64.0, Rect2(84, 42, 520, 120))
	for i in 3: Vivo.fumaca(self, off + Vector2(190 + i * 130, 190) * k, k, _t + i * 1.3, Color(0.9, 0.86, 0.82), 6, 120.0)
	# o Fiado, de frente, atrás da churrasqueira: as patas ficam na beirada
	if float(cao["vis"]) > 0.02 and _dog:
		var v: float = cao["vis"]; var q := int(_t * 8.0) % 9; var ln := 0
		if cao["est"] in ["morde", "come"]: ln = 1; q = int(_t * 13.0) % 9
		elif cao["est"] == "espia": q = 0 if fmod(_t, 1.2) > 0.2 else 5
		var r := _cao_rect()
		if cao["est"] == "quer": r.position.x += sin(_t * 12.0) * 2.0 * k
		draw_texture_rect_region(_dog, r, Rect2(q * 128, ln * 108, 128, 108.0 * v))
		if cao["est"] == "morde" or cao["est"] == "come":      # com o espeto atravessado na boca
			var bc := r.position + Vector2(r.size.x * 0.5, 62.0 * k)
			draw_set_transform(bc, PI / 2 + 0.12 * sin(_t * 20.0), Vector2.ONE * k * 0.72)
			draw_texture_rect_region(_esp, Rect2(-32, -80, 64, 160), Rect2(64 if cao["est"] == "morde" else 128, 0, 64, 160)); draw_set_transform(Vector2.ZERO)
	# brasa viva
	for i in 26:
		var p := _img(Vector2(105 + fposmod(i * 61.3, 490.0), 205 + 55 * fposmod(i * 0.618, 1.0)))
		var fl := 0.5 + 0.5 * sin(_t * 5.0 + i * 1.7)
		draw_circle(p, (4 + 5 * fl) * k * 0.6, Color(1.0, 0.45 + 0.3 * fl, 0.1, 0.28 * fl))
	for i in 14:      # fagulhas subindo
		var f := fposmod(_t * (0.35 + 0.03 * i) + i * 0.37, 1.0)
		draw_rect(Rect2(_img(Vector2(120 + fposmod(i * 97.0, 460.0) + 10.0 * sin(_t * 2.0 + i), 225 - 170.0 * f)), Vector2.ONE * 2.4 * k), Color(1.0, 0.75 - 0.4 * f, 0.2, 1.0 - f))
	for i in 4:
		var s: Dictionary = sk[i]
		var baixo: float = s["b"] if s["up"] == 0 else s["a"]
		_chama(i, maxf(float(_fogo[i]), clampf((baixo - PERF_MAX) * 1.8, 0.0, 0.7)))
	for i in 4:
		if i != seg_i: _espeto(i)
	if seg_i >= 0: _espeto(seg_i)
	for m in _smoke:
		var c := _slot(m["i"]).get_center() + Vector2(m["dx"], -70 - 90 * (1.0 - m["life"]))
		draw_circle(c, 12 + 16 * (1.0 - m["life"]), Color(0.28, 0.26, 0.25, 0.5 * m["life"]))
	# prato de quem está na fila
	var pc := _img(Vector2(150, 334))
	if _prato: draw_texture_rect_region(_prato, Rect2(pc - Vector2(74, 26) * k, Vector2(148, 52) * k), Rect2(11, 15, 74, 26), Color.WHITE if served > 0 else Color(0.75, 0.7, 0.68))
	var na_mao := seg_i >= 0
	var pronto_mao: bool = na_mao and _pronto(sk[seg_i])
	if pronto_mao: MgUi.glow_rect(self, Rect2(pc - Vector2(80, 30) * k, Vector2(160, 60) * k), UiTheme.YELLOW, _t)
	# a mão do churrasqueiro (primeira pessoa) acompanha o espeto
	if _mao:
		var alvo_x := lerpf(_slot(0).get_center().x, _slot(3).get_center().x, (_hand_x * 4.0 - 0.5) / 3.0)
		var hy := _slot(0).position.y + 152.0 * k * 0.60
		if na_mao: alvo_x = _pos(seg_i).x; hy = _pos(seg_i).y + 22.0 * k
		var src := Rect2(0, 80, _mao.get_width(), _mao.get_height() - 80)
		var hh := H * 0.82; var hw := hh * src.size.x / src.size.y
		draw_texture_rect_region(_mao, Rect2(alvo_x - hw * 0.7, hy + (0.0 if na_mao else 34.0), hw, hh), src)
	# ponto de cada lado e o que fazer
	for i in 4:
		var s2: Dictionary = sk[i]
		var c2 := _slot(i).get_center().x; var by := _img(Vector2(0, 128)).y
		if cao["est"] in ["quer", "espia"] and int(cao["i"]) == i: by = _img(Vector2(0, 196)).y
		var bw := 38.0
		for lado in 2:
			var v2: float = s2["a"] if lado == 0 else s2["b"]
			var bx := c2 - bw - 2 + lado * (bw + 4)
			var pra_baixo: bool = lado != int(s2["up"])
			draw_rect(Rect2(bx - 2, by - 2, bw + 4, 14), Color("ffcf3a") if pra_baixo else Color("1a0e08")); draw_rect(Rect2(bx, by, bw, 10), Color("3a2a22"))
			draw_rect(Rect2(bx + bw * DONE_MIN / BURNT, by, bw * (PERF_MAX - DONE_MIN) / BURNT, 10), Color(0.3, 0.8, 0.4, 0.4))
			draw_rect(Rect2(bx, by, bw * clampf(v2 / BURNT, 0, 1), 10), _cor(v2))
		var baixo2: float = s2["b"] if s2["up"] == 0 else s2["a"]
		var tx := ""; var cor := UiTheme.CREAM
		if s2["a"] > BURNT or s2["b"] > BURNT: tx = "QUEIMOU"; cor = Color("ff7a5a")
		elif s2["a"] >= DONE_MIN and s2["b"] >= DONE_MIN: tx = "PRO PRATO!"; cor = UiTheme.YELLOW
		elif baixo2 >= DONE_MIN: tx = "VIRA!"; cor = Color("7fd0ff")
		if tx != "": _text(tx, Vector2(c2, by - 8 + 2.0 * sin(_t * 9.0)), 17, cor)
	# botão do outro polegar, sempre do lado oposto ao espeto
	if na_mao or _viradas < 2:
		var esq := na_mao and seg_i >= 2
		var bc2 := Vector2(66.0 if esq else W - 66.0, H * 0.62)
		var on := na_mao and _outro != -99
		var pul := 1.0 + 0.05 * sin(_t * 8.0)
		draw_circle(bc2, 50 * pul, Color(0.08, 0.05, 0.03, 0.8)); draw_circle(bc2, 43 * pul, Color("2f8f46") if on else (Color("e08a1a") if na_mao else Color("6a5a4a")))
		for h in 2:
			var a0 := _t * 3.0 + PI * h
			draw_arc(bc2, 32, a0, a0 + 2.1, 14, Color.WHITE, 5.0, true)
			var pt := bc2 + Vector2.from_angle(a0 + 2.1) * 32.0; var tg := Vector2.from_angle(a0 + 2.1 + PI / 2)
			draw_colored_polygon(PackedVector2Array([pt + tg * 12.0, pt + tg.orthogonal() * 9.0, pt - tg.orthogonal() * 9.0]), Color.WHITE)
		_text("VIRA", bc2 + Vector2(0, 7), 18, Color.WHITE); Pc.tecla(self, bc2 - Vector2(0, 58), "ESPAÇO")
	if cao["est"] == "quer":
		MgUi.cap(self, _cao_rect().position + Vector2(_cao_rect().size.x * 1.0, 58.0 * k), 25, Color("c8402e"), 0.0, fposmod(_t * 2.0, 1.0), "hand", "XÔ!")
	# HUD
	MgUi.faixa(self, 0, 46, W, 0.72)
	_text("Servidos %d/%d   •   No ponto %d   •   Queimados %d   •   %ds" % [served, meta, perfect, burnt, int(ceil(maxf(0.0, tempo - _t)))], Vector2(W / 2, 18), 16, UiTheme.CREAM)
	_text(msg, Vector2(W / 2, 39), MgUi.cabe(msg, W - 40, 18), msg_col)
	var st := StyleBoxFlat.new(); st.bg_color = Color(0.12, 0.07, 0.04, 0.86); st.set_corner_radius_all(11)
	var cf := "Cícero: \"%s\"" % sev_line; var f2 := MgUi.cabe(cf, W * 0.62, 16)
	var cw := _font.get_string_size(cf, HORIZONTAL_ALIGNMENT_LEFT, -1, f2).x
	draw_style_box(st, Rect2(W - cw - 24, H - 28, cw + 18, 24)); _text(cf, Vector2(W - cw / 2 - 15, H - 11), f2, Color("ffd9a0"))
	for e in _est: MgUi.estouro(self, _img(e["p"]), e["txt"], e["fs"], e["cor"], e["t"], e["dur"])

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
