extends Control
## VASSOURADA (23/12/2026): o Osvaldo expulsa o Naldo, que não para de cantar. A ilustração é a própria tela do jogo.
## O anel fecha em cima do Naldo: TOQUE quando ele encostar na tampinha.
## Uma novidade por vez: 1º só o Naldo; 2º aparece o que NÃO pode bater (Fiado e a mesa); 3º tudo mais rápido.
## Se existir res://assets/video/vassourada_fim.ogv, ele toca na vitória no lugar da cena em código.

signal finished(result: Dictionary)

const META := 10          # vassouradas pra ele sair
const ERROS := 4          # erros pra ele terminar a música
const JAN := 0.17         # tolerância (s) pra cada lado
const PERF := 0.07
const VIDEO := "res://assets/video/vassourada_fim.ogv"
const FOCO := Vector2(640, 60)   # ponto fixo do zoom
# posições na ilustração (1280x720)
const NALDO := [Vector2(800, 390), Vector2(775, 235), Vector2(905, 330), Vector2(955, 150)]
const PROIBIDO := {"fiado": Vector2(935, 468), "mesa": Vector2(95, 500)}
const GRITO := ["VAPT!", "TOMA!", "PRA RUA!", "PLAFT!", "FORA!"]

var autoplay := false
var acertos := 0
var erros := 0
var seq := 0
var _alvos := []          # {p, tipo, t (falta pro anel fechar), dur}
var _prox := 1.4
var _so_naldo := 0        # quantos do Naldo seguidos desde o último proibido
var _ult := -1
var _t := 0.0
var _hit := 0.0
var _seq_t := 9.0
var _ang := 0.0
var _golpe := 9.0
var _trem := 0.0
var _trop := 0.0
var _zoom := 1.02
var _txt := []            # onomatopeias {s, p, t, c}
var _msg := ""
var _msg_c := UiTheme.CREAM
var _msg_t := 0.0
var _fala := ""
var _fala_p := Vector2.ZERO
var _fala_t := 0.0
var _fim := false
var _so_toque := false
var _bg: TextureRect
var _mat: ShaderMaterial
var _font: Font
var _letra: Font

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	_font = ThemeDB.fallback_font
	_letra = load("res://assets/fonts/LilitaOne-Regular.ttf")
	_bg = TextureRect.new()
	_bg.texture = load("res://assets/endings/desfecho_vassoura.jpg")
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.show_behind_parent = true
	_mat = ShaderMaterial.new(); _mat.shader = load("res://assets/shaders/vassourada.gdshader")
	_bg.material = _mat
	_mat.set_shader_parameter("foco", FOCO)
	add_child(_bg)
	_encaixa(); resized.connect(_encaixa)
	Sfx.music("brega")
	_diz("naldo", "escondido", "Essa aqui é pra quem ama escondido! E bebe fiado!", 4.6)
	_aviso("TOQUE quando o anel encostar na tampinha!", UiTheme.YELLOW, 3.2)
	_prox = 2.6

## "cover": a ilustração enche a tela sem distorcer.
func _encaixa() -> void:
	var k := maxf(size.x / 1280.0, size.y / 720.0)
	_bg.size = Vector2(1280, 720) * k
	_bg.position = Vector2((size.x - _bg.size.x) / 2.0, (size.y - _bg.size.y) * 0.03)   # tela larga corta o chão, nunca a vassoura
func _pt(p: Vector2) -> Vector2:
	return _bg.position + ((p - FOCO) * _zoom + FOCO) * (_bg.size.x / 1280.0)

func _fase() -> int: return 1 if acertos < 3 else (2 if acertos < 7 else 3)
func _janela() -> float: return clampf(JAN - 0.05 * float(GS.f("mg_handicap", 0.0)), 0.11, 0.21)

