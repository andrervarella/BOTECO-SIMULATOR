extends Control
## BANCADA DA GAMBIARRA (25/12/2026, pedido do André): o Beto do Rolo monta celular Frankenstein pro estoque da loja.
## Um dedo SEGURA a carcaça (senão ela foge), o outro arrasta a peça, que vem balançando: solte quando ela estiver RETA.
## Encaixou torto não perde: vira defeito, e o Beto vende o defeito como "função".
## Uma novidade por aparelho: 1º só segurar e encaixar; 2º a carcaça esquenta; 3º mais peças e mais rápido.

signal finished(result: Dictionary)

const D := "res://assets/ui/minigames/bancada/"
const TAM := Vector2(168, 300)
## peça: centro do encaixe na carcaça, onde espera na bandeja (cenário 688x384), nome do defeito
const PECAS := {
	"bateria": {"c": Vector2(84, 205), "b": Vector2(516, 204), "d": "BATERIA DURA ATÉ O ALÔ"},
	"camera": {"c": Vector2(45, 53), "b": Vector2(491, 116), "d": "SÓ FILMA O PÉ"},
	"som": {"c": Vector2(126, 48), "b": Vector2(541, 116), "d": "SÓ TOCA FORRÓ"},
	"chip": {"c": Vector2(84, 118), "b": Vector2(596, 116), "d": "ESCREVE PENSÃO EM TUDO"},
	"tela": {"c": Vector2(84, 151), "b": Vector2(540, 212), "d": "TELA DE PONTA-CABEÇA"}}
const APARELHOS := [["bateria", "tela"], ["bateria", "camera", "tela"], ["bateria", "som", "chip", "tela"]]
const FREGUES := ["genivaldo", "cotinha", "firmino"]
const F_OK := {"genivaldo": "Funcionou! Agora eu ligo pra ex e ela desliga em alta definição.", "cotinha": "Ai, que beleza! Agora eu fofoco com foto.", "firmino": "Uai, dá até pra ver a carta do parceiro aqui!"}
const F_RUIM := {"genivaldo": "Esse celular tá mais tonto que eu!", "cotinha": "Credo! Nem pra fofoca isso serve!", "firmino": "Ô trem ruim, sô! O orelhão era melhor."}
const B_DEF := {"bateria": "A bateria só dura até o alô? É economia, uai! Cê fala menos e gasta menos.", "camera": "Filma só o pé? É modo sapato, fii! Tá na moda.",
	"tela": "Tela de ponta-cabeça é pra ler deitado. Isso é conforto, rapaz do céu!", "som": "Só toca forró? Cê devia era pagar mais caro!", "chip": "Escreve pensão em tudo? É pra lembrar das conta. Função família!"}
const B_OK := ["Óia que belezura! Nem parece que era quatro celular diferente.", "Cê tá doido! Esse aí eu vendo como novo. Novo pra quem compra."]
const B_OI := "Ó, segura a carcaça com um dedo e encaixa a peça com o outro. É facin, fii."
const B_DEV := "Devolução não tem, fii. Tem é aprendizado."
const RETO := deg_to_rad(13.0)       # até aqui o encaixe é perfeito
const PERTO := 52.0                  # distância pra encaixar
const PAGA := [5.0, 2.0, 0.0]        # por aparelho: sem defeito, um defeito, dois ou mais

var autoplay := false
var total := 3
var ap := 0                    # aparelho da vez
var feitas := []               # [{id, ang, torta}]
var arrasta := false
var pos := Vector2.ZERO        # peça na mão
var ang := 0.0
var seg_e := false             # segurando a carcaça
var calor := 0.0
var queimou := 0.0
var fase := "oi"               # oi | monta | fecha | teste | fim
var t := 0.0
var _t := 0.0
var perfeitos := 0
var defeitos := []
var dinheiro := 0.0
var vendidos := 0
var done := false
var _dedo_e := -99
var _dedo_d := -99
var _so_toque := false
var _bal := {}                 # quem -> [texto, início, fim]
var _voz_ate := 0.0
var _avisou := {}
var _est := []
var _tex := {}
var _font: Font
var _k := 1.0
var _off := Vector2.ZERO
var _foge := 1.0               # quanto a carcaça escorrega (0 presa, 1 solta)
var _bate := 0.0
var _passo := 0                # passo do teste
var _ultimo := 0.0
var _auto_t := 0.0

