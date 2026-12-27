extends Control
## DOBRO OU NADA (25/12/2026, pedido do André): o Nelsinho gira uma moeda em pé no balcão.
## Escolha cara ou coroa, deslize o dedo pra girar e BATA A MÃO quando a sua face estiver de frente.
## Uma novidade por dobrada: 1ª só a moeda; 2ª o Fiado quer comer a nota (segure com o outro dedo); 3ª mais rápido e o Nelsinho apronta.

signal finished(result: Dictionary)

const D := "res://assets/ui/minigames/moeda/"
const F := {
	"nega": ["Tá com medo da moeda? Ela só tem dois lado, rapá!", "dn_nega"], "gira": ["Gira aí, rapá!", "dn_gira"],
	"g0": ["Ih, qualé! Essa moeda tá viciada, mermão!", "dn_ganhou0"], "g1": ["De novo?! Tu tá de sacanage comigo!", "dn_ganhou1"],
	"g2": ["Acabou, acabou! Tu me quebrou, cumpadi. Vou voltar a pé.", "dn_ganhou2"],
	"perdeu": ["Perdeu, playboy! Mas foi por pouquinho, papo reto.", "dn_perdeu"], "fiado": ["Eita, Fiado! Cospe a nota, cachorro! Já era, mermão, ele engoliu.", "dn_fiado"],
	"conta": ["Valeu, hein! Osvaldo, desconta aí do meu fiado!", "dn_conta"], "para": ["Vai correr? Medroso! Tá certo. Eu também corria.", "dn_para"],
	"deitou": ["Bobeou, a moeda deitou! Deitou, é da casa. A casa sô eu.", "dn_deitou"], "guarda": ["Olha o guarda!", "dn_guarda"]}
const VOLTAS := [1.15, 1.6, 2.1]      # giros por segundo em cada dobrada
const DURA := 6.0                     # depois disso a moeda deita
const RAIO := 60.0

var autoplay := false
var tem_conta := true          # o Nelsinho só paga o próprio fiado se tiver fiado
var aposta := 5.0
var valor := 5.0               # quanto está na mesa
var rodada := 0
var lado := 0                  # 0 cara, 1 coroa
var fase := "escolhe"          # escolhe | peteleco | gira | bate | ganhou | decide | perdeu | fim
var t := 0.0
var _t := 0.0
var gir := 0.0                 # ângulo da moeda (face: cos > 0 é cara)
var w := 0.0
var _hist := []                # [tempo, ângulo] do último instante (perdoa o atraso do dedo)
var saiu := 0
var segura := false            # nota presa
var mordida := 0.0             # 0 a 1: o Fiado comendo a nota
var como := ""
var ganho := 0.0
var done := false
var _dedo_n := -99
var _so_toque := false
var _ini := Vector2.ZERO
var _dedo_p := -99
var _bal := ["", 9.0, 0.0]
var _voz_ate := 0.0
var _est := []
var _tex := {}
var _font: Font
var _rects := []
var _guarda := -1.0
var _escuro := 0.0
var _tr := 0.0
var _auto_t := 0.0

func _init(p_aposta := 5.0) -> void: aposta = p_aposta; valor = p_aposta

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	for q in ["nelsinho", "cara", "coroa", "nota"]: _tex[q] = load(D + q + ".png")
	_tex["bg"] = load("res://assets/ui/minigames/balcao_vazio_bg.png"); _tex["mao"] = load("res://assets/ui/minigames/bancada/%s.png" % ("mao" if GS.current == "adilson" else "mao2"))
	_bgv = Vivo.fundo(self, _tex["bg"], "salao"); _gente = BarFundo.sorteia(["nelsinho", GS.current], 4)
	_tex["fiado"] = load("res://assets/ui/minigames/fiado_frente.png")
	_diz("nega")