func _aviso(s: String, c: Color, d := 1.2) -> void: _msg = s; _msg_c = c; _msg_t = d
func _diz(quem: String, k: String, s: String, d: float) -> void:
	Sfx.say(quem, k)
	_fala = s; _fala_t = d
	_fala_p = Vector2(745, 150) if quem == "naldo" else Vector2(600, 150)

func _process(delta: float) -> void:
	var resto := minf(delta, 1.5)
	while resto > 0.0:
		var d := minf(resto, 1.0 / 60.0)
		_passo(d); resto -= d
	_mat.set_shader_parameter("t", _t)
	_mat.set_shader_parameter("ang", _ang)
	_mat.set_shader_parameter("pancada", _hit)
	_mat.set_shader_parameter("tropeco", _trop)
	_mat.set_shader_parameter("riso", 0.6 + 0.1 * acertos)
	_mat.set_shader_parameter("zoom", _zoom + 0.07 * _hit)
	_mat.set_shader_parameter("treme", Vector2(sin(_t * 71.0), cos(_t * 83.0)) * 12.0 * _trem)
	queue_redraw()

func _passo(d: float) -> void:
	_t += d; _msg_t -= d; _fala_t -= d; _seq_t += d; _golpe += d
	_hit = maxf(0.0, _hit - d * 3.6); _trem = maxf(0.0, _trem - d * 2.8)
	for x in _txt: x["t"] = float(x["t"]) + d
	_txt = _txt.filter(func(x): return float(x["t"]) < float(x.get("dur", 0.75)))
	# vassoura: sobe enquanto o anel fecha, desce de uma vez no toque
	var pede := 0.0
	if _golpe < 0.09: pede = 0.95
	elif _golpe < 0.3: pede = 0.7
	elif not _alvos.is_empty(): pede = -0.4 * clampf(1.0 - float(_alvos[0]["t"]) / float(_alvos[0]["dur"]), 0.0, 1.0)
	_ang = move_toward(_ang, pede, d * (22.0 if _golpe < 0.09 else 5.0))
	if _fim: return
	for a in _alvos.duplicate():
		a["t"] = float(a["t"]) - d
		var bom: bool = a["tipo"] == "naldo"
		if autoplay and bom and float(a["t"]) <= float(a.get("auto", 0.0)):
			_bate(a)
			if _fim: return
		elif float(a["t"]) < -_janela():
			_alvos.erase(a)
			if bom: _erra("PASSOU!")
			if _fim: return
	_prox -= d
	if _prox <= 0.0 and _alvos.is_empty(): _novo()

func _novo() -> void:
	var f := _fase()
	var tipo := "naldo"
	if f >= 2 and _so_naldo >= 1 and (_so_naldo >= 3 or randf() < 0.42): tipo = ["fiado", "mesa"][randi() % 2]
	if tipo == "naldo":
		_so_naldo += 1
		var i := randi() % NALDO.size()
		if i == _ult: i = (i + 1) % NALDO.size()
		_ult = i
		var dn: float = [1.25, 1.05, 0.82][f - 1]
		_alvos.append({"p": NALDO[i], "tipo": tipo, "t": dn, "dur": dn, "auto": randf_range(-0.05, 0.05)})
		_prox = [1.75, 1.4, 1.05][f - 1]
	else:
		_so_naldo = 0
		_alvos.append({"p": PROIBIDO[tipo], "tipo": tipo, "t": 0.95, "dur": 0.95})
		_prox = 1.2
		if not has_meta("viu_nao"): set_meta("viu_nao", true); _aviso("VERMELHO, NÃO BATA!", UiTheme.RED, 1.8)

func _toque(pos: Vector2) -> void:
	if _fim or _alvos.is_empty(): return
	var k := _bg.size.x / 1280.0
	for a in _alvos:
		# dedo é grande: vale em volta da tampinha
		if pos.distance_to(_pt(a["p"])) < maxf(150.0 * k, 58.0): _bate(a); return
	# tocou longe do proibido: não é nada. Tocou longe do Naldo: também não castiga.

