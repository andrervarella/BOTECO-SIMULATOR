extends Control
## Hora do rush na brasa do Seu Severino. Quatro espetinhos na grelha, cada um com dois lados.
## Toque no espetinho para virar. Quando os DOIS lados estiverem dourados, o toque serve.
## Lado preto queimou: o toque joga fora. Meta: servir a fila antes do tempo acabar.

signal finished(result: Dictionary)

const DONE_MIN := 0.75
const PERF_MIN := 0.85
const PERF_MAX := 1.15
const BURNT := 1.45

var meta := 8
var tempo := 42.0
var gambi := 3
var sk := []          # {a, b (cozimento de cada lado), up (lado de cima: 0 = a), rate, pop}
var served := 0
var perfect := 0
var burnt := 0
var msg := "Toque no espetinho para virar. Dourado dos dois lados? Toque e serve!"
var msg_col := Color.WHITE
var sev_line := "Bora, que a fila tá grande, visse!"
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
var _auto := 0.0

func _init(p_meta := 8, p_gambi := 3) -> void:
	meta = p_meta; gambi = p_gambi

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load("res://assets/ui/minigames/brasa_bg.png")
	_mao = load("res://assets/ui/minigames/mao_pegador.png")
	_prato = load("res://assets/ui/minigames/prato_espetinho.png")
	for i in 4:
		sk.append(_novo())
	Sfx.play("embaralhar", -12)

func _novo() -> Dictionary:
	return {"a": 0.0, "b": 0.0, "up": 0, "rate": randf_range(0.17, 0.27), "pop": 0.0}

func _process(delta: float) -> void:
	if _done:
		queue_redraw(); return
	_t += delta
	for s in sk:
		var k := "b" if s["up"] == 0 else "a"   # lado de baixo é o que cozinha
		s[k] = s[k] + s["rate"] * delta * (1.0 - 0.04 * clampi(gambi, 0, 6))
		s["pop"] = maxf(0.0, s["pop"] - delta * 3)
		if s[k] > BURNT and randf() < delta * 2.5:
			_smoke.append({"p": Vector2.ZERO, "i": sk.find(s), "life": 1.0, "dx": randf_range(-8, 8)})
	_hand_x = lerpf(_hand_x, _hand_goal, minf(1.0, delta * 14.0))
	_grab = maxf(0.0, _grab - delta * 4.0)
	for m in _smoke:
		m["life"] -= delta * 0.8
	_smoke = _smoke.filter(func(m): return m["life"] > 0)
	if autoplay:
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

func _gui_input(e: InputEvent) -> void:
	var pos := Vector2(-1, -1)
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: pos = e.position
	elif e is InputEventScreenTouch and e.pressed: pos = e.position
	if pos.x < 0: return
	accept_event()
	for i in sk.size():
		if _slot(i).grow(10).has_point(pos):
			_toque(i); return

func _unhandled_input(e: InputEvent) -> void:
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
		sev_line = ["Oxente! Queimou meu lucro!", "Espetinho tostado é estilo... mas esse aí é crime, visse!"][randi() % 2]
		sk[i] = _novo()
		return
	if s["a"] >= DONE_MIN and s["b"] >= DONE_MIN:
		served += 1
		var pf: bool = s["a"] >= PERF_MIN and s["a"] <= PERF_MAX and s["b"] >= PERF_MIN and s["b"] <= PERF_MAX
		if pf: perfect += 1
		Sfx.play("moedas", -8)
		msg = ("NO PONTO! " if pf else "Saiu! ") + "%d de %d" % [served, meta]; msg_col = UiTheme.YELLOW if pf else UiTheme.GREEN
		sev_line = ["Ê, mainha! Assim que é!", "Tá aprendendo, cabra!", "Esse aí eu cobro dobrado, visse!", "Bonito que só!"][randi() % 4]
		sk[i] = _novo()
		sk[i]["pop"] = 1.0
		return
	s["up"] = 1 - s["up"]
	s["pop"] = 1.0
	Sfx.play("carta", -14)