func _init(n := 3) -> void: total = clampi(n, 1, 3)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	for q in ["mesa", "beto", "mao", "pe", "carcaca0", "carcaca1", "carcaca2"] + PECAS.keys(): _tex[q] = load(D + q + ".png")
	if GS.current != "adilson": _tex["mao"] = load(D + "mao2.png")
	for f in FREGUES: _tex[f] = load("res://assets/portraits/%s.png" % f)
	_mede(); _volta_peca()
	_diz("beto", B_OI, "gb_oi")

func onde_onomato() -> Vector2: return Vector2(-1, -1)
func _hand() -> float: return float(GS.f("mg_handicap", 0.0))
func lista() -> Array: return APARELHOS[ap]
func atual() -> String: return lista()[feitas.size()] if feitas.size() < lista().size() else ""
func _vai(f: String) -> void: fase = f; t = 0.0

func _diz(quem: String, txt: String, voz: String) -> void:
	var dur := 1.8; var cam := "res://assets/audio/vox/%s/%s.ogg" % [quem, voz]
	if ResourceLoader.exists(cam): dur = (load(cam) as AudioStream).get_length()
	if autoplay: dur = 0.1
	else: Sfx.say(quem, voz)
	_voz_ate = _t + dur + 0.15; _bal = {quem: [txt, _t, _t + dur + 0.3]}

func _calado() -> bool: return _t >= _voz_ate
func _estoura(txt: String, p: Vector2, fs: int, cor: Color, dur := 1.0) -> void: _est.append({"txt": txt, "p": p, "fs": fs, "cor": cor, "t": 0.0, "dur": dur})

# ------------------------------------------------------------ LUGARES
func _mede() -> void:
	_k = maxf(size.x / 688.0, size.y / 384.0)
	_off = Vector2((size.x - 688.0 * _k) / 2.0, (size.y - 384.0 * _k) / 2.0)
func _esc() -> float: return (size.y - 52.0) / 300.0
func _centro() -> Vector2:
	var c := Vector2(_off.x + 281.0 * _k, 40.0 + 150.0 * _esc())
	return c + Vector2(sin(_t * 3.1) * 30.0, cos(_t * 2.3) * 13.0) * _foge
func _giro() -> float: return sin(_t * 2.7) * 0.14 * _foge
func _encaixe(id: String) -> Vector2: return _centro() + ((Vector2(PECAS[id]["c"]) - TAM / 2.0) * _esc()).rotated(_giro())
func _bandeja(id: String) -> Vector2: return _off + Vector2(PECAS[id]["b"]) * _k
func _volta_peca() -> void: arrasta = false; _dedo_d = -99; if atual() != "": pos = _bandeja(atual())
func reta() -> bool: return absf(ang) <= RETO
func perto() -> bool: return atual() != "" and pos.distance_to(_encaixe(atual())) < PERTO

# ------------------------------------------------------------ JOGO
func _process(delta: float) -> void:
	var d := minf(delta, 0.1)
	_t += d; t += d; _bate = maxf(0.0, _bate - d * 4.0); queimou = maxf(0.0, queimou - d)
	for e: Dictionary in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e: Dictionary) -> bool: return float(e["t"]) < float(e["dur"]))
	if done: queue_redraw(); return
	_mede()
	if queimou > 0.0: seg_e = false
	_foge = move_toward(_foge, 0.0 if (seg_e or fase in ["fecha", "teste", "fim"]) else 1.0, d * (6.0 if seg_e else 2.5))
	var vel := 2.1 + 0.45 * ap + 0.35 * _hand()
	ang = deg_to_rad(44.0) * sin(_t * vel)
	if fase == "oi":
		if t > 0.6 and _calado(): _vai("monta")
	if fase in ["oi", "monta"]:
		if ap >= 1:      # do segundo aparelho em diante a carcaça esquenta
			calor = clampf(calor + (d / 5.0 if seg_e else -d / 1.5), 0.0, 1.0)
			if calor > 0.72 and not _avisou.has("quente") and _calado(): _avisou["quente"] = true; _diz("beto", "Solta, solta! Tá esquentando o trem!", "gb_quente")
			if calor >= 1.0:
				calor = 0.45; queimou = 0.9; seg_e = false; _dedo_e = -99; Input.vibrate_handheld(80)
				Sfx.play("chia", -4); _estoura("QUEIMOU O DEDO!", _centro(), 28, Color("ff5a3c")); _volta_peca()
		if not arrasta and atual() != "": pos = pos.lerp(_bandeja(atual()), 1.0 - exp(-d * 14.0))
		if autoplay: _auto(d)
	elif fase == "fecha":
		if t > 0.7: _vai("teste"); _passo = 0
	elif fase == "teste": _teste()
	queue_redraw()

