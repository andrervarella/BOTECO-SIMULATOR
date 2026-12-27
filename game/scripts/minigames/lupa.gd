extends Control
## A LUPA DO TICO (25/12/2026): antes de fechar negócio, você confere o bagulho.
## Arraste a lupa por cima do produto. Os papeizinhos só dão pra ler dentro dela.
## Achou coisa que desmente o Tico? APONTAR: ele inventa uma explicação e o preço cai.
## Apontou coisa certa (127 volts, não molhar)? Ele se ofende e perde a paciência mais rápido.

signal finished(result: Dictionary)

## por item: [texto que se lê na lupa, x, y (na arte 300x224), estilo, desmente o Tico?]
## Os que desmentem ficam nas 3 primeiras posições, na ordem das vozes lp_<item>_0..2.
const ITENS := {
	"aspirador": {"nome": "ASPIRADOR", "diz": "Sete velocidade, turbo, puxa até wi-fi", "marcas": [
		["VELOCIDADES: UMA", 150, 108, "metal", true], ["VOTE ZÉ PROMESSA", 228, 98, "papel", true], ["SÓ SOPRA", 46, 142, "fita", true],
		["127 VOLTS", 104, 122, "metal", false], ["NÃO MOLHAR", 126, 80, "papel", false]]},
	"colchao": {"nome": "COLCHÃO", "diz": "Ortopédico, magnético, tem memória", "marcas": [
		["ÍMÃ: DISK GÁS DO BAIRRO", 185, 56, "fita", true], ["VALIDADE: 1994", 95, 136, "papel", true], ["ESTE LADO É DO DIRCEU", 60, 62, "caneta", true],
		["LAVAR A SECO", 160, 182, "papel", false], ["DENSIDADE 33", 216, 134, "papel", false]]},
	"caderneta": {"nome": "CADERNETA", "diz": "Achei. O Beto me ofereceu cem", "marcas": [
		["TICO: R$ 11. NÃO PAGA!", 96, 132, "caneta", true], ["ACHOU? DEVOLVE NO BAR", 74, 56, "caneta", true], ["NÃO VENDER PRO BETO", 212, 112, "caneta", true],
		["TONHÃO: 2 CERVEJAS", 192, 52, "caneta", false], ["ADILSON: 1 PASTEL", 188, 164, "caneta", false]]},
	"correntao": {"nome": "CORRENTÃO", "diz": "Ouro maciço, quase quebrei o dente", "marcas": [
		["R$ 1,99", 24, 112, "papel", true], ["100% LATA", 150, 192, "metal", true], ["RUBÃO, REI DO PASSINHO", 234, 38, "metal", true],
		["DÁ SORTE", 100, 16, "papel", false], ["ESTE LADO PRA CIMA", 276, 128, "fita", false]]},
	"som": {"nome": "SOM", "diz": "Dois mil watts, grave de balançar dentadura", "marcas": [
		["20 WATTS", 156, 96, "metal", true], ["SERENATA DO NALDO", 66, 62, "fita", true], ["USA 8 PILHAS", 222, 176, "papel", true],
		["VOLUME: 0 A 10", 160, 182, "metal", false], ["GRAVE", 234, 104, "papel", false]]},
	"pizza": {"nome": "PIZZA", "diz": "De restaurante chique, garçom francês", "marcas": [
		["PIZZARIA DO POSTO", 172, 42, "papel", true], ["ENTREGAR: ZÉ MARIA", 84, 84, "caneta", true], ["PROMOÇÃO: R$ 9,90", 162, 128, "papel", true],
		["CUIDADO: QUENTE", 244, 84, "papel", false], ["MEIA CALABRESA", 92, 146, "caneta", false]]},
	"cachorro": {"nome": "CÃO DE GUARDA", "diz": "Treinado, late em três idioma", "marcas": [
		["FI_DO (apagado)", 76, 138, "metal", true], ["RAÇA: CARAMELO", 170, 116, "papel", true], ["FARELO DE TORRESMO", 62, 72, "caneta", true],
		["VACINADO", 116, 176, "papel", false], ["BANHO: SEXTA", 236, 128, "papel", false]]},
}
const ERRO := ["Isso aí é de fábrica, cachorro! Tá me ofendendo!", "Que defeito, mano?! Isso é enfeite!", "Errou! Tá vendo? O bagulho é honesto, o enxerido é tu!"]
const FALA := {
	"aspirador": ["É que as outras seis é silenciosa, cachorro. Tu nem percebe que mudou.", "Esse adesivo aí é decoração, mano. Todo aspirador chique vem com político.", "Soprar é aspirar pra fora, cachorro! É função extra, nem vou cobrar."],
	"colchao": ["Falei que era magnético! Tem ímã, não tem? Então pronto!", "Colchão é igual vinho, mano. Quanto mais velho, mais ortopédico.", "Dirceu é a marca, cachorro! É francês! Tu não entende de moda."],
	"caderneta": ["Esse Tico aí é outro Tico, mano. O bairro tá cheio de Tico.", "Devolve no bar, devolve no bar... Não falou qual bar, cachorro!", "Ué, tô vendendo pra tu! Tô respeitando o caderno, mano!"],
	"correntao": ["Um e noventa e nove é o peso, cachorro! Quase dois quilo de ouro!", "Lata é apelido carinhoso, mano. Os ourives fala assim.", "Rubão? Não conheço nenhum Rubão. Fala baixo, cachorro, pelo amor de Deus!"],
	"som": ["É vinte watts por dia, mano. Faz as conta do ano, que passa de dois mil.", "Naldo é o modelo, cachorro! Tem o Naldo, o Naldo Plus e o Naldo Pro.", "Pilha é energia limpa, mano! Tu tem que pensar no planeta!"],
	"pizza": ["O posto é francês, cachorro! O frentista fala bonjour e tudo!", "Zé Maria é o sabor, mano! Zé Maria com borda.", "Nove e noventa é o pedaço, cachorro! Eu tô te dando desconto!"],
	"cachorro": ["Tá apagado, mano. Aí era Fidalgo. É raça nobre!", "Caramelo é pastor alemão que pegou sol, cachorro!", "Isso é ração importada, mano! É ração sabor boteco!"],
}
const DESCONTO := 0.75       # cada furo achado derruba o preço pra 75%
const R := 68.0              # raio do vidro
const Z := 2.2               # aumento
const PERTO := 17.0          # distância (na tela) em que dá pra ler e apontar

