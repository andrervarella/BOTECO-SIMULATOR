extends Control
## FUJA DO BRUTÃO: o namorado da Sandra Furacão (segurança, 1,98 m) ouviu a dedicatória na Bira FM
## e veio atrás do Adilson no bar. Quatro esconderijos; a cada rodada o Brutão fareja um deles e vai até lá.
## Toque num esconderijo para mudar de lugar antes que ele chegue. Nas últimas rodadas ele muda de ideia no meio.
## Pego = desfecho de vergonha (sem violência). Sobreviveu às rodadas = fuga do século.
## Cenário e caçador em pixel art do PixelLab; os esconderijos são as coisas de verdade do cenário.

signal finished(result: Dictionary)

var SPOTS := ["Freezer", "Mesa de sinuca", "Engradados", "Banheiro"]
var hunter := "BRUTÃO"
var titulo := "FUJA DO BRUTÃO!"
var intro := "O namorado da Sandra é segurança e ouviu a rádio. Toque num esconderijo para trocar de lugar antes que ele chegue."
var hunter_cor := Color("15151a")
# cenário (PixelLab) e onde fica cada esconderijo na imagem 688x384
var bg_path := "res://assets/ui/minigames/fuga_bg1.png"
var sprite_path := "res://assets/ui/minigames/fuga_brutao.png"
var spot_rects: Array = [Rect2(36, 222, 146, 104), Rect2(206, 228, 196, 84), Rect2(422, 104, 122, 206), Rect2(576, 124, 82, 184)]
var chao := 352.0
var _bg: Texture2D
var _spr: Texture2D
var _k := 1.0
var _off := Vector2.ZERO
var _dir := 0             # 0 parado (de frente), 1 direita, -1 esquerda
var _anim := 0.0
var PIADAS := {
	"Freezer": "Tá gelado aqui... igual o coração da Sandra.",
	"Mesa de sinuca": "Debaixo da mesa. Cheiro de giz e de chulé.",
	"Engradados": "Atrás dos engradados. Vazio, que nem o seu bolso.",
	"Banheiro": "No banheiro do bar. Pior que apanhar.",
}
var FALAS := ["CADÊ O MAGRELO DA DEDICATÓRIA?!", "Sinto cheiro de perfume barato...", "SAI DAÍ, ADILSON!", "Eu sou segurança, eu acho qualquer um!"]

var rounds := 5
var rnd := 0
var me := 0                 # esconderijo do Adilson
var target := 0             # onde o Brutão vai olhar
var fake_to := -1           # mudança de ideia no meio do caminho
var brutao_x := 0.0
var from_x := 0.0
var t := 0.0
var dur := 2.4
var phase := "intro"        # intro, walk, check, end
var msg := ""
var sub := ""
var done := false
var autoplay := false
var _auto_t := 0.0
var _font: Font
var _boxes: Array = []
var _shake := 0.0
var _por: Texture2D
# uma ajuda do bar por partida: alguém distrai o caçador e ele vai pro lugar errado
var distrai_usado := false
var distrai_txt := "O Firmino gritou TRUCO! e o caçador olhou pro lado errado."
var _btn := Rect2()
var _pulo := 0.0           # o Adilson dá um pulinho quando troca de lugar
var _perto := 0.0          # 0..1: o quanto o caçador está chegando em você

## Mesma brincadeira com outro caçador (ex.: o sargento da pensão). cfg: hunter, titulo, intro, spots, piadas, falas, cor.
func _init(cfg := {}) -> void:
	if cfg.is_empty(): return
	hunter = cfg.get("hunter", hunter); titulo = cfg.get("titulo", titulo); intro = cfg.get("intro", intro)
	SPOTS = cfg.get("spots", SPOTS); PIADAS = cfg.get("piadas", PIADAS); FALAS = cfg.get("falas", FALAS)
	hunter_cor = cfg.get("cor", hunter_cor)
	bg_path = cfg.get("bg", bg_path); sprite_path = cfg.get("sprite", sprite_path)
	spot_rects = cfg.get("spot_rects", spot_rects); chao = cfg.get("chao", chao)
	distrai_txt = cfg.get("distrai", distrai_txt)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	if ResourceLoader.exists("res://assets/chars/adilson.png"):
		var at := AtlasTexture.new(); at.atlas = load("res://assets/chars/adilson.png"); at.region = Rect2(0, 0, 64, 64)
		_por = at
	if ResourceLoader.exists(bg_path): _bg = load(bg_path)
	if ResourceLoader.exists(sprite_path): _spr = load(sprite_path)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	await get_tree().process_frame
	_layout()
	resized.connect(_relayout)
	me = randi() % SPOTS.size()
	brutao_x = size.x + 40
	msg = titulo
	sub = intro
	Sfx.play("porta", -4)
	await get_tree().create_timer(2.6).timeout
	_new_round()

