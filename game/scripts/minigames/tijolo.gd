extends Control
## Assentar tijolo no prumo: o tijolo vai e volta em cima da parede; toque pra soltar.
## O pedaço que sobra pra fora da fiada de baixo cai (com a massa). Ficou estreito demais, o tijolo despenca.
## Quanto mais alinhado, mais "no prumo". Termina quando assenta todos os tijolos ou despenca 3.

signal finished(result: Dictionary)

const TOTAL := 7
const MIN_W := 0.035          # largura mínima (fração da área) pro tijolo parar em pé

var cseq := 0
var cseq_t := 9.0
var title := ""
var bonus := 0                 # nível do aspecto: deixa o tijolo mais lento
var rows: Array = []           # [{x, w}] em fração da largura da área (0..1)
var cur_w := 0.56
var t := 0.0
var speed := 0.9
var caidos := 0
var bons := 0                  # quase perfeitos
var msg := ""
var done := false
var _font: Font
var _flash := 0.0
var _flash_col := Color.WHITE
var _cut: Array = []           # pedaços caindo: {x, w, y, vy, row}
var autoplay := false
var _bg: Texture2D
var _tij: Texture2D
var _auto_t := 0.0

## Falas do Vardeci (27/12: lote novo, humor de obra do povo). Saco sem repetição: só volta quando todas já saíram.
const FALAS_PERFEITO := [["Nos prumo, patrão! Nem os nívi acha defeito!", "tj_perf0"], ["Isso é arte! Põe nas parede do museu!", "tj_perf1"], ["Mestre de obra! Nóis vai te pagá... semana que vem.", "tj_perf2"],
	["Retim, retim! Nem os ingenhero que istudô faiz ansim!", "tj_perf3"], ["Tá nos prumo! Tira foto, que isso nunca conteceu aqui!", "tj_perf4"], ["Óia, nóis inté se arrupiô! Isso é tijolo de gente rica!", "tj_perf5"],
	["Ocê é bão demais! Num conta pra ninguém, senão eles manda nóis trabaiá tamém.", "tj_perf6"]]
const FALAS_OK := [["Torto, mas é estilo.", "tj_ok0"], ["Passa massa que ninguém vê.", "tj_ok1"], ["Tá bão. Pras parede do vizinho tá ótemo.", "tj_ok2"],
	["Num tá torto não! É as parede que tá relaxano.", "tj_ok3"], ["Os reboco esconde! Os reboco esconde tudo, inté casamento ruim.", "tj_ok4"], ["Dexa ansim! Quem oiá torto, vê retim.", "tj_ok5"],
	["Pra quem é, tá bão. E nóis nem sabe pra quem é!", "tj_ok6"]]
const FALAS_CAIU := [["Caiu! Os tijolo pediu as conta!", "tj_caiu0"], ["Óia os pé! Óia os pé!", "tj_caiu1"], ["Esses tijolo era de oito furo, tá expricado.", "tj_caiu2"],
	["Ai, meu Jisuis! Quage nos dedão do pé!", "tj_caiu3"], ["Num foi nóis! Foi os vento! Foi os servente! Nóis nem tem servente!", "tj_caiu4"], ["Pronto! Lá se foi os lucro e as marmita!", "tj_caiu5"],
	["Cuidado, home! Esses tijolo é mais caro que nóis!", "tj_caiu6"]]
## Papo da rede: sai quando a obra fica quieta.
const FALAS_PAPO := [["Deu cinco hora! O que fez, fez. O que num fez, fica de decoração.", "tj_papo0"], ["Os dotôr cobra quinhentos conto pra oiá a garganta e num assenta um tijolo!", "tj_papo1"],
	["Trabaiá nos sábado? Nóis tem alergia. É das unha pra riba.", "tj_papo2"], ["Orçamento é ansim: se o carro é novo, os preço sobe. O seu é bicicreta? Tem disconto.", "tj_papo3"],
	["As bancada ficô arta demais? É pras visita num botá os cutuvelo!", "tj_papo4"], ["Farta só os acabamento. Faiz dois ano que farta só os acabamento.", "tj_papo5"],
	["Nóis num tá deitado não. Nóis tá tirano os nívi com as costa.", "tj_papo6"], ["Massa boa é que nem sogra: grudô, num sai mais!", "tj_papo7"]]
const FALA_FIM := [["Óia que belezura! Pode falá pros vizinho que foi nóis.", "tj_fim0"], ["Tá de pé! Torta, mais de pé. Que nem nóis nos sábado.", "tj_fim1"], ["Caiu tudo! Nóis vai tê que cobrá dobrado: as parede e os susto.", "tj_fim2"]]
const Variado := preload("res://scripts/semana/variado.gd")
var _bgv: Vivo.Fundo
var _vd := VardeciRede.new()
var _msg_t := 0.0
var _papos := 0