var item := ""
var preco := 100.0
var autoplay := false
var tempo := 36.0
var tempo_max := 36.0
var achados := []            # índices das marcas que derrubaram o preço
var erros := 0
var done := false
var _ja := []                # toda marca já apontada
var _expl := false
var _err_i := 0
var _pos := Vector2.ZERO     # centro da lupa
var _alvo := Vector2.ZERO
var _dedo := -1
var _ult := Vector2.ZERO
var _t := 0.0
var _bal := {"txt": "", "t": 9.0, "dur": 0.0}
var _est := []
var _shake := 0.0
var _preco_v := 100.0        # preço mostrado (desce contando)
var _flash := 0.0
var _pressa := false
var _auto_t := 0.0
var _auto_i := 0
var _bt_ap := Vector2.ZERO
var _bt_ok := Rect2()
var _s := 1.25
var _io := Vector2.ZERO      # canto da arte do item na tela
var _tx := {}
var _font: Font
var _k := 1.0
var _off := Vector2.ZERO

func _init(p_item: String, p_preco := 100.0) -> void:
	item = p_item if ITENS.has(p_item) else "aspirador"
	preco = p_preco; _preco_v = p_preco

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	tempo_max = clampf(34.0 - 7.0 * float(GS.f("mg_handicap", 0.0)), 22.0, 40.0); tempo = tempo_max
	for n in ["beco", "lupa", "tico"]: _tx[n] = load("res://assets/ui/minigames/lupa/%s.png" % n)
	_bgv = Vivo.fundo(self, _tx["beco"], "beco", Color(0.76, 0.74, 0.73))
	_tx["item"] = load("res://assets/ui/minigames/lupa/%s.png" % item)
	_mede()
	_pos = _io + Vector2(150, 40) * _s; _alvo = _pos
	var i := randi() % 2
	_fala(["Lupa?! Pra que lupa, cachorro? Olha com o coração!", "Ih, lá vem o perito! Olha rápido, mano, que eu tô com pressa."][i], "lp_ini%d" % i)
	Sfx.play("desliza", -8)

