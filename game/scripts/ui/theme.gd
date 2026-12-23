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

# --- Cores dos botões em relevo. Cor = função, nunca "resposta certa": as escolhas de diálogo são todas iguais.
const B_PADRAO := Color("e8982c")   # âmbar: botão comum
const B_OK := Color("4fa83d")       # verde: começar / continuar / confirmar
const B_MENU := Color("2f86c4")     # azul: menu e navegação
const B_PERIGO := Color("cf4632")   # vermelho: ação forte
const B_CREME := Color("f6e6c4")    # creme: texto comprido (escolhas), letra escura
const B_OFF := Color("6e6257")
const TINTA := Color("3a2012")      # letra escura sobre creme

## Aplica o relevo num botão. Creme leva letra escura; as outras, letra branca com contorno.
static func relevo(b: Button, cor := B_PADRAO, cl := 12.0, ct := 6.0, cr := 12.0, cb := 9.0, raio := 9) -> void:
	b.add_theme_stylebox_override("normal", RelevoBox.novo(cor, false, false, cl, ct, cr, cb, raio))
	b.add_theme_stylebox_override("hover", RelevoBox.novo(cor.lightened(0.12), false, false, cl, ct, cr, cb, raio))
	b.add_theme_stylebox_override("focus", anel_foco(raio))
	b.add_theme_stylebox_override("pressed", RelevoBox.novo(cor, true, false, cl, ct, cr, cb, raio))
	b.add_theme_stylebox_override("disabled", RelevoBox.novo(B_OFF, false, true, cl, ct, cr, cb, raio))
	var claro := cor.get_luminance() > 0.7
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, TINTA if claro else Color.WHITE)
	b.add_theme_constant_override("outline_size", 0 if claro else 5)
	if claro and body_font() != null: b.add_theme_font_override("font", body_font())
	if not claro: b.add_theme_color_override("font_outline_color", cor.darkened(0.7))

## Anel amarelo de quem joga no teclado (no celular não aparece nas escolhas).
static func anel_foco(raio := 9) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.draw_center = false
	s.border_color = YELLOW; s.set_border_width_all(2); s.set_corner_radius_all(raio + 2); s.set_expand_margin_all(2)
	return s

## Botão desenhado à mão nos minigames, no mesmo relevo (com o texto centralizado na face).
static func desenha_botao(ci: CanvasItem, r: Rect2, txt: String, cor: Color, fs := 16, off := false) -> void:
	RelevoBox.novo(B_OFF if off else cor, false, off).draw(ci.get_canvas_item(), r)
	var f := title_font() if title_font() != null else ThemeDB.fallback_font
	while fs > 11 and f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x - 16: fs -= 1
	var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := Vector2(r.position.x + (r.size.x - w) / 2, r.position.y + (r.size.y - 5) / 2 + fs * 0.36)
	ci.draw_string_outline(f, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, (B_OFF if off else cor).darkened(0.7))
	ci.draw_string(f, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("c9bcab") if off else Color.WHITE)

static func btn_styles(b: Button, cl := 12.0, ct := 6.0, cr := 12.0, cb := 8.0) -> void:
	relevo(b, B_CREME, cl, ct, cr, cb)

static var _body_font: Font = null
static func body_font() -> Font:
	if _body_font == null and ResourceLoader.exists("res://assets/fonts/Nunito-ExtraBold.ttf"):
		var f: FontFile = load("res://assets/fonts/Nunito-ExtraBold.ttf")
		f.fallbacks = [ThemeDB.fallback_font]   # símbolo que a Nunito não tem cai na fonte antiga
		_body_font = f
	return _body_font

## Liga a letra grossa e arredondada no jogo todo (inclusive nos minigames, que desenham com ThemeDB.fallback_font).
static func liga_fonte() -> void:
	var f := body_font()
	if f != null and ThemeDB.fallback_font != f: ThemeDB.fallback_font = f

static func make() -> Theme:
	var t := Theme.new()
	t.default_font_size = 14
	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.8))
	t.set_constant("outline_size", "Label", 0)
	t.set_stylebox("panel", "Panel", tex("panel", 12, 12, 10, 12, 10))
	t.set_stylebox("panel", "PanelContainer", tex("panel", 12, 12, 10, 12, 10))
	t.set_stylebox("normal", "Button", RelevoBox.novo(B_PADRAO, false, false, 12, 6, 12, 9))
	t.set_stylebox("hover", "Button", RelevoBox.novo(B_PADRAO.lightened(0.12), false, false, 12, 6, 12, 9))
	t.set_stylebox("pressed", "Button", RelevoBox.novo(B_PADRAO, true, false, 12, 6, 12, 9))
	t.set_stylebox("focus", "Button", anel_foco())
	t.set_stylebox("disabled", "Button", RelevoBox.novo(B_OFF, false, true, 12, 6, 12, 9))
	if body_font() != null: t.default_font = body_font()
	if title_font() != null:
		t.set_font("font", "Button", title_font())
	t.set_color("font_color", "Button", Color.WHITE)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color("c9bcab"))
	t.set_font_size("font_size", "Button", 15)
	t.set_color("font_outline_color", "Button", Color("4a2508"))
	t.set_constant("outline_size", "Button", 5)
	var pb_bg := box(Color("120f0d"), Color("5a4a3a"), 1, 3)
	pb_bg.content_margin_top = 0; pb_bg.content_margin_bottom = 0
	var pb_fill := box(BLUE, BLUE, 0, 3, 1.0)
	t.set_stylebox("background", "ProgressBar", pb_bg)
	t.set_stylebox("fill", "ProgressBar", pb_fill)
	t.set_constant("separation", "VBoxContainer", 4)
	t.set_constant("separation", "HBoxContainer", 6)
	return t

static func label(text: String, size := 13, color := CREAM, outline := 0) -> Label:
	size = maxi(size, 13)   # nada menor que 13: no celular não se lê (pedido do André, 23/12)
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

## Separa a tirada final da piada: ["o que aconteceu", "a frase que arremata"]. Sem corte seguro devolve ["texto", ""].
static func arremate(text: String) -> Array:
	var melhor := -1
	for i in range(text.length() - 2, 18, -1):
		if text[i] in [".", "!", "?"] and text[i + 1] == " " and text.length() - i > 12 and text.length() - i < 112:
			var fim := text.substr(i + 2)
			var pre := text.left(i + 1)
			if fim.count("'") % 2 == 0 and fim.count("\"") % 2 == 0 and fim.count("(") == fim.count(")") and not pre.ends_with("..."):
				melhor = i; break
	if melhor < 0: return [text, ""]
	return [text.left(melhor + 1), text.substr(melhor + 2)]

static func tag_color(tag: String) -> Color:
	match tag:
		"DUVIDO!": return RED
		"BOTA PILHA": return ORANGE
		"METE O LOUCO": return PURPLE
		"HONESTO": return GREEN
	return YELLOW