func _fala(lista: Array, chave: String, humor: String) -> void:
	var f: Array = lista[Variado.sorteia(chave, lista.size())]; msg = f[0]; _msg_t = 0.0; _vd.sente(humor); Sfx.say("vardeci", f[1])

func _init(p_title: String, p_bonus: int) -> void:
	title = p_title; bonus = p_bonus

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load("res://assets/ui/minigames/obra_vazia.png")
	_bgv = Vivo.fundo(self, _bg, "obra_vazia")
	_tij = load("res://assets/ui/minigames/tijolo.png")
	rows = [{"x": 0.22, "w": 0.56}]          # a fiada que já tava lá
	_novo()
	msg = "Crica nos mause que os tijolo cai, patrão! Mira bem nos meio." if Pc.on() else "Bate os dedo nas tela que os tijolo cai, patrão! Mira bem nos meio."; Sfx.say("vardeci", "tj_oi_pc" if Pc.on() else "tj_oi")

func _novo() -> void:
	t = randf() * 2.0
	speed = clampf(0.85 + rows.size() * 0.12 - bonus * 0.05 + 0.1 * float(GS.f("mg_handicap", 0.0)), 0.6, 2.1)

func _pos_x() -> float:
	## posição esquerda do tijolo que balança
	var ida := 0.5 - 0.5 * cos(t * PI)
	return ida * (1.0 - cur_w)

func _process(delta: float) -> void:
	_shk = maxf(0.0, _shk - delta * 4.0)
	_vd.passo(delta); _msg_t += delta
	if not done and rows.size() > 1 and _msg_t > 5.5 and _papos < 3 and not Sfx.voice.playing: _papos += 1; _fala(FALAS_PAPO, "tj_papo", "fala")
	if not done:
		t += delta * speed
	_flash = maxf(0, _flash - delta * 3)
	cseq_t += delta
	for c in _cut:
		c["vy"] += delta * 900.0
		c["y"] += c["vy"] * delta
	_cut = _cut.filter(func(c): return c["y"] < 900)
	if autoplay and not done:
		_auto_t += delta
		var base: Dictionary = rows[-1]
		if _auto_t > 0.5 and (absf(_pos_x() - base["x"]) < 0.04 or randf() < 0.004):
			_auto_t = 0.0
			_soltar()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_soltar()
		accept_event()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"):
		_soltar()
		get_viewport().set_input_as_handled()

## Toque guardado (aprendizados 1.1): soltar um tiquinho fora do prumo ainda conta como encaixe perfeito.
const PERFEITO_TOL := 0.018

func _soltar() -> void:
	if done:
		return
	var base: Dictionary = rows[-1]
	var x := _pos_x()
	var l := maxf(x, base["x"])
	var r := minf(x + cur_w, base["x"] + base["w"])
	var w := r - l
	var lvl := rows.size()
	if w < MIN_W:
		caidos += 1
		_cut.append({"x": x, "w": cur_w, "y": 0.0, "vy": 0.0, "row": lvl})
		Sfx.play("tombo", -6)
		_impacto(1.0)
		_fala(FALAS_CAIU, "tj_caiu", "susto")
		_flash = 1.0; _flash_col = UiTheme.RED
		cseq = 0
	else:
		if x < l: _cut.append({"x": x, "w": l - x, "y": 0.0, "vy": 0.0, "row": lvl})
		if x + cur_w > r: _cut.append({"x": r, "w": x + cur_w - r, "y": 0.0, "vy": 0.0, "row": lvl})
		var perfeito := absf(x - base["x"]) < PERFEITO_TOL
		if perfeito:
			w = base["w"]; l = base["x"]     # encaixe perfeito não perde nada
			bons += 1
			_fala(FALAS_PERFEITO, "tj_perf", "ri")
			_flash_col = UiTheme.GREEN
			Sfx.play("chave", -2)
			_impacto(0.6)
		else:
			_fala(FALAS_OK, "tj_ok", "fala")
			_flash_col = UiTheme.YELLOW
			Sfx.play("soco_mesa", -10)
		_flash = 1.0
		rows.append({"x": l, "w": w})
		cseq += 1; cseq_t = 0.0
		if cseq >= 2: Sfx.play("combo", -6)
		cur_w = w
	_novo()
	if rows.size() - 1 >= TOTAL or caidos >= 3:
		done = true
		var assentados := rows.size() - 1
		if not autoplay or Pc.foto(): await get_tree().create_timer(0.9).timeout
		var ff: Array = FALA_FIM[2 if caidos >= 3 else (0 if bons >= 4 else 1)]
		msg = ff[0]; _msg_t = 0.0; _vd.sente("susto" if caidos >= 3 else ("ri" if bons >= 4 else "fala")); Sfx.say("vardeci", ff[1])
		await get_tree().create_timer(0.3).timeout
		var esp := 0.0
		while Sfx.voice.playing and esp < 5.0 and (not autoplay or Pc.foto()): await get_tree().process_frame; esp += get_process_delta_time()
		await get_tree().create_timer(0.4).timeout
		finished.emit({"score": assentados, "bons": bons, "caidos": caidos, "prumo": cur_w / 0.56})