func onde_onomato() -> Vector2: return Vector2(-1, -1)
func marcas() -> Array: return ITENS[item]["marcas"]

func _mede() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0)
	_off = Vector2((W - 688.0 * _k) / 2.0, H - 384.0 * _k)
	_s = minf((H - 66.0) / 224.0, W * 0.52 / 300.0)
	_io = Vector2(W * 0.31 - 150.0 * _s, 40.0 + (H - 46.0) / 2.0 - 112.0 * _s)
	_bt_ap = Vector2(W - 62.0, H - 74.0)
	_bt_ok = Rect2(W - 118.0, 40.0, 108.0, 40.0)

func _onde(i: int) -> Vector2: return _io + Vector2(marcas()[i][1], marcas()[i][2]) * _s

## marca que está sendo lida (centralizada na lupa); -1 se nenhuma
func _lendo() -> int:
	var m := -1; var dm := PERTO
	for i in marcas().size():
		var d := _onde(i).distance_to(_pos)
		if d < dm: dm = d; m = i
	return m

func _fala(txt: String, voz: String) -> void:
	Sfx.say("tico", voz); _expl = voz.begins_with("lp_%s" % item) or voz.begins_with("lp_err")
	var dur := 2.2
	if Sfx.voice.playing and Sfx.voice.stream: dur = maxf(dur, Sfx.voice.stream.get_length() + 0.2)
	_bal = {"txt": txt, "t": 0.0, "dur": 0.25 if autoplay else dur}

## ele está se explicando do que você apontou: deixa ele terminar a mentira
func _trava() -> bool: return _falando() and _expl
func _falando() -> bool: return float(_bal["t"]) < float(_bal["dur"])

func _process(delta: float) -> void:
	var d := minf(delta, 0.1)
	_t += d; _bal["t"] = float(_bal["t"]) + d
	_shake = maxf(0.0, _shake - d * 3.0); _flash = maxf(0.0, _flash - d * 4.0)
	_preco_v = move_toward(_preco_v, preco, d * maxf(20.0, absf(_preco_v - preco) * 4.0))
	for e in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e): return float(e["t"]) <= float(e["dur"]))
	_mede()
	_pos = _pos.lerp(_alvo, 1.0 - exp(-d * 18.0))
	if not done:
		tempo -= d * (0.0 if _trava() else 1.0)     # enquanto ele se explica, não gasta
		if tempo < 8.0 and not _pressa and not _falando() and tempo > 0.0:
			_pressa = true; _fala("Já deu, já deu! Guarda essa lupa, que tá juntando gente!", "lp_pressa")
		if autoplay: _auto(d)
		if tempo <= 0.0 and not done: _acaba()
	queue_redraw()

func _auto(d: float) -> void:
	_auto_t += d
	if _auto_t < 0.35: return
	_auto_t = 0.0
	if _auto_i >= marcas().size(): _acaba(); return
	_pos = _onde(_auto_i); _alvo = _pos; _auto_i += 1
	if randf() < 0.8: _aponta()

func _gui_input(e: InputEvent) -> void:
	if done: return
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: accept_event(); return      # o toque já veio; o mouse emulado contaria duas vezes
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		accept_event()
		var id: int = e.index if e is InputEventScreenTouch else 0
		if e.pressed:
			if e.position.distance_to(_bt_ap) < 62.0: _aponta(); return
			if _bt_ok.grow(6).has_point(e.position): Sfx.play("clique", -6); _acaba(); return
			if _dedo >= 0: return
			_dedo = id; _ult = e.position
			# tocou longe da lupa: ela vai até lá (um pouco acima do dedo, pra ele não tampar)
			if e.position.distance_to(_alvo) > 130.0 and e.position.x < _bt_ap.x - 90.0: _leva(e.position + Vector2(0, -46))
		elif id == _dedo: _dedo = -1
	elif e is InputEventScreenDrag or (e is InputEventMouseMotion and _dedo >= 0):
		accept_event()
		var id2: int = e.index if e is InputEventScreenDrag else 0
		if id2 == _dedo: _leva(_alvo + (e.position - _ult) * 1.1); _ult = e.position

