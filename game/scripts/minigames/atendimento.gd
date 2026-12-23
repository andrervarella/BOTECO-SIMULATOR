extends Control
## Atendimento no balcão: cada freguês pede em gíria; toque no item certo antes da paciência acabar.

signal finished(result: Dictionary)

const ITEMS := {
	"cerveja": ["Cerveja", 9.0], "pinga": ["Pinga", 5.0], "torresmo": ["Torresmo", 12.0],
	"cafe": ["Café", 3.0], "coxinha": ["Coxinha", 7.0],
}
const ORDERS := [
	["genivaldo", "pinga", "Me vê uma branquinha... pra alma."],
	["gumercindo", "cerveja", "Bah, tchê! Uma loira bem gelada!"],
	["firmino", "cafe", "Um pretinho. Forte que nem minha paciência."],
	["naldo", "torresmo", "Um crocante de porco pra aquecer a voz."],
	["nelsinho", "coxinha", "Uma de frango com catupiry... e anota aí."],
	["tonhao", "cerveja", "Uma gelada, Osvaldo. Pelo amor de Deus."],
]
const WRONG := ["Eu pedi isso? Eu tenho cara de quem pede isso?", "Errou, Osvaldo! Tá ficando velho!", "Leva de volta, isso aí é pro vizinho.", "Hã? Tá surdo?"]

var cseq := 0
var cseq_t := 9.0
var paciencia := 2
var queue := []
var idx := 0
var ok := 0
var money := 0.0
var time_left := 0.0
var time_max := 6.0
var busy := false
var portrait: TextureRect
var who_l: Label
var said_l: Label
var bar: ProgressBar
var info_l: Label
var react_l: Label
var btns := []
var autoplay := false

func _init(p_pac: int) -> void:
	paciencia = p_pac

var _bg: Texture2D
var _cli: Texture2D
var _cli_pid := ""
var _t := 0.0
var _hop := 0.0
const BG_BALCAO := 300.0     # topo do balcão no cenário balcao_bg.png (688x384)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bg = load("res://assets/ui/minigames/balcao_bg.png")
	# HUD: título e placar na faixa de cima
	var top := VBoxContainer.new(); top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 2; top.add_theme_constant_override("separation", 0); add_child(top)
	var t := UiTheme.label("BALCÃO DO OSVALDO", 16, UiTheme.YELLOW, 4)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; top.add_child(t)
	info_l = UiTheme.label("", 11, UiTheme.CREAM, 4); info_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; top.add_child(info_l)
	# reação no meio da tela
	react_l = UiTheme.label("", 15, UiTheme.GREEN, 5); react_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	react_l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); react_l.offset_top = -118; react_l.offset_bottom = -92
	react_l.offset_left = -300; react_l.offset_right = 300; add_child(react_l)
	# compatibilidade com o resto do código (texto vai no balão desenhado)
	who_l = Label.new(); said_l = Label.new(); portrait = TextureRect.new()
	bar = ProgressBar.new(); bar.visible = false; add_child(bar)
	# os itens ficam em cima do balcão, cada um com seu desenho e preço
	var bh := HBoxContainer.new(); bh.alignment = BoxContainer.ALIGNMENT_CENTER
	bh.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); bh.offset_top = -86; bh.offset_bottom = -4
	bh.add_theme_constant_override("separation", 8); add_child(bh)
	for k in ITEMS:
		var b := Button.new()
		b.text = GS.brl(ITEMS[k][1])
		b.tooltip_text = ITEMS[k][0]
		b.icon = load("res://assets/ui/minigames/itens/%s.png" % k)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.custom_minimum_size = Vector2(78, 80)
		UiTheme.relevo(b, UiTheme.B_CREME, 6, 5, 6, 8)   # vitrine: o item em cima do creme, preço escuro
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_constant_override("icon_max_width", 48)
		b.focus_mode = Control.FOCUS_NONE
		var key: String = k
		b.pressed.connect(func(): _serve(key))
		bh.add_child(b); btns.append(b)
	queue = ORDERS.duplicate()
	queue.shuffle()
	queue = queue.slice(0, 5)
	time_max = maxf(3.0, 5.0 + 0.6 * paciencia - 0.8 * float(GS.f("mg_handicap", 0.0)))
	_next()