## Coordenadas do cenário (tijolo_bg.png, 688x384): o baldrame onde a parede sobe.
const BG_X0 := 215.0
const BG_X1 := 455.0
const BG_CHAO := 270.0
const BG_TIJ_H := 16.0

func _draw() -> void:
	if _shk > 0.0: draw_set_transform(Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shk * 6.0)
	else: draw_set_transform(Vector2.ZERO)
	var W := size.x; var H := size.y
	var kk: Array = Vivo.cobre(_bgv, W, H)
	var k: float = kk[0]; var off: Vector2 = kk[1]
	VardeciRede.obra(self, k, off, _vd.t); _vd.desenha(self, k, off); Vivo.fiado(self, 352.0, 250.0, 470.0, 1.0, k, off, _vd.t + 4.0)
	var px := off.x + BG_X0 * k
	var pw := (BG_X1 - BG_X0) * k
	var ground := off.y + BG_CHAO * k
	var bh := BG_TIJ_H * k
	# fiadas assentadas (a primeira é a fiada que o Vardeci já tinha feito)
	for i in rows.size():
		var rw: Dictionary = rows[i]
		_fiada(px + pw * float(rw["x"]), ground - (i + 1) * bh, pw * float(rw["w"]), bh, 1.0, i == 0)
	for c in _cut:
		var y2: float = ground - (float(c["row"]) + 1) * bh + float(c["y"])
		_fiada(px + pw * float(c["x"]), y2, pw * float(c["w"]), bh, 0.85)
	# o tijolo que balança, com o prumo (linha com peso) marcando a fiada de baixo
	if not done:
		var yb := ground - (rows.size() + 1) * bh - bh * 1.2
		var base: Dictionary = rows[-1]
		var lx: float = px + pw * float(base["x"])
		var rx: float = lx + pw * float(base["w"])
		for xx in [lx, rx]:
			draw_line(Vector2(xx, yb - bh * 2.5), Vector2(xx, ground - rows.size() * bh), Color(1, 1, 1, 0.35), 1.0)
			draw_circle(Vector2(xx, yb - bh * 2.5), 3, Color("9aa0a6"))
		_fiada(px + pw * _pos_x(), yb, pw * cur_w, bh, 1.0)
	# HUD dentro da cena
	MgUi.faixa(self, 0, 50, W)
	_text(title, Vector2(W / 2, 22), 18, UiTheme.YELLOW)
	var assent := rows.size() - 1
	_text("Tijolos %d/%d   •   No prumo %d   •   Caíram %d/3" % [assent, TOTAL, bons, caidos], Vector2(W / 2, 42), 12, UiTheme.CREAM)
	# o Vardeci comenta lá da rede
	if msg != "" and (_msg_t < 4.2 or _vd.falando() or rows.size() < 2):
		MgUi.balao(self, _vd.boca(k, off), msg, minf(280.0, W * 0.36), 15, -1)
	if _flash > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(_flash_col, 0.12 * _flash))
	MgUi.faixa(self, H - 26, 26, W, 0.45)
	_text("TOQUE PRA SOLTAR O TIJOLO", Vector2(W / 2, H - 8), 11, Color(UiTheme.CREAM, 0.8))

## Uma fiada: tijolos do sprite lado a lado (sem esticar), cortada na largura da fiada, com massa embaixo.
	MgUi.combo(self, Vector2(size.x * 0.17, size.y * 0.34), cseq, cseq_t)

func _fiada(x: float, y: float, w: float, h: float, alpha := 1.0, base := false) -> void:
	if w <= 1.0: return
	var mod := Color(1, 1, 1, alpha) if not base else Color(0.75, 0.72, 0.68, alpha)
	if _tij:
		var tw := h * _tij.get_width() / float(_tij.get_height())
		var xx := x
		while xx < x + w - 0.5:
			var cw := minf(tw, x + w - xx)
			draw_texture_rect_region(_tij, Rect2(xx, y, cw, h), Rect2(0, 0, _tij.get_width() * cw / tw, _tij.get_height()), mod)
			xx += tw
	else:
		draw_rect(Rect2(x, y, w, h), Color("b5562f", alpha))
	draw_rect(Rect2(x, y + h - 2, w, 2), Color(0.82, 0.8, 0.74, 0.85 * alpha))   # massa
	draw_rect(Rect2(x, y, w, h), Color(0, 0, 0, 0.35 * alpha), false, 1.0)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

## Impacto (aprendizados 1.3): pausa curtinha no tempo do jogo + tremida do painel do minigame.
var _shk := 0.0
func _impacto(forca: float) -> void:
	_shk = maxf(_shk, 0.6 * forca)
	Impacto.hit_stop(get_tree(), 0.035 * forca)

func onde_onomato() -> Vector2: return Vector2(size.x * 0.17, size.y * 0.55)      # longe do balão do Vardeci