func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.is_echo() and not done and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_E]:
		get_viewport().set_input_as_handled(); _aponta()

func _leva(p: Vector2) -> void:
	_alvo = Vector2(clampf(p.x, _io.x - 10.0, _io.x + 300.0 * _s + 10.0), clampf(p.y, _io.y - 10.0, _io.y + 224.0 * _s + 10.0))

func _aponta() -> void:
	if done or (_trava() and not autoplay): return
	_flash = 1.0
	var i := _lendo()
	if i < 0 or i in _ja:
		Sfx.play("clique", -10)
		_estoura("JÁ VI ESSE" if i >= 0 else "NADA AQUI", _pos + Vector2(0, -20), 20, Color("8a7a6a"), 0.6); return
	_ja.append(i)
	if marcas()[i][4]:
		achados.append(i); preco = maxf(5.0, round(preco * DESCONTO))
		Sfx.play("combo", -4)
		_estoura(["ARRÁ!", "ACHEI!", "TE PEGUEI!"][achados.size() - 1], _longe(), 34, Color("2fb457"))
		_fala(FALA[item][i], "lp_%s_%d" % [item, i])
		if achados.size() >= 3: _acaba()
	else:
		erros += 1; tempo -= 5.0; _shake = 1.0
		Sfx.play("meme_bonk", -8)
		_estoura("-5 DE PACIÊNCIA", _longe(), 22, Color("ff5a3c"))
		_fala(ERRO[_err_i % 3], "lp_err%d" % (_err_i % 3)); _err_i += 1
		if erros >= 2: _acaba()      # sair apontando tudo não vale: no segundo erro ele guarda o bagulho

## o estouro sai em cima da lupa; lá no alto da tela, sai embaixo pra não tampar o papel
func _longe() -> Vector2: return _pos + Vector2(0, 84 if _pos.y < 165.0 else -78)

func _acaba() -> void:
	if done: return
	done = true; _dedo = -1
	if not autoplay:
		while _falando():
			await get_tree().process_frame
			if not is_inside_tree(): return
	var n := achados.size()
	if n >= 3: _fala("Tá bom, tá bom! Tu é da polícia, cachorro?! Fala teu preço!", "lp_fim3")
	elif n == 0: _fala("Viu? Tudo perfeito. Eu falei que era coisa fina.", "lp_fim0")
	Sfx.play("vitoria" if n >= 2 else ("premio" if n == 1 else "fracasso"), -8)
	_estoura(["NÃO ACHOU NADA", "1 FURO!", "2 FUROS!", "PERITO!"][mini(n, 3)], _io + Vector2(150, 90) * _s, 38, Color("2fb457") if n > 0 else Color("ff5a3c"), 2.4)
	await get_tree().create_timer(0.2 if autoplay else maxf(1.8, float(_bal["dur"]) - float(_bal["t"]))).timeout
	if is_inside_tree(): finished.emit({"win": n >= 2, "score": n, "erros": erros, "preco": preco})

func _estoura(txt: String, p: Vector2, fs: int, cor: Color, dur := 1.1) -> void:
	_est.append({"txt": txt, "p": p, "fs": fs, "cor": cor, "t": 0.0, "dur": dur})