func _draw() -> void:
	var W := size.x; var H := size.y
	if _bg == null: return
	var kk: Array = MgUi.cover(self, _bg, W, H)
	var k: float = kk[0]; var off: Vector2 = kk[1]
	var balcao_y := off.y + BG_BALCAO * k
	# o freguês, de pé do outro lado do balcão
	if _cli:
		var sc := clampf((balcao_y - 150.0) / 50.0, 2.4, 3.5)
		var dw := 64.0 * sc
		var hop := -absf(sin(_hop * 10.0)) * 8.0 * minf(_hop, 1.0)
		var r := Rect2(W / 2 - dw / 2, balcao_y - 50.0 * sc + hop, dw, dw)
		draw_texture_rect_region(_cli, r, Rect2(0, 0, 64, 64))
	# o balcão desenhado por cima (o freguês fica atrás dele)
	var src := Rect2(0, BG_BALCAO, _bg.get_width(), _bg.get_height() - BG_BALCAO)
	draw_texture_rect_region(_bg, Rect2(off.x, balcao_y, _bg.get_width() * k, src.size.y * k), src)
	MgUi.faixa(self, 0, 46, W)
	# balão com o pedido e a paciência do freguês
	if _cli and said_l.text != "":
		var sc2 := clampf((balcao_y - 150.0) / 50.0, 2.4, 3.5)
		var head := Vector2(W / 2 + 18 * sc2, balcao_y - 50.0 * sc2 + 4)
		var pw := 120.0; var pr := Rect2(head.x - pw / 2, head.y - 4, pw, 7)
		MgUi.balao(self, head + Vector2(0, -8), "%s: %s" % [who_l.text, said_l.text], minf(300.0, W * 0.4), 13)
		draw_rect(pr.grow(1), Color(0, 0, 0, 0.7))
		var frac := clampf(time_left / time_max, 0.0, 1.0)
		draw_rect(Rect2(pr.position, Vector2(pw * frac, 7)), UiTheme.GREEN.lerp(UiTheme.RED, 1.0 - frac))
	MgUi.combo(self, Vector2(size.x / 2, size.y * 0.42), cseq, cseq_t)

func _next() -> void:
	if idx >= queue.size():
		busy = true
		for b in btns: b.disabled = true
		said_l.text = "Fim do movimento! %d de %d acertos. %s no caixa." % [ok, queue.size(), GS.brl(money)]
		await get_tree().create_timer(1.6).timeout
		finished.emit({"ok": ok, "total": queue.size(), "money": money})
		return
	var o: Array = queue[idx]
	_cli = load("res://assets/chars/%s.png" % o[0]); _cli_pid = o[0]; _hop = 0.0
	if not autoplay or GS.demo: Sfx.say(o[0], "pede")
	who_l.text = GS.NAMES[o[0]]
	said_l.text = "\"%s\"" % o[2]
	time_left = time_max
	busy = false
	if autoplay:
		get_tree().create_timer(1.6 if GS.demo else 0.5).timeout.connect(func(): _serve(o[1] if randf() < 0.75 else "pinga"))
	info_l.text = "Pedido %d de %d  •  Acertos %d  •  Caixa %s" % [idx + 1, queue.size(), ok, GS.brl(money)]

func _process(delta: float) -> void:
	_t += delta; _hop += delta; cseq_t += delta
	queue_redraw()
	if busy:
		return
	time_left -= delta
	bar.max_value = time_max; bar.value = maxf(0, time_left)
	if time_left <= 0:
		busy = true
		react_l.add_theme_color_override("font_color", UiTheme.RED)
		react_l.text = "Demorou! O freguês foi pegar sozinho e não pagou."
		Sfx.play("fracasso", -10)
		cseq = 0
		idx += 1
		await get_tree().create_timer(1.1).timeout
		react_l.text = ""
		_next()

func _serve(k: String) -> void:
	if busy:
		return
	busy = true
	var o: Array = queue[idx]
	if k == o[1]:
		ok += 1
		cseq += 1; cseq_t = 0.0
		if cseq >= 2: Sfx.play("combo", -6)
		money += ITEMS[k][1]
		react_l.add_theme_color_override("font_color", UiTheme.GREEN)
		react_l.text = "Certinho! +%s" % GS.brl(ITEMS[k][1])
		Sfx.play("garrafa" if k in ["cerveja", "pinga"] else "moedas", -6)
	else:
		react_l.add_theme_color_override("font_color", UiTheme.RED)
		react_l.text = WRONG[randi() % WRONG.size()]
		Sfx.play("soco_mesa", -8)
		cseq = 0
	idx += 1
	await get_tree().create_timer(0.9).timeout
	react_l.text = ""
	_next()