func onde_onomato() -> Vector2: return Vector2(-1, -1)
func _hand() -> float: return float(GS.f("mg_handicap", 0.0))
func _vai(f: String) -> void: fase = f; t = 0.0
func _diz(k: String) -> void:
	var a: Array = F[k]; var cam := "res://assets/audio/vox/nelsinho/%s.ogg" % a[1]; var dur := 1.8
	if ResourceLoader.exists(cam): dur = (load(cam) as AudioStream).get_length()
	if autoplay and not Pc.foto(): dur = 0.1
	else: Sfx.say("nelsinho", a[1])
	_voz_ate = _t + dur + 0.1; _bal = [a[0], _t, _t + dur + 0.3]
func _calado() -> bool: return _t >= _voz_ate
func _estoura(txt: String, p: Vector2, fs: int, cor: Color, dur := 1.0) -> void: _est.append({"txt": txt, "p": p, "fs": fs, "cor": cor, "t": 0.0, "dur": dur})

func _chao() -> float: return size.y * 0.80
func _moeda() -> Vector2: return Vector2(size.x * 0.66, _chao() - RAIO)
func _nota() -> Vector2: return Vector2(size.x * 0.20, size.y * 0.87)
func tem_fiado() -> bool: return rodada >= 1
static func face(a: float) -> int: return 0 if cos(a) >= 0.0 else 1

# ------------------------------------------------------------ JOGO
func _process(delta: float) -> void:
	var d := minf(delta, 0.1)
	_t += d; t += d; _tr = maxf(0.0, _tr - d * 3.0); _escuro = move_toward(_escuro, 0.0, d * 1.6)
	for e: Dictionary in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e: Dictionary) -> bool: return float(e["t"]) < float(e["dur"]))
	if done: queue_redraw(); return
	match fase:
		"escolhe":
			if autoplay and t > 0.2: _escolhe(randi() % 2)
		"peteleco":
			if autoplay and t > 0.2: _gira(1.0)
		"gira": _girando(d)
		"bate":
			if t > 0.9: _confere()
		"ganhou":
			if t > 1.0 and _calado():
				if rodada >= 2: como = "quebrou"; ganho = valor; _fim()
				else: _vai("decide")
		"decide":
			if autoplay and t > 0.2: _decide(randf() < 0.6)
		"perdeu":
			if t > 1.6 and _calado(): _fim()
		"parou":
			if t > 0.6 and _calado(): _fim()
	queue_redraw()

func _girando(d: float) -> void:
	w = move_toward(w, w0() * 0.7, d * w0() * 0.06)
	gir += w * TAU * d
	_hist.append([_t, gir]); while _hist.size() > 0 and _t - float(_hist[0][0]) > 0.07: _hist.pop_front()
	if tem_fiado():
		if autoplay: segura = true
		var antes := mordida
		mordida = clampf(mordida + (-d * 1.6 if segura else d / 1.7), 0.0, 1.0)
		if antes < 0.35 and mordida >= 0.35: Sfx.play("latido", -8)
		if mordida >= 1.0: Sfx.play("mastiga", -2); _perde("fiado"); return
	if rodada == 2 and _guarda < 0.0 and t > 1.5: _guarda = t; _escuro = 1.0; _diz("guarda")
	if autoplay:
		_auto_t += d
		if _auto_t > 1.0 and (face(gir) == lado or randf() < 0.02): _auto_t = 0.0; _bate(); return
	if t > DURA: _perde("deitou")

func w0() -> float: return VOLTAS[rodada] * clampf(1.0 + 0.08 * _hand(), 0.85, 1.25)

func _escolhe(i: int) -> void: lado = i; Sfx.play("clique", -6); _vai("peteleco"); _diz("gira")

func _gira(forca: float) -> void:
	w = w0() * clampf(forca, 0.9, 1.15); gir = randf() * TAU; mordida = 0.0; _hist = []; _guarda = -1.0
	_est.clear(); Sfx.play("moedas", -6); _vai("gira")