func _finish() -> void:
	_done = true
	var win := served >= meta
	msg = ("FILA ZERADA! %d espetinhos, %d no ponto." if win else "Acabou o carvão. %d espetinhos, %d no ponto.") % [served, perfect]
	msg_col = UiTheme.YELLOW if win else UiTheme.RED
	sev_line = "Arretado! Volta amanhã, visse?" if win else "Vai ter que treinar mais, cabra. Mas tá pago."
	await get_tree().create_timer(1.8).timeout
	finished.emit({"win": win, "served": served, "perfect": perfect, "burnt": burnt})

## A imagem de fundo (688x384) cobre a tela; a grelha ocupa x 85..605, y 150..285 da imagem.
func _xf() -> Array:
	var k := maxf(size.x / 688.0, size.y / 384.0)
	var off := (size - Vector2(688, 384) * k) / 2.0
	return [k, off]

func _img(p: Vector2) -> Vector2:
	var t := _xf()
	return t[1] + p * float(t[0])

func _slot(i: int) -> Rect2:
	var t := _xf(); var kf: float = t[0]
	var gx0 := 95.0; var gx1 := 595.0
	var sw := (gx1 - gx0) / 4.0
	var p := _img(Vector2(gx0 + i * sw + sw * 0.3, 138))
	return Rect2(p, Vector2(sw * 0.4, 150) * kf)

func _carne(rr: Rect2, c: Color, cb: Color, k: int) -> void:
	var rad := 6.0
	draw_rect(Rect2(rr.position.x + rad, rr.position.y, rr.size.x - 2 * rad, rr.size.y), c)
	draw_rect(Rect2(rr.position.x, rr.position.y + rad, rr.size.x, rr.size.y - 2 * rad), c)
	for p in [rr.position + Vector2(rad, rad), Vector2(rr.end.x - rad, rr.position.y + rad), Vector2(rr.position.x + rad, rr.end.y - rad), rr.end - Vector2(rad, rad)]:
		draw_circle(p, rad, c)
	draw_rect(Rect2(rr.position.x + 3, rr.end.y - 5, rr.size.x - 6, 4), cb)          # lado de baixo aparecendo
	draw_rect(Rect2(rr.position.x + 6, rr.position.y + 3, rr.size.x * 0.4, 3), c.lightened(0.25))  # brilho da gordura
	for g in 2:
		var gx := rr.position.x + 10 + g * 12 + (k % 2) * 3
		draw_line(Vector2(gx, rr.position.y + 4), Vector2(gx - 5, rr.end.y - 5), Color(0, 0, 0, 0.3), 2)

func _cor(v: float) -> Color:
	if v > BURNT: return Color("1d1512")
	if v < DONE_MIN: return Color("d98a7a").lerp(Color("c9744a"), v / DONE_MIN)
	if v <= PERF_MAX: return Color("b8692c")
	return Color("b8692c").lerp(Color("3b2518"), (v - PERF_MAX) / (BURNT - PERF_MAX))

