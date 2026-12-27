extends Control
## Bingo da quermesse: o Padre Quirino canta a pedra com rima. Se a pedra está na sua cartela,
## toque nela ANTES da próxima. Marcar pedra que não saiu = "tá roubando, meu filho?" (perde uma marca).
## Fecha uma linha (3 em linha) antes da Dona Cotinha e grita BINGO.

signal finished(result: Dictionary)

const BG := "res://assets/ui/cenas/igreja_quermesse.png"
const RIMAS := {1: "começou o jogo!", 5: "cachorro na pista!", 7: "pecado capital!", 9: "pingo no pé!", 10: "craque de várzea!",
	11: "um atrás do outro!", 13: "azar de quem deve!", 15: "moça bonita!", 17: "fiado vencido!", 20: "nota que ninguém tem!",
	22: "dois patinhos na lagoa!", 24: "duas dúzias de ovo!", 25: "Natal no boteco!", 27: "dia do santo!", 30: "fim do mês, sem dinheiro!",
	33: "idade de Cristo!", 35: "quilo do feijão!"}

var card: Array = []        # 9 números
var mark: Array = []        # 9 bools
var seq: Array = []
var idx := -1
var atual := 0
var t := 0.0
var passo := 2.6
var rival_fim := 16
var msg := "O Padre vai cantar a pedra. Toque na sua cartela se ela sair!"
var msg_col := Color.WHITE
var done := false
var autoplay := false
var _font: Font
var _bg: Texture2D
var _flash := -1
var _flash_t := 0.0
var cseq := 0
var cseq_t := 9.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	if ResourceLoader.exists(BG): _bg = load(BG)
	var nums: Array = range(1, 36)
	nums.shuffle()
	card = nums.slice(0, 9)
	for i in 9: mark.append(false)
	# a sequência: as pedras da cartela saem espalhadas nas primeiras ~20
	var resto: Array = nums.slice(9)
	var meus: Array = card.duplicate(); meus.shuffle()
	seq = []
	while meus.size() > 0 or resto.size() > 0:
		if meus.size() > 0 and (resto.size() == 0 or randf() < 0.5): seq.append(meus.pop_back())
		else: seq.append(resto.pop_back())
	passo = maxf(1.5, 2.6 - 0.15 * float(GS.f("mg_handicap", 0.0)))
	rival_fim = 15 + randi() % 5
	t = passo - 1.0

func _process(delta: float) -> void:
	if done: return
	_flash_t = maxf(0.0, _flash_t - delta)
	cseq_t += delta
	t += delta
	if t >= passo:
		t = 0.0
		idx += 1
		if idx >= seq.size() or idx >= rival_fim:
			_fim(false, "A Dona Cotinha gritou BINGO primeiro! E levou o liquidificador.")
			return
		atual = int(seq[idx])
		Sfx.play("carta", -6)
		msg = "%d! %s" % [atual, RIMAS.get(atual, ["olha a pedra!", "quem tem, marca!", "confere aí!"][randi() % 3])]
		msg_col = UiTheme.YELLOW
	if autoplay and t > 0.6 and card.has(atual) and not mark[card.find(atual)] and randf() < 0.08:
		_marcar(card.find(atual))
	queue_redraw()

func _cell(i: int) -> Rect2:
	var W := size.x; var H := size.y
	var s := minf(H * 0.2, 74.0)
	var x0 := W * 0.5 - s * 1.5 - 8; var y0 := H * 0.24
	return Rect2(x0 + (i % 3) * (s + 8), y0 + (i / 3) * (s + 8), s, s)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not done:
		for i in 9:
			if _cell(i).has_point(e.position):
				_marcar(i); break
		accept_event()

func _marcar(i: int) -> void:
	if done or mark[i]: return
	if int(card[i]) == atual:
		mark[i] = true; _flash = i; _flash_t = 0.4
		cseq += 1; cseq_t = 0.0
		if cseq >= 2: Sfx.play("combo", -6)
		Sfx.play("tumtss", -8)
		if _linha():
			_fim(true, "BINGO! Você fechou a linha antes da Dona Cotinha!")
	else:
		msg = "Padre Quirino: 'Tá roubando no bingo, meu filho?'"; msg_col = UiTheme.RED
		Sfx.play("fracasso", -10)
		cseq = 0
		for j in 9:
			if mark[j]:
				mark[j] = false; break
	queue_redraw()

func _linha() -> bool:
	for l in [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]]:
		if mark[l[0]] and mark[l[1]] and mark[l[2]]: return true
	return false

func _fim(win: bool, m: String) -> void:
	done = true
	msg = m; msg_col = UiTheme.GREEN if win else UiTheme.RED
	Sfx.play("vitoria" if win else "fracasso", -4)
	queue_redraw()
	await get_tree().create_timer(1.8).timeout
	var n := 0
	for b in mark: if b: n += 1
	finished.emit({"win": win, "score": n})