func _bate() -> void:
	if fase != "gira" or t < 0.5: return
	saiu = face(gir)
	for h in _hist: if face(h[1]) == lado: saiu = lado        # o dedo chega um tiquinho atrasado: na dúvida, é seu
	Sfx.play("soco_mesa", -2); Input.vibrate_handheld(60); _tr = 1.0; _vai("bate")

func _confere() -> void:
	if saiu != lado: _perde("conta" if (tem_conta and randf() < 0.45) else "perdeu"); return
	valor *= 2.0; _vai("ganhou"); _diz("g%d" % rodada)
	Sfx.play("vitoria" if rodada == 2 else "premio", -5)
	_estoura("DOBROU: R$ %d!" % int(valor), Vector2(size.x * 0.72, size.y * 0.53), 34, Color("2fb457"), 1.8)

func _perde(c: String) -> void:
	_est.clear(); como = c; ganho = 0.0; _vai("perdeu"); _diz(c)
	Sfx.play("meme_trombone", -6)
	_estoura({"fiado": "O FIADO COMEU!", "deitou": "A MOEDA DEITOU!", "conta": "PAGOU A CONTA DELE!", "perdeu": "DEU %s!" % ["CARA", "COROA"][saiu]}[c], Vector2(size.x * 0.72, size.y * 0.53), 32, Color("ff5a3c"), 2.4)

func _decide(dobra: bool) -> void:
	if dobra:
		rodada += 1; _vai("escolhe"); mordida = 0.0; Sfx.play("clique", -6)
		if not autoplay: _estoura("O FIADO QUER A NOTA!" if rodada == 1 else "MAIS RÁPIDO!", Vector2(size.x * 0.66, 74), 20, Color("ff9a1f"), 2.2)
	else: como = "parou"; ganho = valor; _diz("para"); _vai("parou"); Sfx.play("moedas", -4)

func _fim() -> void:
	if done: return
	done = true
	finished.emit({"win": ganho > 0.0, "ganho": ganho, "como": como, "score": rodada + (1 if ganho > 0.0 else 0), "aposta": aposta})

# ------------------------------------------------------------ TOQUE (dois dedos)
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or done: return
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch: _so_toque = true; _toque(e.index, e.position, e.pressed)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not _so_toque: _toque(-1, e.position, e.pressed)
	elif e is InputEventKey and not e.echo:
		if e.keycode == KEY_A: segura = e.pressed
		elif e.pressed and e.keycode in [KEY_SPACE, KEY_E]:
			if fase == "peteleco": _gira(1.0)
			else: _bate()

func _toque(id: int, p: Vector2, on: bool) -> void:
	if not on:
		if id == _dedo_n: _dedo_n = -99; segura = false
		if id == _dedo_p:
			_dedo_p = -99
			if fase == "peteleco": _gira(clampf(p.distance_to(_ini) / 90.0, 0.9, 1.15))
		return
	if tem_fiado() and fase in ["escolhe", "peteleco", "gira"] and p.distance_to(_nota()) < 84.0 and _dedo_n == -99: _dedo_n = id; segura = true; return
	match fase:
		"escolhe", "decide":
			if t < 0.3: return
			for i in _rects.size():
				if (_rects[i] as Rect2).grow(4).has_point(p):
					if fase == "escolhe": _escolhe(i)
					else: _decide(i == 0)
					return
		"peteleco":
			if _dedo_p == -99: _dedo_p = id; _ini = p
		"gira":
			if tem_fiado() and p.x < size.x * 0.4: return      # errou a nota: não vira tapa na moeda
			_bate()

func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_FOCUS_OUT or q == NOTIFICATION_WM_WINDOW_FOCUS_OUT: _dedo_n = -99; _dedo_p = -99; segura = false

