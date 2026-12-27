extends Control
## Base dos minigames do lote de 25/12 (cobrador, grau, bandeja, chorar): fala com balão e voz, estouros,
## toque com vários dedos sem contar em dobro, letra com contorno e barra. Cada jogo só cuida da sua regra.

signal finished(result: Dictionary)

var autoplay := false
var done := false
var t := 0.0
var _t := 0.0
var _voz_ate := 0.0
var _bal := {}                 # quem -> [texto, início, fim]
var _est := []
var _tex := {}
var _font: Font
var _so_toque := false
var _sem_foco := false
var _dedos := {}               # dedo -> posição

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	_abre()

func _abre() -> void: pass
func _passo(_d: float) -> void: pass
func _aperta(_id: int, _p: Vector2) -> void: pass
func _solta(_id: int, _p: Vector2) -> void: pass
func _arrasta(_id: int, _p: Vector2) -> void: pass
func _tecla(_k: int, _on: bool) -> void: pass

func onde_onomato() -> Vector2: return Vector2(-1, -1)
func _hand() -> float: return float(GS.f("mg_handicap", 0.0))
func _pega(dir: String, nomes: Array) -> void:
	for n: String in nomes: _tex[n] = load("res://assets/ui/minigames/%s/%s.png" % [dir, n])

## Fala com voz. O balão fica o tempo da gravação. `fura`: corta a fala anterior.
func _diz(quem: String, txt: String, voz: String, fura := true) -> bool:
	if not fura and not _calado(): return false
	var dur := 1.6 + txt.length() * 0.02; var cam := "res://assets/audio/vox/%s/%s.ogg" % [quem, voz]
	if ResourceLoader.exists(cam): dur = (load(cam) as AudioStream).get_length()
	if autoplay and not Pc.foto(): dur = 0.1
	else: Sfx.say(quem, voz)
	_voz_ate = _t + dur + 0.15; _bal = {quem: [txt, _t, _t + dur + 0.35]}
	return true
func _calado() -> bool: return _t >= _voz_ate
func _estoura(txt: String, p: Vector2, fs: int, cor: Color, dur := 1.0) -> void: _est.append({"txt": txt, "p": p, "fs": fs, "cor": cor, "t": 0.0, "dur": dur})
func _acaba(r: Dictionary) -> void:
	if done: return
	done = true; finished.emit(r)

