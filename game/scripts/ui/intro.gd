extends Control
## Abertura do jogo: (web) TOQUE PARA COMEÇAR → vinheta oficial AV Games (vídeo do PROTOCOLO ZERO, sem mexer)
## + texto legal do Boteco → vídeo de abertura do jogo → sinal `done` (o menu mostra a tela de START).
## Um toque pula a etapa atual (só depois de um instante, para o mesmo toque não pular duas vezes).

signal done

const AV_VIDEO := "res://assets/video/av_intro.ogv"
const AV_STILL := "res://assets/ui/av_intro_fim.webp"
const AV_TEXT := "res://assets/ui/av_intro_texto.webp"
## Abertura do jogo SEM vídeo (pedido do André, 19/12: o vídeo deixava o jogo pesado): 4 imagens com narração curta.
const SLIDES := [
	["res://assets/ui/title_keyart.png", "Boteco Simulator. Puro suco do Brasil.", "n1"],
	["res://assets/ui/title_keyart.png", "Um RPG da vida real brasileira. Pra quem jogava no fliperama... e hoje paga boleto.", "n2"],
	["res://assets/ui/capitulos/cap1_largado.png", "Esse é o Adilson. A mulher largou dele... e ficou com tudo.", "n3"],
	["res://assets/ui/capitulos/cap2_bico.png", "Sobrou uma mala e uma bicicleta. Agora é recomeçar a vida... e correr atrás.", "n4"]]
var _slide := -1
var _img: TextureRect
var _cap: Label
var _nar: AudioStreamPlayer

var _stage := ""
var _t0 := 0
var _vp: VideoStreamPlayer
var _still: TextureRect
var _text: TextureRect
var _hint: Label
var _finished := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new(); bg.color = Color.BLACK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var arc := AspectRatioContainer.new()
	arc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); arc.ratio = 16.0 / 9.0
	arc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(arc)
	_vp = VideoStreamPlayer.new(); _vp.expand = true; _vp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arc.add_child(_vp)
	_still = _full(AV_STILL); _still.visible = false
	_text = _full(AV_TEXT); _text.modulate.a = 0.0
	_hint = UiTheme.label(Pc.t("toque para pular"), 10, Color(1, 1, 1, 0.55), 2)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 8)
	_hint.visible = false
	add_child(_hint)
	_vp.finished.connect(_next)
	if OS.has_feature("web"):
		_tap_screen()            # o navegador só libera som depois de um toque
	else:
		_play_av()


func _full(path: String) -> TextureRect:
	var tr := TextureRect.new()
	if ResourceLoader.exists(path): tr.texture = load(path)
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tr)
	return tr


func _tap_screen() -> void:
	_stage = "tap"
	var l := UiTheme.label(Pc.t("TOQUE PARA COMEÇAR"), 20, UiTheme.CREAM, 3)
	l.name = "tap"
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if GS.demo_jogo:      # demo: quem abriu o link vê a arte do jogo, não uma tela preta
		var capa := _full("res://assets/ui/title_keyart.png")
		capa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; capa.name = "capa"
		l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); l.offset_top = -76; l.offset_bottom = -18
		l.add_theme_font_size_override("font_size", 26)
	add_child(l)
	var tw := l.create_tween().set_loops()
	tw.tween_property(l, "modulate:a", 0.35, 0.9); tw.tween_property(l, "modulate:a", 1.0, 0.9)


func _gui_input(ev: InputEvent) -> void:
	var tap: bool = (ev is InputEventScreenTouch or ev is InputEventMouseButton) and ev.is_pressed()
	if not tap: return
	accept_event()
	if _stage == "tap":
		var l := get_node_or_null("tap")
		if l: l.queue_free()
		var capa := get_node_or_null("capa")
		if capa: capa.queue_free()
		load("res://scripts/demo.gd").marca("jogou")      # contador da demo
		_play_av()
		return
	if Time.get_ticks_msec() - _t0 > 400:
		_next()


func _unhandled_key_input(ev: InputEvent) -> void:
	if ev.is_pressed() and _stage != "tap" and Time.get_ticks_msec() - _t0 > 400:
		_next()


func _play_av() -> void:
	_stage = "av"; _t0 = Time.get_ticks_msec()
	var s := load(AV_VIDEO) as VideoStream
	if s == null:
		_av_text(); return
	_vp.stream = s; _vp.visible = true; _vp.play()
	_guard(9.0, "av")


func _av_text() -> void:
	_stage = "avtext"; _t0 = Time.get_ticks_msec()
	_vp.stop(); _vp.visible = false
	_still.visible = true
	var tw := create_tween()
	tw.tween_property(_text, "modulate:a", 1.0, 0.5)
	tw.tween_interval(2.4)
	tw.tween_callback(func(): if _stage == "avtext": _next())


func _play_game() -> void:
	_stage = "game"; _t0 = Time.get_ticks_msec()
	_still.visible = false; _text.visible = false
	_vp.stop(); _vp.stream = null; _vp.visible = false      # libera o vídeo da vinheta da memória
	_img = TextureRect.new()
	_img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_img)
	var faixa := ColorRect.new(); faixa.color = Color(0.05, 0.03, 0.02, 0.72); faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); faixa.offset_top = -64
	add_child(faixa)
	_cap = UiTheme.label("", 15, UiTheme.CREAM, 3)
	_cap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _cap.offset_top = -60; _cap.offset_left = 20; _cap.offset_right = -20
	_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_cap)
	_nar = AudioStreamPlayer.new(); add_child(_nar)
	move_child(_hint, get_child_count() - 1)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 8)
	_hint.visible = true
	Sfx.music("bar")
	_proximo_slide()


func _proximo_slide() -> void:
	_slide += 1
	if _slide >= SLIDES.size():
		_end(); return
	_t0 = Time.get_ticks_msec()
	var sl: Array = SLIDES[_slide]
	if ResourceLoader.exists(String(sl[0])): _img.texture = load(String(sl[0]))
	_cap.text = String(sl[1])
	_img.modulate.a = 0.0
	create_tween().tween_property(_img, "modulate:a", 1.0, 0.3)
	var dur := 3.5
	var ap := "res://assets/audio/intro/%s.ogg" % String(sl[2])
	if ResourceLoader.exists(ap):
		var st: AudioStream = load(ap)
		_nar.stream = st; _nar.volume_db = -1.0 + Sfx.g("Vozes"); _nar.play()
		dur = st.get_length() + 0.5
	var meu := _slide
	get_tree().create_timer(dur).timeout.connect(func(): if _stage == "game" and _slide == meu: _proximo_slide())


func _guard(sec: float, st: String) -> void:
	get_tree().create_timer(sec).timeout.connect(func(): if _stage == st: _next())


func _next() -> void:
	match _stage:
		"av": _av_text()
		"avtext": _play_game()
		"game": _proximo_slide()


func _end() -> void:
	if _finished: return
	_finished = true
	_stage = "end"
	_vp.stop()
	if _nar: _nar.stop()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func():
		done.emit()
		queue_free())
