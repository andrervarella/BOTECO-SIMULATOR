extends Control
## Mapa do bairro: toque num lugar para ir até lá. O "!" pulando marca onde está a missão.
## Lugares ainda sem cena ficam com cadeado ("em breve").

signal chosen(place: Dictionary)

## pos = posição no desenho (0..1). target = [mapa, entrada].
const PLACES := [
	{"id": "bar", "label": "Bar do Osvaldo", "pos": Vector2(0.33, 0.42), "target": ["bar", "porta"]},
	{"id": "oficina", "label": "Oficina Deus Dará", "pos": Vector2(0.62, 0.40), "target": ["oficina", "porta"]},
	{"id": "praca", "label": "Praça", "pos": Vector2(0.43, 0.62), "target": ["rua", "praca"]},
	{"id": "brasa", "label": "Espetinho do Cícero", "pos": Vector2(0.37, 0.92), "target": ["rua", "praca"]},
	{"id": "rua", "label": "Rua do bairro", "pos": Vector2(0.50, 0.45), "target": ["rua", "inicio"]},
	{"id": "casa", "label": "Obra da casa do Adilson", "pos": Vector2(0.28, 0.68), "special": "obra"},
	{"id": "mercearia", "label": "Mercearia", "pos": Vector2(0.71, 0.68), "lock": "A mercearia abre em breve. O dono foi buscar troco em 2019."},
	{"id": "campinho", "label": "Campinho", "pos": Vector2(0.60, 0.85), "lock": "O campinho tá alagado. Pelada só quando secar (em breve)."},
	{"id": "primas", "label": "Casa das Primas", "pos": Vector2(0.935, 0.80), "special": "primas"},
]
const PR := preload("res://scripts/semana/primas.gd")

## Lugares com o cadeado de agora (a Casa das Primas abre na quinta e fecha pra quem foi barrado).
func _places() -> Array:
	var out := []
	for pl in PLACES:
		var p2: Dictionary = pl.duplicate()
		if p2.get("special", "") == "primas":
			var tv := PR.trava() if GS.step == "semana" else "A Casa das Primas abre durante a semana."
			if tv != "": p2["lock"] = tv
		elif p2.get("special", "") == "obra" and GS.step != "semana":
			p2["lock"] = "A casa do Adilson ainda tá em obra. O Vardeci disse que termina 'semana que vem'."
		out.append(p2)
	return out

var mission := ""          # id do lugar da missão
var _tex: Texture2D
var _font: Font
var _t := 0.0
var _rect := Rect2()
var _msg := ""
var _msg_t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_tex = load("res://assets/ui/mapa_bairro.webp")
	_font = ThemeDB.fallback_font
	Sfx.play("clique", -6)

func _process(d: float) -> void:
	_t += d
	_msg_t = maxf(0.0, _msg_t - d)
	queue_redraw()

func _p(np: Vector2) -> Vector2:
	return _rect.position + np * _rect.size

func _gui_input(e: InputEvent) -> void:
	var pos := Vector2(-1, -1)
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: pos = e.position
	elif e is InputEventScreenTouch and e.pressed: pos = e.position
	if pos.x < 0: return
	accept_event()
	if Rect2(size.x - 54, 6, 48, 48).has_point(pos):
		chosen.emit({}); return
	var best := {}
	var bd := 48.0
	for pl in _places():
		var dd := _p(pl["pos"]).distance_to(pos)
		if dd < bd: bd = dd; best = pl
	if best.is_empty(): return
	if best.has("lock"):
		_msg = best["lock"]; _msg_t = 3.0
		Sfx.play("meme_grilo", -8)
		return
	Sfx.play("porta", -8)
	chosen.emit(best)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		chosen.emit({}); get_viewport().set_input_as_handled()

func _draw() -> void:
	var W := size.x; var H := size.y
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.82))
	if _tex:
		var k := minf(W / _tex.get_width(), (H - 8) / _tex.get_height())
		var sz := Vector2(_tex.get_width(), _tex.get_height()) * k
		_rect = Rect2((Vector2(W, H) - sz) / 2.0, sz)
		draw_texture_rect(_tex, _rect, false)
		draw_rect(_rect, UiTheme.YELLOW, false, 2.0)
	# placa nova por cima do nome antigo da barraca (é o espetinho do Cícero)
	var bp := _p(Vector2(0.30, 0.825))
	_plaque("  ESPETINHO DO CÍCERO  ", bp, 13)
	# placa da Casa das Primas (rosa), por cima da casinha do canto
	_plaque_cor("CASA DAS PRIMAS", _p(Vector2(0.905, 0.735)), 10, Color("8a1f5c"))
	for pl in _places():
		var c := _p(pl["pos"])
		if pl.has("lock"):
			draw_circle(c, 12, Color(0, 0, 0, 0.6))
			draw_rect(Rect2(c + Vector2(-6, -2), Vector2(12, 9)), UiTheme.CREAM)
			draw_arc(c + Vector2(0, -3), 4.5, PI, TAU, 10, UiTheme.CREAM, 2.0)
			continue
		var pulse := 0.5 + 0.5 * sin(_t * 4.0 + c.x)
		draw_circle(c, 15 + 2 * pulse, Color(0, 0, 0, 0.45))
		draw_circle(c, 12, Color("2f78a8"))
		draw_arc(c, 12, 0, TAU, 24, UiTheme.CREAM, 2.0, true)
		draw_circle(c, 4, UiTheme.CREAM)
		if pl["id"] == "rua":
			_plaque(pl["label"], c + Vector2(0, 26), 10)
	# missão: "!" pulando em cima do lugar
	for pl in PLACES:
		if pl["id"] != mission: continue
		var c2 := _p(pl["pos"]) + Vector2(0, -34 - 8 * absf(sin(_t * 4.0)))
		draw_circle(c2, 15, UiTheme.YELLOW)
		draw_arc(c2, 15, 0, TAU, 24, Color.BLACK, 2.0, true)
		_text("!", c2 + Vector2(0, 8), 22, Color.BLACK, false)
		draw_arc(_p(pl["pos"]), 20 + 10 * fposmod(_t * 1.5, 1.0), 0, TAU, 32, Color(UiTheme.YELLOW, 1.0 - fposmod(_t * 1.5, 1.0)), 3.0, true)
	# fechar
	MgUi.cap(self, Vector2(W - 30, 30), 20, Color("c8402e"), 0.0, 0.0, "", "")
	_text("X", Vector2(W - 30, 37), 18, Color.WHITE)
	_text(Pc.t("Toque num lugar pra ir até lá"), Vector2(W / 2, H - 10), 12, UiTheme.CREAM)
	if _msg_t > 0.0:
		_plaque(_msg, Vector2(W / 2, H * 0.5), 13)

func _plaque_cor(s: String, c: Vector2, fs: int, cor: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r := Rect2(c - Vector2(w / 2 + 6, fs + 2), Vector2(w + 12, fs + 9))
	draw_rect(r, cor)
	draw_rect(r, Color("ff8cc6"), false, 1.5)
	_text(s, c + Vector2(0, 2), fs, Color.WHITE)

func _plaque(s: String, c: Vector2, fs: int) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r := Rect2(c - Vector2(w / 2 + 8, fs + 2), Vector2(w + 16, fs + 10))
	draw_rect(r, Color("7a1f1a"))
	draw_rect(r, UiTheme.YELLOW, false, 1.5)
	_text(s, c + Vector2(0, 2), fs, UiTheme.CREAM)

func _text(s: String, c: Vector2, fs: int, col: Color, outline := true) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if outline:
		draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