func _auto(d: float) -> void:
	seg_e = calor < 0.8; _auto_t += d
	if fase != "monta" or atual() == "": return
	arrasta = true; pos = pos.lerp(_encaixe(atual()), 0.3)
	if _auto_t > 0.5 and perto() and seg_e and (reta() or randf() < 0.03): _auto_t = 0.0; _solta()

func _solta() -> void:
	if not arrasta: return
	arrasta = false; _dedo_d = -99
	if not perto(): Sfx.play("desliza", -12); return
	var id := atual()
	if _foge > 0.35:
		Sfx.play("meme_boing", -6); _estoura("ESCORREGOU!", _encaixe(id), 26, Color("ff9a1f"))
		if not _avisou.has("foge") and _calado(): _avisou["foge"] = true; _diz("beto", "Segura a carcaça, homem! Ela foge!", "gb_foge")
		return
	var ok := reta()
	feitas.append({"id": id, "ang": 0.0 if ok else ang, "torta": not ok}); _bate = 1.0; Input.vibrate_handheld(35)
	if ok: perfeitos += 1; Sfx.play("chave", -2); Sfx.play("combo", -9); _estoura("CLEC!", _encaixe(id), 32, Color("2fb457"), 0.8)
	else: defeitos.append(id); Sfx.play("meme_bonk", -4); _estoura("FICOU TORTO!", _encaixe(id), 28, Color("8a4ce0"), 0.9)
	if atual() == "": _vai("fecha"); seg_e = false; _dedo_e = -99
	else: pos = _bandeja(atual())

## o freguês testa: mostra o defeito, reclama (ou não) e o Beto inventa a "função"
func _teste() -> void:
	var ds := feitas.filter(func(f): return f["torta"]); var n := ds.size(); var fg: String = FREGUES[ap % 3]
	if not _calado() or t < 0.5: return
	match _passo:
		0:
			if n > 0:
				_estoura(PECAS[ds[0]["id"]]["d"] + "!", Vector2(size.x / 2, 78), 25, Color("8a4ce0"), 1.7)
				Sfx.play({"bateria": "motor_falha", "camera": "meme_scratch", "tela": "meme_boing", "som": "meme_tada", "chip": "catraca"}[ds[0]["id"]], -5)
			else: _estoura("FUNCIONA!", Vector2(size.x / 2, 78), 34, Color("2fb457"), 1.5); Sfx.play("premio", -4)
			t = -1.1 if not autoplay else 0.45
		1: _diz(fg, F_OK[fg] if n == 0 else F_RUIM[fg], "gf_ok" if n == 0 else "gf_ruim")
		2:
			if n == 0: _diz("beto", B_OK[ap % 2], "gb_ok%d" % (ap % 2))
			elif n == 1: _diz("beto", B_DEF[ds[0]["id"]], "gb_d_" + String(ds[0]["id"]))
			else: _diz("beto", B_DEV, "gb_dev")
		3:
			_est.clear(); _ultimo = PAGA[mini(n, 2)]; dinheiro += _ultimo
			if _ultimo > 0.0: vendidos += 1; Sfx.play("moedas", -3)
			else: Sfx.play("fracasso", -8)
			_estoura("VENDIDO: +R$ %d" % int(_ultimo) if _ultimo > 0.0 else "NÃO VENDEU", Vector2(size.x / 2, 74), 32, Color("2fb457") if _ultimo > 0.0 else Color("ff5a3c"), 1.6)
			t = -0.9 if not autoplay else 0.45
		_:
			ap += 1; feitas = []; calor = 0.0; _avisou.erase("quente")
			if ap >= total: ap = total - 1; _fim(); return
			_vai("monta"); _volta_peca()
			if not autoplay: _estoura("NOVIDADE: ELE ESQUENTA! Solte pra esfriar" if ap == 1 else "MAIS PEÇAS, MAIS RÁPIDO!", Vector2(size.x / 2, 70), 23, Color("ff9a1f"), 2.6)
			return
	_passo += 1