func _draw() -> void:
	var W := size.x; var H := size.y
	var t := _xf(); var kk: float = t[0]; var off: Vector2 = t[1]
	draw_rect(Rect2(0, 0, W, H), Color("120b08"))
	if _bg: draw_texture_rect(_bg, Rect2(off, Vector2(688, 384) * kk), false)
	# brasa pulsando por cima do carvão da imagem
	for i in 18:
		var p := _img(Vector2(110 + fposmod(i * 61.3, 480.0), 215 + 40 * fposmod(i * 0.618, 1.0)))
		var fl := 0.5 + 0.5 * sin(_t * 5.0 + i * 1.7)
		draw_circle(p, (4 + 4 * fl) * kk * 0.6, Color(1.0, 0.45 + 0.3 * fl, 0.1, 0.25 * fl))
	# espetinhos
	for i in sk.size():
		var s: Dictionary = sk[i]
		var r := _slot(i)
		var cx := r.position.x + r.size.x / 2
		var lift: float = -10.0 * float(s["pop"])
		draw_line(Vector2(cx, r.position.y + lift), Vector2(cx, r.end.y + lift), Color("e8d2a6"), 4)   # palito
		var top: float = s["a"] if s["up"] == 0 else s["b"]
		var bot: float = s["b"] if s["up"] == 0 else s["a"]
		# 4 pedaços de carne intercalados com cebola e pimentão
		var ch := r.size.y * 0.135
		for k in 4:
			var cy := r.position.y + r.size.y * (0.16 + 0.19 * k) + lift
			_carne(Rect2(cx - 18, cy, 36, ch), _cor(top), _cor(bot), k)
			if k < 3:
				var vy := cy + ch + 1
				var veg := Color("eae3c8") if k % 2 == 0 else Color("3f8f3a")
				var cooked := clampf(minf(top, 1.4) / 1.4, 0.0, 1.0)
				veg = veg.lerp(Color("5a3a1e"), cooked * 0.45)
				draw_rect(Rect2(cx - 14, vy, 28, r.size.y * 0.04), veg)
				draw_rect(Rect2(cx - 14, vy, 28, r.size.y * 0.04), Color(0, 0, 0, 0.5), false, 1.0)
		# indicadores dos dois lados
		var by := r.end.y + 10
		for side in 2:
			var v: float = s["a"] if side == 0 else s["b"]
			var bw := r.size.x * 0.42
			var bx := cx - bw - 2 + side * (bw + 4)
			draw_rect(Rect2(bx, by, bw, 8), Color("3a302a"))
			draw_rect(Rect2(bx + bw * DONE_MIN / BURNT, by, bw * (PERF_MAX - DONE_MIN) / BURNT, 8), Color(UiTheme.GREEN, 0.45))
			draw_rect(Rect2(bx, by, bw * clampf(v / BURNT, 0, 1), 8), _cor(v).lightened(0.15))
			draw_rect(Rect2(bx, by, bw, 8), UiTheme.CREAM, false, 1.0)
		var pronto: bool = s["a"] >= DONE_MIN and s["b"] >= DONE_MIN and s["a"] <= BURNT and s["b"] <= BURNT
		if pronto:
			_text("SERVIR!", Vector2(cx, r.position.y - 6 + lift), 13, UiTheme.YELLOW)
		elif s["a"] > BURNT or s["b"] > BURNT:
			_text("JOGAR FORA", Vector2(cx, r.position.y - 6), 11, UiTheme.RED)
	for m in _smoke:
		var r2 := _slot(m["i"])
		var p2 := Vector2(r2.position.x + r2.size.x / 2 + m["dx"], r2.position.y - 40 * (1.0 - m["life"]))
		draw_circle(p2, 10 + 10 * (1.0 - m["life"]), Color(0.3, 0.3, 0.3, 0.5 * m["life"]))
	# a mão do churrasqueiro com o pegador (primeira pessoa)
	if _mao:
		var r0 := _slot(0); var r3 := _slot(3)
		var hx := lerpf(r0.position.x + r0.size.x / 2, r3.position.x + r3.size.x / 2, (_hand_x * 4.0 - 0.5) / 3.0)
		# a pinça é cortada em cima pra mão ficar grande e perto, como na vista do churrasqueiro
		var src := Rect2(0, 80, _mao.get_width(), _mao.get_height() - 80)
		var hh := H * 0.82
		var hw := hh * src.size.x / src.size.y
		var tip_y := r0.position.y + r0.size.y * 0.3 + 22.0 * (1.0 - _grab)
		draw_texture_rect_region(_mao, Rect2(hx - hw * 0.7, tip_y, hw, hh), src)
	# pratos servidos (no balcão)
	for i in mini(served, meta):
		var px := W - 44 - (i % 4) * 34; var py := 60 + (i / 4) * 26
		if _prato: draw_texture_rect(_prato, Rect2(px - 16, py, 32, 22), false)
	# HUD
	draw_rect(Rect2(0, 0, W, 50), Color(0, 0, 0, 0.55))
	_text("HORA DO RUSH NA BRASA", Vector2(W / 2, 22), 18, UiTheme.YELLOW)
	var left := maxf(0.0, tempo - _t)
	_text("Servidos %d/%d   •   No ponto %d   •   Queimados %d   •   %ds" % [served, meta, perfect, burnt, int(ceil(left))], Vector2(W / 2, 42), 12, UiTheme.CREAM)
	_text(msg, Vector2(W / 2, 74), 15, msg_col)
	_text("Severino, do lado: \"%s\"" % sev_line, Vector2(W / 2, H - 12), 13, Color("ffd9a0"))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
