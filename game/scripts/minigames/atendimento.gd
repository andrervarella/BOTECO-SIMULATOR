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

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new(); bg.color = Color(0.06, 0.05, 0.05, 0.85); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 30; panel.offset_right = -30; panel.offset_top = 16; panel.offset_bottom = -16
	add_child(panel)
	var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_CENTER; panel.add_child(v)
	var t := UiTheme.label("BALCÃO DO OSVALDO — Sexta, fim de tarde", 16, UiTheme.YELLOW)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	info_l = UiTheme.label("", 11); info_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(info_l)
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(h)
	portrait = TextureRect.new(); portrait.custom_minimum_size = Vector2(80, 80)
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	h.add_child(portrait)
	var vv := VBoxContainer.new(); h.add_child(vv)
	who_l = UiTheme.label("", 14, UiTheme.YELLOW); vv.add_child(who_l)
	said_l = UiTheme.label("", 15); said_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	said_l.custom_minimum_size = Vector2(300, 40); vv.add_child(said_l)
	bar = ProgressBar.new(); bar.show_percentage = false; bar.custom_minimum_size = Vector2(300, 10)
	bar.add_theme_stylebox_override("fill", UiTheme.box(UiTheme.ORANGE, UiTheme.ORANGE, 0, 3, 1.0))
	vv.add_child(bar)
	vv.add_child(UiTheme.label("Paciência do freguês", 10, Color(UiTheme.CREAM, 0.6)))
	react_l = UiTheme.label("", 13, UiTheme.GREEN); react_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(react_l)
	var bh := HBoxContainer.new(); bh.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(bh)
	for k in ITEMS:
		var b := Button.new()
		b.text = "%s\n%s" % [ITEMS[k][0], GS.brl(ITEMS[k][1])]
		b.custom_minimum_size = Vector2(96, 52)
		var key: String = k
		b.pressed.connect(func(): _serve(key))
		bh.add_child(b); btns.append(b)
	queue = ORDERS.duplicate()
	queue.shuffle()
	queue = queue.slice(0, 5)
	time_max = 5.0 + 0.6 * paciencia
	_next()

func _next() -> void:
	if idx >= queue.size():
		busy = true
		for b in btns: b.disabled = true
		said_l.text = "Fim do movimento! %d de %d acertos. %s no caixa." % [ok, queue.size(), GS.brl(money)]
		await get_tree().create_timer(1.6).timeout
		finished.emit({"ok": ok, "total": queue.size(), "money": money})
		return
	var o: Array = queue[idx]
	portrait.texture = load("res://assets/portraits/%s.png" % o[0])
	who_l.text = GS.NAMES[o[0]]
	said_l.text = "\"%s\"" % o[2]
	time_left = time_max
	busy = false
	if autoplay:
		get_tree().create_timer(0.5).timeout.connect(func(): _serve(o[1] if randf() < 0.75 else "pinga"))
	info_l.text = "Pedido %d de %d  •  Acertos %d  •  Caixa %s" % [idx + 1, queue.size(), ok, GS.brl(money)]

func _process(delta: float) -> void:
	if busy:
		return
	time_left -= delta
	bar.max_value = time_max; bar.value = maxf(0, time_left)
	if time_left <= 0:
		busy = true
		react_l.add_theme_color_override("font_color", UiTheme.RED)
		react_l.text = "Demorou! O freguês foi pegar sozinho e não pagou."
		Sfx.play("fracasso", -10)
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
		money += ITEMS[k][1]
		react_l.add_theme_color_override("font_color", UiTheme.GREEN)
		react_l.text = "Certinho! +%s" % GS.brl(ITEMS[k][1])
		Sfx.play("garrafa" if k in ["cerveja", "pinga"] else "moedas", -6)
	else:
		react_l.add_theme_color_override("font_color", UiTheme.RED)
		react_l.text = WRONG[randi() % WRONG.size()]
		Sfx.play("soco_mesa", -8)
	idx += 1
	await get_tree().create_timer(0.9).timeout
	react_l.text = ""
	_next()