# ------------------------------------------------------------ DESENHO
var _bgv: Vivo.Fundo
func _draw() -> void:
	var W := size.x; var H := size.y
	_bgv.poe(_off, _k)      # fundo recua (mais escuro), produto salta
	Vivo.passaros(self, _k, _off, _t, 30.0, Color(0.2, 0.12, 0.1, 0.7)); Vivo.poeira(self, Rect2(300, 60, 340, 220), _k, _off, _t)
	Vivo.passante(self, "dico", 236.0, 0.95, _k, _off, _t, 8.0, 30.0, 520.0, 720.0, Color(0.7, 0.66, 0.66), 64.0, Rect2(498, 90, 190, 160))
	Vivo.fiado(self, 268.0, 520.0, 660.0, 1.0, _k, _off, _t)
	# Tico: nega tudo quando fala, olha pros lados quando espera
	var fala := _falando()
	var q: int = int(_t * 9.0) % 9 if fala else [0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 8, 0][int(_t * (9.0 if _pressa else 5.0)) % 12]
	var tw := 224.0 * minf(1.0, (H - 100.0) / 236.0)
	var tx := Rect2(W - 104.0 - tw + randf_range(-4, 4) * _shake, H - tw + (2.0 * sin(_t * 14.0) if fala else 0.0) + 3.0, tw, tw)
	draw_texture_rect_region(_tx["tico"], tx, Rect2(q * 224, 224 if fala else 0, 224, 224))
	# produto em cima da mesa
	var somb := PackedVector2Array(); var cs := _io + Vector2(150, 206) * _s
	for i in 24: somb.append(cs + Vector2(cos(TAU * i / 24.0) * 150.0, sin(TAU * i / 24.0) * 22.0) * _s)
	draw_colored_polygon(somb, Color(0, 0, 0, 0.35))
	draw_texture_rect(_tx["item"], Rect2(_io, Vector2(300, 224) * _s), false)
	for i in marcas().size(): _papel(i, _onde(i), 1.0, false)
	for i in _ja:
		var c := _onde(i); var cor := Color("e8261c") if i in achados else Color("6a5a4a")
		draw_arc(c, 25.0 * _s * 0.8, 0.3, TAU + 0.1, 28, cor, 4.0, true)
	_vidro()
	_hud(W, H)
	if _bal["txt"] != "" and float(_bal["t"]) < float(_bal["dur"]) + 0.4:
		MgUi.balao(self, Vector2(tx.position.x + tw * 0.5, tx.position.y + 12.0), _bal["txt"], 236.0, 16, 0, clampf(float(_bal["t"]) / 0.15, 0, 1), Color("4a6a2a"))
	for e in _est: MgUi.estouro(self, e["p"], e["txt"], e["fs"], e["cor"], e["t"], e["dur"])