var _bgv: Vivo.Fundo
var _cg := 9.0                 # tempo desde a última pedra
var _ui := -1
## A quermesse cheia: gente nos bancos conferindo a cartela, padre no comando, bolinha girando na gaiola.
func _povo(k: float, off: Vector2) -> void:
	var tt := Time.get_ticks_msec() / 1000.0; _cg += get_process_delta_time()
	if idx != _ui: _ui = idx; _cg = 0.0
	var sus := "susto" if _cg < 0.5 else ""; var fim := "festa" if done else ""
	var B := [["firmino", 184.0, 222.0, 0.8], ["nalva", 228.0, 222.0, 0.8], ["rosi", 152.0, 248.0, 1.0], ["zuleide", 206.0, 248.0, 1.0], ["genivaldo", 258.0, 248.0, 1.0]]
	for i in B.size(): Vivo.gente(self, B[i][0], Vector2(B[i][1], B[i][2]), B[i][3], k, off, tt, i, 34.0, Color(0.86, 0.80, 0.80), fim if fim != "" else (sus if i % 2 == 0 else ""))
	Vivo.gente(self, "padre", Vector2(533, 264), 1.15, k, off, tt, 7, 46.0, Color.WHITE, fim)
	var gi := tt * (9.0 if _cg < 1.0 else 2.6)
	for i in 9:      # as pedras rolando dentro da gaiola
		var a := gi + i * 0.7; var r := 8.0 + 9.0 * absf(sin(i * 2.1 + gi * 0.4)); draw_circle(off + (Vector2(489, 238) + Vector2(cos(a), sin(a) * 0.9) * r) * k, 3.0 * k, Color("f4e6cb")); draw_circle(off + (Vector2(489, 238) + Vector2(cos(a), sin(a) * 0.9) * r) * k, 1.3 * k, Color("a8322a"))
	Vivo.fiado(self, 330.0, 470.0, 640.0, 1.1, k, off, tt); Vivo.poeira(self, Rect2(250, 90, 320, 170), k, off, tt)
func _draw() -> void:
	var W := size.x; var H := size.y
	if _bgv == null: _bgv = Vivo.fundo(self, _bg, "igreja_quermesse", Color(0.80, 0.76, 0.76))
	var kk: Array = Vivo.cobre(_bgv, W, H); _povo(kk[0], kk[1])
	MgUi.faixa(self, 0, 46, W)
	_text("BINGO DA QUERMESSE  •  feche uma linha", Vector2(W / 2, 20), 16, UiTheme.YELLOW)
	_text("Pedra %d  •  a Dona Cotinha tá quase..." % maxi(idx + 1, 0), Vector2(W / 2, 38), 11, UiTheme.CREAM)
	# a pedra cantada
	var bp := Vector2(W * 0.2, H * 0.48)
	draw_circle(bp + Vector2(3, 4), 46, Color(0, 0, 0, 0.45))
	draw_circle(bp, 46, Color("f4e6cb"))
	draw_arc(bp, 46, 0, TAU, 40, Color("7a1e1e"), 4.0, true)
	if atual > 0: _text(str(atual), bp + Vector2(0, 14), 40, Color("7a1e1e"), false)
	# tempo até a próxima
	draw_arc(bp, 54, -PI / 2, -PI / 2 + TAU * clampf(1.0 - t / passo, 0.0, 1.0), 40, UiTheme.YELLOW, 4.0, true)
	# cartela
	var c0 := _cell(0); var c8 := _cell(8)
	draw_rect(Rect2(c0.position - Vector2(12, 12), c8.end - c0.position + Vector2(24, 24)), Color("fff6e0"))
	draw_rect(Rect2(c0.position - Vector2(12, 12), c8.end - c0.position + Vector2(24, 24)), Color("7a1e1e"), false, 3.0)
	for i in 9:
		var r := _cell(i)
		RelevoBox.novo(UiTheme.B_CREME).draw(get_canvas_item(), r)
		_text(str(card[i]), r.get_center() + Vector2(0, 10), 26, Color("3a2018"), false)
		if mark[i]:
			draw_circle(r.get_center(), r.size.x * 0.38, Color(0.75, 0.15, 0.1, 0.55))
			draw_arc(r.get_center(), r.size.x * 0.38, 0, TAU, 24, Color("7a1e1e"), 3.0, true)
		if i == _flash and _flash_t > 0.0: draw_rect(r.grow(4), Color(UiTheme.GREEN, _flash_t * 2.0), false, 4.0)
	MgUi.combo(self, Vector2(W * 0.82, H * 0.5), cseq, cseq_t)
	MgUi.faixa(self, H - 42, 42, W, 0.6)
	_text(msg, Vector2(W / 2, H - 18), 15, msg_col)

func _text(s: String, c: Vector2, fs: int, col: Color, outline := true) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if outline: draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