# ------------------------------------------------------------ DESENHO
var _bgv: Vivo.Fundo
var _gente: Array = []
func _draw() -> void:
	var W := size.x; var H := size.y; var sh := Vector2(0, randf_range(-5, 5)) * _tr
	draw_set_transform(sh)
	var bk := maxf(W / 688.0, H / 384.0) * 688.0 / float(_tex["bg"].get_width())
	var bs: Vector2 = Vector2(_tex["bg"].get_size()) * bk
	var bo := Vector2((W - bs.x) / 2.0, H - bs.y); _bgv.poe(bo + sh, bk)
	Vivo.rua_da_porta(self, bk, bo, _t); BarFundo.desenha(self, bk, bo, _t, _gente, "festa" if fase == "ganhou" else "", t)
	# Nelsinho do outro lado do balcão
	var perdeu_ele := fase == "ganhou" or (fase == "decide")
	var q: int = (clampi(int(t * 9.0), 0, 8) if fase == "ganhou" else 8) if perdeu_ele else (int(_t * 9.0) % 9 if not _calado() else [0, 0, 6, 7, 0, 0, 8, 7][int(_t * 3.0) % 8])
	var topo := H * 0.735
	draw_texture_rect_region(_tex["nelsinho"], Rect2(W * 0.40 - 112.0, topo - 224.0, 224, 224), Rect2(q * 224, 224 if perdeu_ele else 0, 224, 224))
	# tampo do balcão por cima dele
	var src_y: float = (topo - (H - bs.y)) / bk
	draw_texture_rect_region(_tex["bg"], Rect2(0, topo, W, H - topo), Rect2((W - bs.x) / -2.0 / bk, src_y, W / bk, (H - topo) / bk))
	_a_nota()
	_a_moeda()
	draw_set_transform(Vector2.ZERO)
	if _escuro > 0.0: draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.01, 0.03, 0.88 * minf(1.0, _escuro * 1.6)))
	if _t < float(_bal[2]): MgUi.balao(self, Vector2(W * 0.40 + 62.0, topo - 172.0), _bal[0], 250.0, 17, 1, clampf((_t - float(_bal[1])) / 0.15, 0, 1), Color("a8322a"))
	for e: Dictionary in _est: MgUi.estouro(self, e["p"], e["txt"], e["fs"], e["cor"], e["t"], e["dur"])
	_hud(W, H)

func _a_nota() -> void:
	var n := _nota(); var com := como == "fiado" and fase == "perdeu"
	if tem_fiado():      # focinho do Fiado na beira do balcão
		var f := clampf(mordida * 1.15, 0.0, 1.0) if not com else 1.0
		var x := lerpf(-70.0, n.x - 26.0, f)
		var fq := int(_t * (12.0 if com else 7.0)) % 9
		draw_texture_rect_region(_tex["fiado"], Rect2(x - 74.0, n.y - 112.0, 148, 125), Rect2(fq * 128, 108 if com else 0, 128, 108))
	if com or (fase == "perdeu" and t > 0.8): return
	var p := n
	if fase == "perdeu": p = n.lerp(Vector2(size.x * 0.40, size.y * 0.55), clampf(t / 0.8, 0, 1))
	var sz := Vector2(118, 86) * 0.92
	draw_texture_rect(_tex["nota"], Rect2(p - sz / 2.0 + Vector2(3, 5), sz), false, Color(0, 0, 0, 0.3))
	draw_texture_rect(_tex["nota"], Rect2(p - sz / 2.0, sz), false)
	_text("R$ %d" % int(valor), p + Vector2(0, 8), 24, Color.WHITE)
	if tem_fiado() and fase in ["escolhe", "peteleco", "gira"]:
		if segura: draw_texture_rect(_tex["mao"], Rect2(p + Vector2(-70, -46), Vector2(130, 130)), false)
		else:
			var pul := fmod(_t * 1.6, 1.0)
			draw_arc(p, 46.0 + 16.0 * pul, 0, TAU, 32, Color(UiTheme.RED if mordida > 0.35 else UiTheme.YELLOW, 1.0 - pul), 5.0, true)
			_text("SEGURE!", p + Vector2(0, -44), 18, UiTheme.YELLOW)