func _bate(a: Dictionary) -> void:
	var tipo: String = a["tipo"]
	var fora := absf(float(a["t"]))
	if tipo == "naldo" and float(a["t"]) > 0.45: return   # muito antes: ignora o dedo ansioso
	_alvos.erase(a)
	_golpe = 0.0
	if tipo == "fiado":
		Sfx.play("latido", 0); _erra("NO FIADO NÃO!"); return
	if tipo == "mesa":
		Sfx.play("garrafa", 0); _erra("A CERVEJA, OSVALDO!"); return
	if fora > _janela(): _erra("CEDO DEMAIS!" if float(a["t"]) > 0.0 else "TARDE DEMAIS!"); return
	acertos += 1; seq += 1; _seq_t = 0.0
	_hit = 1.0; _trem = 1.0 if fora < PERF else 0.55
	Sfx.play("meme_bonk", -1)
	if fora < PERF: Sfx.play("combo", -7)
	_txt.append({"s": "EM CHEIO!" if fora < PERF else GRITO[randi() % GRITO.size()], "p": a["p"], "t": 0.0, "c": UiTheme.YELLOW})
	if acertos == 3: _aviso("Agora olha onde bate!", UiTheme.CREAM, 1.6)
	if acertos == 5: _diz("naldo", "coracao", "Ai, ai, ai... coração!", 3.0)
	if acertos == 7: _aviso("ACELERA, OSVALDO!", UiTheme.YELLOW, 1.4)
	if acertos >= META: _acaba(true)

func _erra(s: String) -> void:
	erros += 1; seq = 0; _trem = 0.35
	Sfx.play("meme_boing", -6)
	_aviso(s, UiTheme.RED, 1.2)
	if erros >= ERROS: _acaba(false)
	elif erros == 2: _diz("naldo", "disco", "Não tô sofrendo, não. Tô investindo no próximo disco.", 3.2)

func _acaba(ganhou: bool) -> void:
	_fim = true; _alvos.clear(); _msg_t = 0.0; _fala_t = 0.0
	if ganhou and ResourceLoader.exists(VIDEO): await _toca_video()
	elif ganhou:
		Sfx.play("tombo", 0)
		var tw := create_tween().set_parallel()
		tw.tween_property(self, "_trop", 1.0, 0.25).set_trans(Tween.TRANS_BACK)
		tw.tween_property(self, "_zoom", 1.22, 0.7).set_trans(Tween.TRANS_BACK)
		_trem = 1.4
		_txt.append({"s": "TROPEÇOU!", "p": Vector2(640, 400), "t": 0.0, "c": Color("ff6e32"), "dur": 1.9})
		await get_tree().create_timer(0.5).timeout
		Sfx.play("latido", -3)
	_aviso("EXPULSO COM SUCESSO!" if ganhou else "ELE CANTOU ATÉ O FIM...", UiTheme.GREEN if ganhou else UiTheme.RED, 9.0)
	Sfx.play("vitoria" if ganhou else "meme_trombone", -5)
	if not ganhou: _diz("osvaldo", "v19_04", "Anotei. Tua conta tá ficando mais comprida que a novela das oito.", 5.0)
	await get_tree().create_timer(2.2 if ganhou else 4.8).timeout
	finished.emit({"score": acertos, "erros": erros, "win": ganhou})

func _toca_video() -> void:
	var v := VideoStreamPlayer.new()
	v.stream = load(VIDEO); v.expand = true; v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.position = _bg.position; v.size = _bg.size; v.show_behind_parent = true
	add_child(v); v.play()
	var lim := 9.0
	while lim > 0.0 and (v.is_playing() or lim > 8.5):
		await get_tree().process_frame
		lim -= get_process_delta_time()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch: _so_toque = true
	elif _so_toque: return   # o toque também chega como mouse: vale um só
	if (e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)) and e.pressed:
		_toque(e.position); accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if (e.is_action_pressed("ui_accept") or e.is_action_pressed("ui_interact")) and not _fim and not _alvos.is_empty(): _bate(_alvos[0])

