extends Control
## GERADOR DE DESCULPAS DO TONHÃO (21/12/2026)
## O carro não ficou pronto. O Tonhão monta a desculpa na hora, com 3 cartas: CULPADO + MOTIVO + PRAZO.
## Cada carta tem credibilidade (c) e absurdo (a). O "desconfiômetro" do cliente mexe a cada carta.
## Desculpa absurda demais vira lenda ("ninguém inventaria isso"); carta repetida o cliente lembra.
## O relógio corre em cada fileira: demorou, o Tonhão gagueja e sai a primeira coisa que vier.

signal finished(result: Dictionary)

const CULPADO := [
	["da peça", 2, 0], ["do fornecedor de São Paulo", 2, 1], ["de Santo Expedito", 1, 2], ["do Fiado", 0, 3],
	["do Adilson", 2, 1], ["da minha sogra", 1, 2], ["do Vardeci", 2, 1], ["do governo", 1, 1],
	["da Petrobras", 1, 2], ["do horóscopo", 0, 3],
]
const MOTIVO := [
	["que mandou errado", 2, 0], ["que caiu no rio", 1, 2], ["que tá presa na alfândega", 2, 1], ["que o Fiado comeu", 0, 3],
	["que entrou de greve", 1, 2], ["que foi pro velório do Juvêncio", 1, 2], ["que tá de quarentena", 1, 2],
	["que sumiu no apagão de quarta", 1, 2], ["que a Zuleide disse que hoje não pode", 0, 3],
	["que veio com o manual em japonês", 1, 2], ["que o Firmino sentou em cima", 0, 3],
]
const PRAZO := [
	["amanhã cedo", 2, 0], ["depois do jogo", 1, 1], ["quando chover", 0, 3], ["segunda sem falta", 2, 0],
	["antes do Natal (não disse qual)", 0, 3], ["quando o Adilson me pagar", 0, 3], ["hoje à noite, juro", 1, 1],
	["na lua cheia", 0, 3],
]
const ROTULO := ["A CULPA É...", "PORQUE...", "FICA PRONTO..."]
const GAGUEJO := ["É... é... é...", "Então... veja bem...", "Olha só que coisa..."]

var cliente := ""
var labia := 3
var autoplay := false
var fila := 0                  # 0 culpado, 1 motivo, 2 prazo
var ofertas := []              # 3 cartas da fileira atual
var escolhas := []             # cartas escolhidas
var rects := []
var tempo := 0.0
var tempo_max := 5.0
var msg := ""
var done := false
var acreditou := false
var _font: Font
var _bg: Texture2D
var _flash := 0.0
var _auto_t := 0.0
var _rev := 0.0                # contagem do suspense no fim
var _pulse := 0.0

func _init(p_cliente: String, p_labia: int) -> void:
	cliente = p_cliente; labia = p_labia

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = ThemeDB.fallback_font
	tempo_max = clampf(5.5 - 0.6 * float(GS.f("mg_handicap", 0.0)), 3.0, 5.5)
	_nova_fila()

static func usadas() -> Array: return GS.f("desc_usadas", [])

func _nova_fila() -> void:
	var pool: Array = [CULPADO, MOTIVO, PRAZO][fila].duplicate()
	var hoje: int = int(GS.f("dia", 7))
	pool = pool.filter(func(c): return not ("apagão" in String(c[0]) and hoje < 4) and not ("velório" in String(c[0]) and hoje < 5))   # só cita o que já aconteceu
	pool.shuffle()
	ofertas = pool.slice(0, 3)
	tempo = tempo_max
	msg = ["Inventa rápido: de quem é a culpa?", "E o motivo? Capricha.", "Agora o prazo. O cliente tá batendo o pé."][fila]

## chance de o cliente acreditar com as cartas escolhidas até agora (o desconfiômetro)
func chance() -> float:
	var c := 0; var a := 0; var rep := 0
	for k in escolhas:
		c += int(k[1]); a += int(k[2])
		if usadas().has(String(k[0])): rep += 1
	var p := 0.15 + 0.11 * c + 0.05 * labia - 0.22 * rep
	if escolhas.size() == 3 and a >= 7: p += 0.3          # tão absurda que só pode ser verdade
	return clampf(p, 0.05, 0.95)