func _process(delta: float) -> void:
	var d := minf(delta, 0.05 if not autoplay else 0.1)
	_t += d; t += d
	for e: Dictionary in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e: Dictionary) -> bool: return float(e["t"]) < float(e["dur"]))
	if not done: _passo(d)
	queue_redraw()

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or done: return
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: return      # eco do toque
	if e is InputEventScreenTouch: _so_toque = true; _toque(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag: _mexe(e.index, e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not _so_toque: _toque(-1, e.position, e.pressed)
	elif e is InputEventMouseMotion and not _so_toque: _mexe(-1, e.position)
	elif e is InputEventKey and not e.echo: _tecla(e.keycode, e.pressed)

func _toque(id: int, p: Vector2, on: bool) -> void:
	if on: _dedos[id] = p; _aperta(id, p)
	elif _dedos.has(id): _dedos.erase(id); _solta(id, p)
func _mexe(id: int, p: Vector2) -> void:
	if _dedos.has(id): _arrasta(id, p); _dedos[id] = p

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		# trocou de app: o dedo some sem valer jogada (os jogos olham _sem_foco no _solta)
		var ds := _dedos.duplicate(); _dedos.clear(); _sem_foco = true
		for id in ds: _solta(id, ds[id])
		_sem_foco = false

# ------------------------------------------------------------ DESENHO
func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _quadro(n: String, i: int, lado: float, r: Rect2, mod := Color.WHITE) -> void:
	draw_texture_rect_region(_tex[n], r, Rect2(i * lado, 0, lado, float((_tex[n] as Texture2D).get_height())), mod)

func _topo(msg: String, cor := UiTheme.CREAM) -> void:
	msg = Pc.t(msg); MgUi.faixa(self, 0, 32, size.x, 0.75); _text(msg, Vector2(size.x / 2, 22), MgUi.cabe(msg, size.x - 60, 17), cor)

## Botão redondo de polegar (canto de baixo): anel, ícone opcional e nome.
func _polegar(c: Vector2, r: float, cor: Color, nome: String, on: bool, icone: Texture2D = null) -> void:
	var k := r * (0.93 if on else 1.0)
	draw_circle(c + Vector2(0, 5), k, Color(0, 0, 0, 0.45)); draw_circle(c, k, Color("2a130a"))
	draw_circle(c, k - 4, cor.darkened(0.25) if on else cor); draw_arc(c, k - 8, PI * 1.1, PI * 1.9, 20, Color(1, 1, 1, 0.45), 3.0, true)
	if icone:
		var s := icone.get_size() * (k * 1.05 / float(maxi(icone.get_width(), icone.get_height())))
		draw_texture_rect(icone, Rect2(c - s / 2.0 - Vector2(0, 7), s), false)
	_text(nome, c + Vector2(0, k * 0.62 if icone else 6.0), MgUi.cabe(nome, k * 1.7, 16), Color.WHITE)
	Pc.tecla(self, c - Vector2(0, k + 4.0), String(Pc.TECLA.get(nome, "")))

func _barra(r: Rect2, v: float, cor: Color) -> void:
	draw_rect(r.grow(3), Color("2a130a")); draw_rect(r, Color("4a3a30")); draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(v, 0, 1), r.size.y)), cor)
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(v, 0, 1), r.size.y * 0.35)), Color(1, 1, 1, 0.25))

func _por_cima() -> void:
	for e: Dictionary in _est: MgUi.estouro(self, e["p"], e["txt"], e["fs"], e["cor"], e["t"], e["dur"])
func _fala_em(quem: String, ponta: Vector2, larg: float, lado := 0, borda := Color("3a2012")) -> void:
	if not _bal.has(quem): return
	var b: Array = _bal[quem]
	if _t < float(b[2]): MgUi.balao(self, ponta, b[0], larg, 16, lado, clampf((_t - float(b[1])) / 0.15, 0, 1), borda)
## Rua de fundo que corre (espelha a cada emenda, sem costura). Devolve onde fica o chão.
func _rua(tex: Texture2D, x: float) -> float:
	var k := size.y / 336.0; var w := 792.0 * k; var i := int(floor(x / w)); var px := -fposmod(x, w)
	while px < size.x:
		if posmod(i, 2) == 0: draw_texture_rect(tex, Rect2(px, 0, w + 1, size.y), false)
		else: draw_texture_rect(tex, Rect2(px, 0, -w - 1, size.y), false)
		_vizinhos(px, k, i); px += w; i += 1
	return size.y * 0.915
## O bairro assiste a corrida: em cada trecho tem gente na calçada torcendo (e sumindo pra trás).
func _vizinhos(px: float, k: float, i: int) -> void:
	var L := ["rosi", "dirceu", "jurandir", "zuleide", "genivaldo", "padre", "bira", "nalva", "gumercindo", "lourival", "dico"]
	for j in 3:
		var pid: String = L[posmod(i * 3 + j * 5, L.size())]; Vivo.gente(self, pid, Vector2([205.0, 470.0, 640.0][j] + 14.0 * float(posmod(i * 7 + j, 3)), 285.0), 1.15, k, Vector2(px, 0), _t, i + j, 64.0, Color(0.92, 0.90, 0.92), "festa" if posmod(i + j, 2) == 0 and fmod(_t + j, 4.0) < 1.8 else "")
	Vivo.passaros(self, k, Vector2(px * 0.2, 0), _t + i, 30.0, Color(0.1, 0.12, 0.2, 0.6))