## Papelzinho, plaquinha, fita ou rabisco. Fora da lupa só se vê que tem alguma coisa escrita.
func _papel(i: int, c: Vector2, z: float, ler: bool) -> void:
	var m: Array = marcas()[i]; var est: String = m[3]
	var cor: Color = {"papel": Color("fff4d8"), "metal": Color("c4c9cf"), "fita": Color("e8dfa8"), "caneta": Color("f3e3b8")}[est]
	var ink: Color = {"papel": Color("2a1a10"), "metal": Color("20262c"), "fita": Color("7a1c14"), "caneta": Color("1c3a8a")}[est]
	if not ler:
		var g := deg_to_rad(float((i * 37) % 15) - 7.0)
		draw_set_transform(c, g, Vector2.ONE * z * _s)
		draw_rect(Rect2(-15, -7, 30, 15), Color(0, 0, 0, 0.35)); draw_rect(Rect2(-15, -8, 30, 15), cor.darkened(0.08))
		draw_rect(Rect2(-15, -8, 30, 15), ink.lerp(cor, 0.35), false, 1.0)
		for l in 2: draw_line(Vector2(-11, -3.5 + l * 5), Vector2(10 - l * 6, -3.5 + l * 5), Color(ink, 0.75), 1.6)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		return
	var L := _quebra(String(m[0]), 104.0, 17)
	var h := L.size() * 20.0 + 10.0; var r := Rect2(c.x - 57.0, c.y - h / 2.0, 114.0, h)
	draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0, 0, 0, 0.35)); draw_rect(r, cor); draw_rect(r, ink.lerp(cor, 0.3), false, 2.0)
	if est == "metal":
		for q: Vector2 in [r.position + Vector2(5, 5), r.end - Vector2(5, 5)]: draw_circle(q, 2.2, Color("6a7078"))
	var y := r.position.y + 20.0
	for l in L:
		var fs := MgUi.cabe(l, 106.0, 17); var w := _font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(_font, Vector2(c.x - w / 2.0, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink); y += 20.0

func _quebra(s: String, lw: float, fs: int) -> Array:
	var L := []; var cur := ""
	for w in s.split(" "):
		var t := (cur + " " + w).strip_edges()
		if cur != "" and _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > lw: L.append(cur); cur = w
		else: cur = t
	L.append(cur); return L

func _vidro() -> void:
	var pts := PackedVector2Array(); var u1 := PackedVector2Array(); var u2 := PackedVector2Array()
	for i in 40:
		var o := Vector2.from_angle(TAU * i / 40.0) * (R + 2.0)
		pts.append(_pos + o)
		var src := _pos + o / Z                                    # ponto da tela que aparece aqui
		u1.append((src - _off) / (Vector2(688, 384) * _k))
		u2.append((src - _io) / (Vector2(300, 224) * _s))
	draw_colored_polygon(pts, Color.WHITE, u1, _tx["beco"])
	draw_colored_polygon(pts, Color.WHITE, u2, _tx["item"])
	var lendo := _lendo()
	if lendo >= 0: _papel(lendo, _pos + (_onde(lendo) - _pos) * 0.5, 1.0, true)
	else:
		for i in marcas().size():
			var c := _pos + (_onde(i) - _pos) * Z
			if c.distance_to(_pos) < R - 24.0: _papel(i, c, 1.5, false)
	draw_circle(_pos, R, Color(0.75, 0.92, 1.0, 0.07))
	draw_arc(_pos, R * 0.82, PI * 1.08, PI * 1.42, 16, Color(1, 1, 1, 0.55), 5.0, true)
	var e := R / 74.0                                              # o vidro da arte tem raio 74 e centro (103,105)
	draw_texture_rect(_tx["lupa"], Rect2(_pos - Vector2(103, 105) * e, Vector2(256, 256) * e), false)
	if lendo >= 0 and not lendo in _ja: draw_arc(_pos, R + 14.0 + 3.0 * sin(_t * 9.0), 0, TAU, 48, Color(UiTheme.YELLOW, 0.8), 3.0, true)

func _hud(W: float, H: float) -> void:
	MgUi.faixa(self, 0, 32, W, 0.75)
	_text("%s: \"%s\"" % [ITENS[item]["nome"], ITENS[item]["diz"]], Vector2(12, 22), 16, UiTheme.YELLOW, false)
	# paciência
	draw_rect(Rect2(0, 32, W, 6), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(0, 32, W * clampf(tempo / tempo_max, 0, 1), 6), UiTheme.YELLOW if tempo > 8.0 else UiTheme.RED)
	# etiqueta do preço, que despenca
	var ds := 1.0 + 0.12 * clampf(absf(_preco_v - preco) / 10.0, 0, 1)
	var et := Rect2(10, H - 48, 132 * ds, 40)
	RelevoBox.novo(UiTheme.B_CREME).draw(get_canvas_item(), et)
	_text("R$ %d" % int(round(_preco_v)), et.get_center() + Vector2(0, 9), int(25 * ds), Color("a8261c") if ds > 1.01 else Color("2a1a10"), true, false)
	if not done:
		RelevoBox.novo(UiTheme.B_CREME).draw(get_canvas_item(), _bt_ok)
		_text("Já chega", _bt_ok.get_center() + Vector2(0, 6), 17, Color("2a1a10"), true, false)
		var ok := _lendo() >= 0 and not _lendo() in _ja and not _trava()
		MgUi.cap(self, _bt_ap, 44.0, Color("c8321e") if ok else Color("7a5a4a"), _flash, fmod(_t * 1.4, 1.0) if ok else 0.0, "hand", "APONTAR")

func _text(s: String, c: Vector2, fs: int, col: Color, meio := true, borda := true) -> void:
	s = Pc.t(s)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if meio else 0.0
	if borda: draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