func _fim() -> void:
	if done: return
	done = true
	finished.emit({"win": vendidos >= total and dinheiro >= 3.5 * total, "score": perfeitos, "money": dinheiro, "vendidos": vendidos, "total": total, "defeitos": defeitos})

# ------------------------------------------------------------ TOQUE (dois dedos)
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or done: return
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: return      # eco do toque
	if e is InputEventScreenTouch: _so_toque = true; _toque(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag: _move(e.index, e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not _so_toque: _toque(-1, e.position, e.pressed)
	elif e is InputEventMouseMotion and not _so_toque: _move(-1, e.position)
	elif e is InputEventKey and not e.echo and e.keycode in [KEY_SPACE, KEY_E]: seg_e = e.pressed and queimou <= 0.0

func _toque(id: int, p: Vector2, on: bool) -> void:
	if on and not fase in ["oi", "monta"]: return
	if on:
		if _dedo_d == -99 and atual() != "" and p.distance_to(pos) < (96.0 if atual() == "tela" else 62.0): _dedo_d = id; arrasta = true; _move(id, p); Sfx.play("clique", -10)
		elif _dedo_e == -99 and p.x < size.x * 0.6 and queimou <= 0.0:
			_dedo_e = id; seg_e = true; Sfx.play("clique", -14)
	else:
		if id == _dedo_d: _solta()
		if id == _dedo_e:
			_dedo_e = -99; seg_e = false

func _move(id: int, p: Vector2) -> void:
	if id == _dedo_d and arrasta: pos = p + Vector2(0, -34.0)      # um pouco acima do dedo, pra ele não tampar o encaixe

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_dedo_e = -99; _dedo_d = -99; seg_e = false; arrasta = false

# ------------------------------------------------------------ DESENHO
func _draw() -> void:
	var W := size.x; var H := size.y
	draw_rect(Rect2(0, 0, W, H), Color("1a120c"))
	draw_texture_rect(_tex["mesa"], Rect2(_off, Vector2(688, 384) * _k), false)
	if fase in ["teste", "fim"] or done: _cena_teste(W, H)
	else: _cena_monta(W, H)
	for q: String in _bal:
		var b: Array = _bal[q]
		if _t > float(b[2]): continue
		var pop := clampf((_t - float(b[1])) / 0.15, 0, 1)
		if fase == "teste": MgUi.balao(self, Vector2(W - 130.0, H - 226.0) if q == "beto" else Vector2(120.0, H - 226.0), b[0], 236.0, 16, 0, pop, Color("2f5a34") if q == "beto" else Color("3a2012"))
		else: MgUi.balao(self, Vector2(W - 36.0, H - 66.0), b[0], 250.0, 15, 0, pop, Color("2f5a34"))
	for e: Dictionary in _est: MgUi.estouro(self, e["p"], e["txt"], e["fs"], e["cor"], e["t"], e["dur"])

func _aparelho(c: Vector2, s: float, g: float, mostra_tela := true) -> void:
	draw_set_transform(c, g, Vector2.ONE * s)
	draw_rect(Rect2(-TAM / 2.0 + Vector2(10, 16), TAM - Vector2(16, 18)), Color(0, 0, 0, 0.35))
	draw_texture(_tex["carcaca%d" % (ap % 3)], -TAM / 2.0)
	draw_set_transform(Vector2.ZERO)
	for f: Dictionary in feitas:
		if f["id"] == "tela" and not mostra_tela: continue
		var tx: Texture2D = _tex[f["id"]]; var a := float(f["ang"])
		if f["id"] == "tela" and f["torta"]: a = PI + a * 0.25
		draw_set_transform(c + ((Vector2(PECAS[f["id"]]["c"]) - TAM / 2.0) * s).rotated(g), g + a, Vector2.ONE * s)
		draw_texture(tx, -tx.get_size() / 2.0)
	draw_set_transform(Vector2.ZERO)

func _cena_monta(W: float, H: float) -> void:
	var s := _esc() * (1.0 + 0.03 * _bate); var c := _centro(); var g := _giro(); var id := atual()
	_aparelho(c, s, g)
	if calor > 0.05: draw_circle(c, 95.0 * s, Color(1.0, 0.25, 0.05, 0.30 * calor * (0.8 + 0.2 * sin(_t * 14.0))))
	if id != "":
		# onde encaixa: contorno piscando, verde quando a peça está reta
		var tx: Texture2D = _tex[id]; var dentro := perto(); var bom := reta() and _foge < 0.35
		var cor := UiTheme.GREEN if (dentro and bom) else UiTheme.YELLOW
		var r := Rect2(-tx.get_size() / 2.0, tx.get_size()).grow(3)
		draw_set_transform(_encaixe(id), g, Vector2.ONE * s)
		draw_rect(r, Color(cor, 0.16 + 0.12 * sin(_t * 7.0))); draw_rect(r, cor, false, 3.0)
		draw_set_transform(Vector2.ZERO)
		# as próximas peças esperam na bandeja
		for i in range(feitas.size() + 1, lista().size()):
			var ip: String = lista()[i]
			if ip == "tela": continue
			var tp: Texture2D = _tex[ip]; draw_texture_rect(tp, Rect2(_bandeja(ip) - tp.get_size() * 0.5, tp.get_size()), false, Color(0.65, 0.65, 0.65))
		var tam := s * ((1.0 if id in ["bateria"] else 1.35) if id != "tela" else 0.8)
		if arrasta: tam = lerpf(tam, s, 0.8 if dentro else 0.3)
		draw_set_transform(pos + Vector2(4, 7), ang, Vector2.ONE * tam); draw_rect(Rect2(-tx.get_size() / 2.0, tx.get_size()), Color(0, 0, 0, 0.3))
		draw_set_transform(pos, ang, Vector2.ONE * tam); draw_texture(tx, -tx.get_size() / 2.0)
		draw_rect(Rect2(-tx.get_size() / 2.0, tx.get_size()).grow(2), Color(UiTheme.GREEN if reta() else Color.WHITE, 0.95 if reta() else 0.55), false, 2.5)
		draw_set_transform(Vector2.ZERO)
		if fase == "monta" and not arrasta: _text("PEGUE", _bandeja(id) + Vector2(0, tx.get_height() * tam * 0.5 + 24.0) if id != "tela" else Vector2(_bandeja(id).x, H - 14.0), 17, UiTheme.YELLOW)
	# a sua mão segurando a carcaça
	var hx := c + Vector2(-92.0, 78.0) * s
	if seg_e: draw_texture_rect(_tex["mao"], Rect2(hx - Vector2(92, 60), Vector2(150, 150)), false)
	elif fase == "monta":
		var pul := fmod(_t * 1.4, 1.0)
		draw_arc(hx, 26.0 + 14.0 * pul, 0, TAU, 32, Color(UiTheme.YELLOW, 1.0 - pul), 4.0, true); draw_circle(hx, 22, Color(UiTheme.YELLOW, 0.35))
		_text("AI!" if queimou > 0.0 else "SEGURE", hx + Vector2(0, 6), 16, Color.WHITE); Pc.tecla(self, hx - Vector2(0, 46), "ESPAÇO")
	# HUD
	MgUi.faixa(self, 0, 32, W, 0.75)
	var msg := "SEGURE a carcaça com um dedo" if not seg_e else ("ARRASTE a peça com o OUTRO dedo" if not arrasta else ("SOLTE!" if (perto() and reta()) else "Leve até o encaixe e solte quando ela ficar RETA"))
	_text(msg, Vector2(W / 2 - 40, 22), MgUi.cabe(msg, W - 190.0, 17), UiTheme.GREEN if msg == "SOLTE!" else UiTheme.CREAM)
	_text("%d/%d" % [ap + 1, total], Vector2(26, 22), 17, UiTheme.YELLOW)
	if ap >= 1:
		var bx := Rect2(W - 138, 10, 62, 13); draw_rect(bx.grow(2), Color("2a130a")); draw_rect(bx, Color("4a3a30"))
		draw_rect(Rect2(bx.position, Vector2(bx.size.x * calor, 13)), UiTheme.YELLOW.lerp(UiTheme.RED, calor))
		_text("CALOR", Vector2(W - 107, 44), 13, Color.WHITE)
	# o Beto olhando do canto
	var fq := int(_t * 9.0) % 9 if (_bal.has("beto") and not _calado()) else 0
	var rb := Rect2(W - 66, H - 62, 60, 56); draw_rect(rb, Color("2f5a34")); draw_texture_rect_region(_tex["beto"], rb, Rect2(fq * 224 + 55, 0, 140, 131)); draw_rect(rb, Color("2a130a"), false, 3.0)

func _cena_teste(W: float, H: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.03, 0.02, 0.45))
	var ds := feitas.filter(func(f): return f["torta"]).map(func(f): return f["id"]); var fg: String = FREGUES[ap % 3]
	var fala_f := _bal.has(fg) and not _calado(); var fala_b := _bal.has("beto") and not _calado()
	draw_texture_rect(_tex[fg], Rect2(4, H - 218 + (3.0 * sin(_t * 16.0) if fala_f else 0.0), 222, 222), false)
	var fq := int(_t * 9.0) % 9 if fala_b else 0
	draw_texture_rect_region(_tex["beto"], Rect2(W - 225, H - 222, 226, 226), Rect2(fq * 224, 0, 224, 224))
	var c := Vector2(W / 2, H / 2 + 34.0); var g := 0.0; var s := _esc() * 0.74
	if "som" in ds: g = 0.22 * sin(_t * 11.0); c.y -= absf(sin(_t * 11.0)) * 12.0
	elif ds.is_empty(): c.y += 3.0 * sin(_t * 4.0)
	_aparelho(c, s, g)
	if "bateria" in ds and fmod(_t, 2.2) > 0.7: draw_set_transform(c, g, Vector2.ONE * s); draw_rect(Rect2(-60, -129, 122, 250), Color(0.02, 0.02, 0.03, 0.93)); draw_set_transform(Vector2.ZERO)
	elif "chip" in ds:
		for i in 5: _text("PENSÃO", c + Vector2(0, -62.0 + 30.0 * i), 18, Color("a8261c") if int(_t * 3.0) % 5 != i else Color.WHITE)
	elif "camera" in ds:      # o que a câmera mostra: um chinelo
		draw_set_transform(c, g, Vector2.ONE * s); draw_rect(Rect2(-60, -129, 122, 250), Color("b9a48a"))
		for i in 6: draw_line(Vector2(-60, -100 + i * 42), Vector2(62, -100 + i * 42), Color("9a8468"), 2.0)
		draw_set_transform(Vector2.ZERO)
		var mp: Texture2D = _tex["pe"]
		draw_texture_rect(mp, Rect2(c - Vector2(40, 34), Vector2(80, 80)), false)
		_text("GRAVANDO...", c + Vector2(0, -70), 14, Color("e0483a"))
	if ds.is_empty():
		for i in 6: draw_circle(c + Vector2.from_angle(_t * 1.5 + i * TAU / 6.0) * 118.0, 3.5 + 2.0 * sin(_t * 8.0 + i), Color(1, 0.95, 0.6, 0.8))
	MgUi.faixa(self, 0, 32, W, 0.75); var tt: String = "O FREGUÊS TESTA O APARELHO" if _passo < 2 else ("FUNCIONA!" if ds.is_empty() else "DEFEITO: " + String(PECAS[ds[0]]["d"])); _text(tt, Vector2(W / 2, 22), 18, UiTheme.YELLOW)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