func _layout() -> void:
	_boxes = []
	var W := size.x; var H := size.y
	_lay_w = W
	_btn = Rect2(W - 150, 86, 138, 36)
	if _bg:
		_k = maxf(W / _bg.get_width(), H / _bg.get_height())
		# preso embaixo: corta o teto (a faixa de texto fica lá) e mostra o chão onde o caçador anda
		_off = Vector2((W - _bg.get_width() * _k) / 2.0, H - _bg.get_height() * _k)
	for r in spot_rects:
		var rr: Rect2 = r
		_boxes.append(Rect2(_off + rr.position * _k, rr.size * _k))

## A tela mudou de tamanho (tela cheia, virar o celular): refaz as áreas de toque no lugar certo.
func _relayout() -> void:
	var rel := brutao_x
	var w0 := _lay_w
	_layout()
	if w0 > 1.0: brutao_x = rel * size.x / w0; from_x = from_x * size.x / w0
	queue_redraw()

var _lay_w := 0.0
func _cx(i: int) -> float:
	return _boxes[i].get_center().x

func _new_round() -> void:
	rnd += 1
	if rnd > rounds:
		_end(true); return
	phase = "walk"; t = 0.0; _dir = 0
	dur = maxf(1.25, 2.4 - 0.3 * (rnd - 1))
	# ele quase sempre fareja onde você está: tem que trocar de lugar
	target = me if randf() < 0.75 else (me + 1 + randi() % (SPOTS.size() - 1)) % SPOTS.size()
	fake_to = -1
	if rnd >= 3 and randf() < 0.6:
		fake_to = (target + 1 + randi() % (SPOTS.size() - 1)) % SPOTS.size()
	from_x = brutao_x
	msg = "Rodada %d de %d" % [rnd, rounds]
	sub = FALAS[randi() % FALAS.size()]
	Sfx.play("tombo", -10)

func _cur_target() -> int:
	if fake_to >= 0 and t > dur * 0.5:
		return fake_to
	return target

func _process(delta: float) -> void:
	_shake = maxf(0.0, _shake - delta * 3)
	_pulo = maxf(0.0, _pulo - delta * 4)
	if absf(size.x - _lay_w) > 1.0: _relayout()
	if phase == "walk":
		t += delta
		var tg := _cur_target()
		var k := clampf(t / dur, 0.0, 1.0)
		if fake_to >= 0 and t > dur * 0.5:
			if sub != "Não... ali! ALI!":
				sub = "Não... ali! ALI!"; from_x = brutao_x; Sfx.play("ooh", -8)
			k = clampf((t - dur * 0.5) / (dur * 0.5), 0.0, 1.0)
		var nx := lerpf(from_x, _cx(tg), k * k * (3 - 2 * k))
		_dir = 0 if absf(nx - brutao_x) < 0.15 else (1 if nx > brutao_x else -1)
		_anim += delta * (9.0 if _dir != 0 else 0.0)
		brutao_x = nx
		_perto = (clampf(t / dur, 0.0, 1.0) if tg == me else 0.0)
		if autoplay:
			_auto_t += delta
			if _auto_t > 0.4 and me == tg:
				_auto_t = 0.0
				_go((tg + 1 + randi() % (SPOTS.size() - 1)) % SPOTS.size())
		if t >= dur:
			_check()
	queue_redraw()

func _check() -> void:
	phase = "check"; _dir = 2
	var tg := _cur_target()
	_shake = 1.0
	if tg == me:
		Sfx.play("fracasso", -2)
		msg = "ACHEI!"
		sub = "%s foi direto em: %s. Te achou!" % [hunter.capitalize(), SPOTS[me]]
		await get_tree().create_timer(1.6).timeout
		_end(false)
	else:
		Sfx.play("risada", -6)
		msg = "Ufa!"
		sub = "%s ...e ele olhou no lugar errado." % PIADAS[SPOTS[me]]
		await get_tree().create_timer(1.5).timeout
		_new_round()

func _go(i: int) -> void:
	if phase != "walk" or i == me:
		return
	me = i
	_pulo = 1.0
	Sfx.play("tombo", -12)

