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

static func make() -> Theme:
	var t := Theme.new()
	t.default_font_size = 13
	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.8))
	t.set_constant("outline_size", "Label", 0)
	t.set_stylebox("panel", "Panel", box())
	t.set_stylebox("panel", "PanelContainer", box())
	t.set_stylebox("normal", "Button", box(BG2, CREAM, 2, 6))
	t.set_stylebox("hover", "Button", box(Color("3d322b"), YELLOW, 2, 6))
	t.set_stylebox("pressed", "Button", box(Color("4a3c32"), YELLOW, 3, 6))
	t.set_stylebox("focus", "Button", box(Color("3d322b"), YELLOW, 2, 6, 0.0))
	t.set_stylebox("disabled", "Button", box(Color("1a1613"), Color("6a5a4a"), 2, 6))
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", YELLOW)
	t.set_color("font_pressed_color", "Button", YELLOW)
	t.set_color("font_disabled_color", "Button", Color("7a6a5a"))
	t.set_font_size("font_size", "Button", 13)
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