func _a_moeda() -> void:
	var c := _moeda()
	draw_set_transform(Vector2(c.x, _chao()), 0, Vector2(1, 0.2)); draw_circle(Vector2.ZERO, RAIO * (0.4 + 0.6 * absf(cos(gir))), Color(0, 0, 0, 0.45)); draw_set_transform(Vector2.ZERO)
	var fr := 0; var sx := 1.0; var sy := 1.0; var cy := c.y
	match fase:
		"gira": fr = face(gir); sx = maxf(0.07, absf(cos(gir))); c.x += sin(_t * 2.0) * 14.0
		"peteleco": fr = lado; sx = 1.0
		"escolhe": fr = int(_t * 1.2) % 2
		"bate", "ganhou", "decide", "parou": fr = saiu; sy = 0.55; cy = _chao() - RAIO * 0.4
		"perdeu": fr = saiu; sy = 0.35 if como == "deitou" else 0.55; cy = _chao() - RAIO * 0.4
	if fase == "bate" and t < 0.55:
		draw_texture_rect(_tex["mao"], Rect2(c.x - 96.0, _chao() - 116.0 - 60.0 * maxf(0.0, 0.12 - t) / 0.12, 180, 180), false); return
	var tx: Texture2D = _tex[["cara", "coroa"][fr]]; var r := Rect2(c.x - RAIO * sx, cy - RAIO * sy, RAIO * 2.0 * sx, RAIO * 2.0 * sy)
	if sx < 0.2: draw_rect(r, Color("b8862a")); draw_rect(r, Color("4a3210"), false, 2.0)
	else: draw_texture_rect(tx, r, false)
	if fase == "gira" and fr == lado: draw_arc(Vector2(c.x, cy), RAIO + 9.0, 0, TAU, 44, Color(UiTheme.GREEN, 0.25 + 0.6 * absf(cos(gir))), 4.0, true)

func _hud(W: float, H: float) -> void:
	MgUi.faixa(self, 0, 32, W, 0.75)
	var m: String = {"escolhe": "CARA OU COROA?", "peteleco": "DESLIZE O DEDO PRA GIRAR A MOEDA", "gira": "BATA A MÃO QUANDO APARECER: %s" % ["CARA (o cachorro)", "COROA (o chope)"][lado],
		"bate": "...", "ganhou": "DOBROU!", "decide": "E agora?", "perdeu": "PERDEU!", "parou": "EMBOLSOU!"}.get(fase, "")
	_text(m, Vector2(W / 2, 22), MgUi.cabe(m, W - 40, 18), UiTheme.YELLOW)
	if fase == "gira": draw_rect(Rect2(0, 32, W * clampf(1.0 - t / DURA, 0, 1), 6), UiTheme.YELLOW if t < DURA - 2.0 else UiTheme.RED)
	_rects.clear()
	if fase in ["escolhe", "decide"]:
		var tx := [["CARA", "cara"], ["COROA", "coroa"]] if fase == "escolhe" else [["DOBRAR (R$ %d)" % int(valor * 2.0), ""], ["EMBOLSAR R$ %d" % int(valor), ""]]
		var bw := minf(230.0, W * 0.3); var x0 := W - 2.0 * bw - 24.0
		for i in 2:
			var r := Rect2(x0 + i * (bw + 10.0), H - 74.0, bw, 62); _rects.append(r)
			RelevoBox.novo(UiTheme.B_CREME).draw(get_canvas_item(), r)
			var dx := 0.0
			if tx[i][1] != "": draw_texture_rect(_tex[tx[i][1]], Rect2(r.position + Vector2(8, 6), Vector2(48, 48)), false); dx = 24.0
			var fs := MgUi.cabe(tx[i][0], bw - 20.0 - dx * 2.0, 19); var lw := _font.get_string_size(tx[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(_font, Vector2(r.get_center().x + dx - lw / 2.0, r.get_center().y + 7), tx[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("2a1a10"))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var lw := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(lw / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(lw / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