func _process(delta: float) -> void:
	_flash = maxf(0.0, _flash - delta * 3.0)
	_pulse += delta
	if done:
		if _rev > 0.0:
			_rev -= delta
			if _rev <= 0.0: _revela()
		queue_redraw(); return
	tempo -= delta
	if autoplay:
		_auto_t += delta
		if _auto_t > 0.5:
			_auto_t = 0.0; _escolhe(randi() % 3)
	if tempo <= 0.0 and not done:
		msg = GAGUEJO[randi() % GAGUEJO.size()]
		Sfx.play("meme_boing", -6)
		_escolhe(randi() % 3)
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	var toque: bool = (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if not toque or done: return
	for i in rects.size():
		if (rects[i] as Rect2).has_point(e.position):
			_escolhe(i); accept_event(); return

func _escolhe(i: int) -> void:
	if done or i >= ofertas.size(): return
	var k: Array = ofertas[i]
	escolhas.append(k)
	_flash = 1.0
	Sfx.play("chave", -4)
	if usadas().has(String(k[0])): msg = "O cliente estreitou os olhos: 'essa aí você já usou...'"
	elif int(k[2]) >= 3: msg = "O cliente arregalou o olho. Ninguém inventaria uma dessas."
	fila += 1
	if fila >= 3:
		done = true
		msg = "O cliente pensa..."
		_rev = 1.4
		return
	_nova_fila()

func _revela() -> void:
	var p := chance()
	acreditou = randf() < p
	Sfx.play("vitoria" if acreditou else "fracasso", -4)
	msg = "ACREDITOU!" if acreditou else "NÃO COLOU!"
	var lista: Array = usadas()
	for k in escolhas:
		if not lista.has(String(k[0])): lista.append(String(k[0]))
	GS.setf("desc_usadas", lista)
	var absurdo := 0
	for k in escolhas: absurdo += int(k[2])
	await get_tree().create_timer(1.3).timeout
	if is_inside_tree():
		finished.emit({"win": acreditou, "frase": frase(), "absurdo": absurdo, "chance": p, "score": 1 if acreditou else 0})

func frase() -> String:
	if escolhas.size() < 3: return ""
	return "Foi culpa %s, %s. Fica pronto %s." % [escolhas[0][0], escolhas[1][0], escolhas[2][0]]

# ------------------------------------------------------------------ desenho
func _draw() -> void:
	var W := size.x; var H := size.y
	if _bg == null and ResourceLoader.exists("res://assets/ui/minigames/motor_bg.png"):
		_bg = load("res://assets/ui/minigames/motor_bg.png")
	if _bg: MgUi.cover(self, _bg, W, H, Color(0.55, 0.5, 0.48))
	else: draw_rect(Rect2(0, 0, W, H), Color("2a2018"))
	MgUi.faixa(self, 0, 54, W)
	_text("A DESCULPA DO TONHÃO", Vector2(W / 2, 22), 18, UiTheme.YELLOW)
	_text("Cliente: %s   •   Lábia %d" % [GS.NAMES.get(cliente, cliente), labia], Vector2(W / 2, 44), 12, UiTheme.CREAM)
	# a frase sendo montada
	var monta := ""
	if escolhas.size() >= 1: monta = "Foi culpa " + String(escolhas[0][0])
	if escolhas.size() >= 2: monta += ", " + String(escolhas[1][0])
	if escolhas.size() >= 3: monta += ". Fica pronto " + String(escolhas[2][0])
	var fy := 74.0
	draw_rect(Rect2(16, fy, W - 32, 46), Color(0.05, 0.03, 0.02, 0.7))
	_text(("\"" + monta.strip_edges() + "...\"") if monta != "" else "\"Ô, então, sobre o seu carro...\"", Vector2(W / 2, fy + 28), 13, UiTheme.CREAM)
	# desconfiômetro
	var my := fy + 58
	var p := chance() if escolhas.size() > 0 else 0.15 + 0.05 * labia
	_text("DESCONFIÔMETRO", Vector2(W / 2, my + 10), 11, Color(UiTheme.CREAM, 0.8))
	var mw := minf(360.0, W - 60); var mx := (W - mw) / 2
	draw_rect(Rect2(mx, my + 16, mw, 12), Color("2a1e18"))
	draw_rect(Rect2(mx, my + 16, mw * p, 12), UiTheme.RED.lerp(UiTheme.GREEN, p))
	draw_rect(Rect2(mx, my + 16, mw, 12), UiTheme.CREAM, false, 1.5)
	_text("desconfia", Vector2(mx + 30, my + 44), 10, UiTheme.RED.lightened(0.3))
	_text("acredita", Vector2(mx + mw - 28, my + 44), 10, UiTheme.GREEN.lightened(0.3))
	rects.clear()
	if not done:
		# rótulo da fileira + relógio
		var ry := my + 62
		_text(ROTULO[fila], Vector2(W / 2, ry), 16, UiTheme.YELLOW)
		var tw := minf(300.0, W - 80)
		draw_rect(Rect2((W - tw) / 2, ry + 8, tw * clampf(tempo / tempo_max, 0, 1), 5), UiTheme.YELLOW if tempo > 1.5 else UiTheme.RED)
		# três cartas
		var cw := minf(200.0, (W - 48) / 3.0); var ch := clampf(H - (ry + 26) - 48, 60.0, 110.0)
		var cy := ry + 26
		var gap := (W - cw * 3) / 4.0
		for i in ofertas.size():
			var r := Rect2(gap + i * (cw + gap), cy, cw, ch)
			rects.append(r)
			var k: Array = ofertas[i]
			var rep: bool = usadas().has(String(k[0]))
			RelevoBox.novo(UiTheme.B_CREME).draw(get_canvas_item(), Rect2(r.position - Vector2(3, 3), r.size + Vector2(6, 11)))
			draw_rect(Rect2(r.position, Vector2(cw, 18)), [Color("b8452f"), Color("2f6fb8"), Color("3c8a3a")][fila])
			_text(["CULPADO", "MOTIVO", "PRAZO"][fila], r.position + Vector2(cw / 2, 13), 10, Color.WHITE)
			_wrap(String(k[0]), Rect2(r.position + Vector2(6, 24), Vector2(cw - 12, ch - 40)), 13, Color("2a1a10"))
			if rep: _text("(já usou)", r.position + Vector2(cw / 2, ch - 8), 13, Color("9c2616"))
			elif int(k[2]) >= 3: _text("absurda!", r.position + Vector2(cw / 2, ch - 8), 13, Color("6d2a92"))
	else:
		var big := msg
		var col := UiTheme.CREAM
		if msg == "ACREDITOU!": col = UiTheme.GREEN.lightened(0.2)
		elif msg == "NÃO COLOU!": col = UiTheme.RED.lightened(0.2)
		_text(big, Vector2(W / 2, H * 0.62), 30 if big.length() < 14 else 18, col)
		_wrap(frase(), Rect2(30, H * 0.68, W - 60, 60), 14, UiTheme.CREAM)
	MgUi.faixa(self, H - 40, 40, W, 0.6)
	_text(msg if not done else "", Vector2(W / 2, H - 16), 13, UiTheme.CREAM.lerp(UiTheme.YELLOW, _flash))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if col.get_luminance() > 0.3: draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.8))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _wrap(s: String, r: Rect2, fs: int, col: Color) -> void:
	var linhas: Array = []; var cur := ""
	for w in s.split(" "):
		var tst := (cur + " " + w).strip_edges()
		if _font.get_string_size(tst, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > r.size.x and cur != "":
			linhas.append(cur); cur = w
		else: cur = tst
	if cur != "": linhas.append(cur)
	var y := r.position.y + fs + 2
	for l in linhas:
		var w2 := _font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(_font, Vector2(r.position.x + (r.size.x - w2) / 2, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		y += fs + 4
