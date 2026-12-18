extends RefCounted
class_name UiTheme
## Paleta e estilos (docs/UI-UX.md): carvão #211C19, creme #F4E6CB, amarelo #F2B840,
## verde #71BC75, vermelho #D95C48, azul #54A8CE.

const BG := Color("211c19")
const BG2 := Color("2e2621")
const CREAM := Color("f4e6cb")
const YELLOW := Color("f2b840")
const GREEN := Color("71bc75")
const RED := Color("d95c48")
const BLUE := Color("54a8ce")
const ORANGE := Color("e8823a")
const PURPLE := Color("a86ad0")

static func box(bg := BG, border := CREAM, bw := 2, radius := 6, alpha := 0.94) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(bg, alpha)
	s.border_color = Color(border, 0.85)
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 8; s.content_margin_right = 8
	s.content_margin_top = 4; s.content_margin_bottom = 4
	return s

static var _title_font: Font = null
static func title_font() -> Font:
	if _title_font == null and ResourceLoader.exists("res://assets/fonts/LilitaOne-Regular.ttf"):
		_title_font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	return _title_font

## Botão com cara de placa de boteco: fundo escuro, borda grossa, "degrau" embaixo e sombra.
static func btn_box(bg: Color, border: Color, step := 4, pressed := false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.border_width_bottom = 2 if pressed else step
	s.set_corner_radius_all(5)
	s.shadow_color = Color(0, 0, 0, 0.55)
	s.shadow_size = 0 if pressed else 3
	s.shadow_offset = Vector2(0, 2)
	s.content_margin_left = 12; s.content_margin_right = 12
	s.content_margin_top = 5 + (2 if pressed else 0); s.content_margin_bottom = 5
	return s

## Moldura de madeira no estilo da placa do logo (9-patch em assets/ui/frames).
## m = borda que não estica; o PNG tem 2px de sombra embutida embaixo/à direita.
static func tex(name: String, m := 7, cl := 12.0, ct := 6.0, cr := 12.0, cb := 6.0) -> StyleBox:
	var path := "res://assets/ui/frames/%s.png" % name
	if not ResourceLoader.exists(path):
		return box()
	var s := StyleBoxTexture.new()
	s.texture = load(path)
	s.texture_margin_left = m; s.texture_margin_top = m
	s.texture_margin_right = m + 2; s.texture_margin_bottom = m + 2
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	s.content_margin_left = cl; s.content_margin_top = ct
	s.content_margin_right = cr; s.content_margin_bottom = cb
	return s

static func btn_styles(b: Button, cl := 12.0, ct := 6.0, cr := 12.0, cb := 8.0) -> void:
	b.add_theme_stylebox_override("normal", tex("btn", 7, cl, ct, cr, cb))
	b.add_theme_stylebox_override("hover", tex("btn_hi", 7, cl, ct, cr, cb))
	b.add_theme_stylebox_override("focus", tex("btn_hi", 7, cl, ct, cr, cb))
	b.add_theme_stylebox_override("pressed", tex("btn_press", 7, cl, ct + 1, cr, cb - 1))
	b.add_theme_stylebox_override("disabled", tex("btn_off", 7, cl, ct, cr, cb))

static func make() -> Theme:
	var t := Theme.new()
	t.default_font_size = 13
	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.8))
	t.set_constant("outline_size", "Label", 0)
	t.set_stylebox("panel", "Panel", tex("panel", 12, 12, 10, 12, 10))
	t.set_stylebox("panel", "PanelContainer", tex("panel", 12, 12, 10, 12, 10))
	t.set_stylebox("normal", "Button", tex("btn", 7, 12, 6, 12, 8))
	t.set_stylebox("hover", "Button", tex("btn_hi", 7, 12, 6, 12, 8))
	t.set_stylebox("pressed", "Button", tex("btn_press", 7, 12, 7, 12, 7))
	t.set_stylebox("focus", "Button", tex("btn_hi", 7, 12, 6, 12, 8))
	t.set_stylebox("disabled", "Button", tex("btn_off", 7, 12, 6, 12, 8))
	t.set_color("font_focus_color", "Button", YELLOW)
	if title_font() != null:
		t.set_font("font", "Button", title_font())
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", YELLOW)
	t.set_color("font_pressed_color", "Button", YELLOW)
	t.set_color("font_disabled_color", "Button", Color("7a6a5a"))
	t.set_font_size("font_size", "Button", 15)
	t.set_color("font_outline_color", "Button", Color(0, 0, 0, 0.85))
	t.set_constant("outline_size", "Button", 3)
	var pb_bg := box(Color("120f0d"), Color("5a4a3a"), 1, 3)
	pb_bg.content_margin_top = 0; pb_bg.content_margin_bottom = 0
	var pb_fill := box(BLUE, BLUE, 0, 3, 1.0)
	t.set_stylebox("background", "ProgressBar", pb_bg)
	t.set_stylebox("fill", "ProgressBar", pb_fill)
	t.set_constant("separation", "VBoxContainer", 4)
	t.set_constant("separation", "HBoxContainer", 6)
	return t

static func label(text: String, size := 13, color := CREAM, outline := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if size >= 18 and title_font() != null:
		l.add_theme_font_override("font", title_font())
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	return l

static func tag_color(tag: String) -> Color:
	match tag:
		"DUVIDO!": return RED
		"BOTA PILHA": return ORANGE
		"METE O LOUCO": return PURPLE
		"HONESTO": return GREEN
	return YELLOW