## (21/12, gesto) ARRASTA o Adilson de um esconderijo pro outro (tocar no esconderijo também vale).
var _arrasta := false
var _dedo := Vector2.ZERO
func _spot_em(pos: Vector2) -> int:
	for i in _boxes.size():
		if (_boxes[i] as Rect2).grow(6).has_point(pos): return i
	return -1

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and _arrasta:
		_dedo = e.position; accept_event(); return
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	var pos: Vector2 = e.position
	accept_event()
	if e.pressed:
		if _btn.grow(6).has_point(pos):
			_distrai(); return
		var i := _spot_em(pos)
		if i == me and phase == "walk":
			_arrasta = true; _dedo = pos     # pegou o Adilson: arrasta
		elif i >= 0:
			_go(i)
	elif _arrasta:
		_arrasta = false
		var j := _spot_em(pos)
		if j >= 0: _go(j)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode
		if k >= KEY_1 and k <= KEY_4: _go(k - KEY_1)
		elif k == KEY_SPACE: _distrai()
		elif k == KEY_LEFT or k == KEY_A: _go(maxi(0, me - 1))
		elif k == KEY_RIGHT or k == KEY_D: _go(mini(SPOTS.size() - 1, me + 1))

## Ajuda do bar (uma vez): o caçador vai pra um lugar onde você NÃO está.
func _distrai() -> void:
	if distrai_usado or phase != "walk": return
	distrai_usado = true
	fake_to = -1
	target = (me + 1 + randi() % (SPOTS.size() - 1)) % SPOTS.size()
	from_x = brutao_x; t = minf(t, dur * 0.35)
	sub = distrai_txt
	Sfx.play("ooh", -4); Sfx.play("risada", -8)

func _end(win: bool) -> void:
	if done: return
	done = true
	phase = "end"
	finished.emit({"win": win, "rounds": rnd})