# ------------------------------------------------------------------ DESENHO
func _draw() -> void:
	var W := size.x; var H := size.y
	var k := _bg.size.x / 1280.0
	for a in _alvos:
		var p := _pt(a["p"])
		var bom: bool = a["tipo"] == "naldo"
		var r := 58.0 * k
		var falta := maxf(float(a["t"]), 0.0) / float(a["dur"])
		var perto := absf(float(a["t"])) < _janela()
		if bom:
			MgUi.cap(self, p, r, Color("3f8f4f") if perto else Color("c98a1e"), 1.0 if perto else 0.0, 0.0, "hand")
			var ra := r + 95.0 * k * falta
			draw_arc(p, ra, 0, TAU, 56, Color(0, 0, 0, 0.55), 8.0, true)
			draw_arc(p, ra, 0, TAU, 56, UiTheme.GREEN if perto else UiTheme.CREAM, 4.5, true)
		else:
			MgUi.cap(self, p, r, Color("b03a2a"))
			var x := r * 0.38
			draw_line(p - Vector2(x, x), p + Vector2(x, x), Color.WHITE, 6.0, true)
			draw_line(p + Vector2(-x, x), p + Vector2(x, -x), Color.WHITE, 6.0, true)
			_t_c("NÃO!", p + Vector2(0, r + 20), 16, UiTheme.RED)
	for x in _txt:
		var tt := float(x["t"])
		var s := (1.0 + 0.5 * exp(-tt * 9.0) * cos(tt * 26.0)) * minf(1.0, 0.35 + tt * 7.0)
		var fs := maxi(8, int(44 * s))
		var w := _letra.get_string_size(x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var q := _pt(x["p"]) + Vector2(0, -46.0)
		q.x = clampf(q.x, w / 2 + 10, W - w / 2 - 10)
		draw_set_transform(q, -0.12, Vector2.ONE)
		draw_string_outline(_letra, Vector2(-w / 2, 0), x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 12, Color(0.14, 0.07, 0.04))
		draw_string(_letra, Vector2(-w / 2, 0), x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, x["c"])
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if _fala_t > 0.0:
		var fp := _pt(_fala_p); fp.y = maxf(fp.y, 66.0)
		MgUi.balao(self, fp, _fala, 210.0, 14)
	# HUD
	var bw := minf(150.0, W * 0.19)
	for x0 in [4.0, W - bw - 16.0]: draw_rect(Rect2(x0, 4, bw + 12, 36), Color(0.05, 0.03, 0.02, 0.72))
	draw_string(_font, Vector2(10, 18), "ATÉ A PORTA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiTheme.CREAM)
	draw_rect(Rect2(10, 24, bw, 11), Color("3a302a"))
	draw_rect(Rect2(10, 24, bw * float(acertos) / META, 11), UiTheme.GREEN)
	draw_rect(Rect2(10, 24, bw, 11), UiTheme.CREAM, false, 1.0)
	var ex := W - 10 - bw
	draw_string(_font, Vector2(ex, 18), "CANTORIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiTheme.CREAM)
	var cw := bw / ERROS
	for i in ERROS:
		draw_rect(Rect2(ex + cw * i, 24, cw - 3, 11), UiTheme.RED if i < erros else Color("3a302a"))
		draw_rect(Rect2(ex + cw * i, 24, cw - 3, 11), UiTheme.CREAM, false, 1.0)
	MgUi.combo(self, Vector2(W * 0.46, 40), seq, _seq_t)
	if _msg_t > 0.0 and _msg != "": _t_c(_msg, Vector2(W / 2, H - 22), MgUi.cabe(_msg, W - 40, 22), _msg_c)

func _t_c(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 7, Color(0, 0, 0, 0.92))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