# ------------------------------------------------------------------ DESENHO
func _draw() -> void:
	var W := size.x; var H := size.y
	var sh := Vector2(randf_range(-3, 3), randf_range(-2, 2)) * _shake
	draw_rect(Rect2(0, 0, W, H), Color("14100e"))
	if _bg:
		draw_texture_rect(_bg, Rect2(_off + sh, Vector2(_bg.get_width(), _bg.get_height()) * _k), false, Color(0.82, 0.8, 0.78))
	else:
		draw_rect(Rect2(0, 0, W, H), Color("1c1512"))
	var tt := Time.get_ticks_msec() / 1000.0
	# esconderijos: contorno discreto; o que o caçador farejou pisca vermelho
	for i in _boxes.size():
		var r: Rect2 = (_boxes[i] as Rect2)
		r.position += sh
		var hot: bool = phase == "walk" and i == _cur_target()
		if hot:
			MgUi.glow_rect(self, r, UiTheme.RED, tt)
		else:
			draw_rect(r, Color(UiTheme.CREAM, 0.18 + (0.12 if i == me else 0.0)), false, 2.0)
	# o caçador andando pelo bar (sprite PixelLab), pé no chão do cenário
	_cacador(Vector2(brutao_x, minf(_off.y + chao * _k, H - 34)) + sh)
	# nomes dos esconderijos por cima de tudo (o caçador não tampa)
	for i in _boxes.size():
		var rl: Rect2 = _boxes[i]
		_etiqueta(Vector2(rl.get_center().x, minf(rl.end.y - 26, H - 62)) + sh, "%d  %s" % [i + 1, SPOTS[i]], UiTheme.YELLOW if i == me else UiTheme.CREAM)
	# arrastando: o Adilson agachado vai junto com o dedo
	if _arrasta and _por:
		var ps2 := 110.0
		draw_texture_rect_region(_por, Rect2(_dedo - Vector2(ps2 / 2, ps2 * 0.5), Vector2(ps2, ps2 * 0.62)), Rect2(0, 0, 64, 40))
		var alvo := _spot_em(_dedo)
		if alvo >= 0: draw_rect((_boxes[alvo] as Rect2), UiTheme.YELLOW, false, 4.0)
	# o Adilson espiando de dentro do esconderijo escolhido
	elif me < _boxes.size() and _por:
		var r2: Rect2 = _boxes[me]
		var bob := sin(tt * (5.0 + 9.0 * _perto)) * (3.0 + 3.0 * _perto) - _pulo * 14.0
		var ps := clampf(r2.size.x * 0.95, 96.0, 136.0)
		var pp := Vector2(r2.get_center().x - ps * 0.5, maxf(r2.position.y - ps * 0.12, 96.0) + bob) + sh
		# só a metade de cima do boneco aparece: ele está agachado atrás do esconderijo
		draw_texture_rect_region(_por, Rect2(pp, Vector2(ps, ps * 0.62)), Rect2(0, 0, 64, 40))
		draw_line(pp + Vector2(ps * 0.25, ps * 0.62), pp + Vector2(ps * 0.75, ps * 0.62), Color(0, 0, 0, 0.55), 3.0)
		_etiqueta(pp + Vector2(ps / 2, -6), "VOCÊ" if _perto < 0.55 else "SAI DAÍ!", UiTheme.YELLOW if _perto < 0.55 else UiTheme.RED)
	# textos em faixas
	MgUi.faixa(self, 0, 76, W)
	draw_string_outline(_font, Vector2(0, 28) + sh, msg, HORIZONTAL_ALIGNMENT_CENTER, W, 24, 4, Color(0, 0, 0, 0.8))
	draw_string(_font, Vector2(0, 28) + sh, msg, HORIZONTAL_ALIGNMENT_CENTER, W, 24, UiTheme.YELLOW)
	draw_multiline_string(ThemeDB.fallback_font, Vector2(20, 50), sub, HORIZONTAL_ALIGNMENT_CENTER, W - 40, 13, 2, UiTheme.CREAM)
	if phase == "walk":
		var k := clampf(t / dur, 0.0, 1.0)
		MgUi.faixa(self, H - 30, 30, W, 0.5)
		draw_rect(Rect2(W * 0.25, H - 20, W * 0.5, 10), Color("120f0d"))
		draw_rect(Rect2(W * 0.25, H - 20, W * 0.5 * (1.0 - k), 10), UiTheme.ORANGE)
		draw_string(ThemeDB.fallback_font, Vector2(0, H - 22), "arrasta o Adilson (ou toca) pra outro esconderijo", HORIZONTAL_ALIGNMENT_CENTER, W, 11, Color(UiTheme.CREAM, 0.8))
	# bolinhas das rodadas
	for i in rounds:
		var c := Vector2(W / 2 - (rounds - 1) * 9 + i * 18, 84)
		draw_circle(c, 5, Color(0, 0, 0, 0.6))
		draw_circle(c, 4, UiTheme.GREEN if i < rnd - 1 else (UiTheme.YELLOW if i == rnd - 1 else Color(UiTheme.CREAM, 0.25)))
	# botão da ajuda do bar (uma vez)
	if phase != "end":
		var bc := Color("7a1f1f") if not distrai_usado else Color(0.15, 0.13, 0.12, 0.8)
		draw_rect(_btn, bc); draw_rect(_btn, UiTheme.YELLOW if not distrai_usado else Color(UiTheme.CREAM, 0.3), false, 2.0)
		var bt := "DISTRAIR (1x)" if not distrai_usado else "já usou"
		var bw := _font.get_string_size(bt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		draw_string(_font, Vector2(_btn.position.x + (_btn.size.x - bw) / 2, _btn.position.y + 24), bt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiTheme.CREAM if not distrai_usado else Color(UiTheme.CREAM, 0.4))

func _cacador(pe: Vector2) -> void:
	var esc := 2.1 * _k
	if _spr == null:
		draw_rect(Rect2(pe.x - 22, pe.y - 70, 44, 70), hunter_cor); return
	var row := 0; var col := 0
	if _dir == 1: row = 1; col = int(_anim) % 6
	elif _dir == -1: row = 2; col = int(_anim) % 6
	elif _dir == 2: row = 0; col = 1        # de costas, olhando o esconderijo
	var src := Rect2(col * 64, row * 64, 64, 64)
	var sz := Vector2(64, 64) * esc
	var dst := Rect2(pe.x - sz.x / 2, pe.y - 62 * esc, sz.x, sz.y)
	draw_set_transform(Vector2(pe.x, pe.y), 0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 22 * esc, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(_spr, dst, src)
	var f := _font
	var w := f.get_string_size(hunter, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	var tp := Vector2(pe.x - w / 2, dst.position.y + 4 * esc)
	draw_string_outline(f, tp, hunter, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.9))
	draw_string(f, tp, hunter, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiTheme.RED)

func _etiqueta(centro_topo: Vector2, txt: String, cor: Color) -> void:
	var f := ThemeDB.fallback_font
	var fs := 12
	var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r := Rect2(centro_topo.x - w / 2 - 6, centro_topo.y, w + 12, fs + 8)
	draw_rect(r, Color(0.05, 0.03, 0.02, 0.75))
	draw_rect(r, Color(cor, 0.5), false, 1.0)
	draw_string(f, Vector2(r.position.x + 6, r.position.y + fs + 2), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, cor)
