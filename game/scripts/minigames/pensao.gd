extends Control
## VIRA PAISAGEM (refeito em 25/12/2026 a pedido do André): o sargento da pensão entrou no bar.
## Você tem uns 5 segundos pra escolher lugar, disfarce e pose. Quanto mais o disfarce combina com o lugar,
## menos ele desconfia. Quando ele encosta, vem a tentação de se mexer (mosca, espirro, caramelo lambendo):
## toque na hora certa pra segurar. O bar ajuda uma vez por volta (grito de truco, copo quebrado).
## Uma novidade por volta: 1ª só o disfarce + mosca; 2ª lugar + espirro + truco; 3ª pose + caramelo + copo quebrado.
## Deu certo: ele pendura o quepe em você e vai embora. Deu errado: vela pro santo, e o santo grita.

signal finished(result: Dictionary)

const D := "res://assets/ui/minigames/paisagem/"
const M := "res://assets/ui/minigames/"
const CHAO := 350.0
const EA := 0.72                    # escala do Adilson fantasiado (arte 176x208, pé em y=208)
## lugar: x, pé do Adilson, x onde o sargento para, nome, disfarce que combina
const LUGARES := {
	"altar": {"x": 88.0, "y": 254.0, "s": 186.0, "n": "ALTAR", "d": "santo"},
	"vitrine": {"x": 300.0, "y": 300.0, "s": 400.0, "n": "VITRINE DA CAMISA", "d": "manequim"},
	"pilha": {"x": 497.0, "y": 324.0, "s": 392.0, "n": "PILHA DE CADEIRAS", "d": "cadeira"},
	"telefone": {"x": 614.0, "y": 336.0, "s": 508.0, "n": "MESINHA DO TELEFONE", "d": "abajur"}}
## disfarce: nome no cartão, poses [certa, errada], onde fica a cabeça na arte (x, y)
const DISF := {
	"santo": {"n": "SANTO", "p": ["MÃO DE BÊNÇÃO", "JOINHA"], "c": Vector2(90, 42)},
	"manequim": {"n": "MANEQUIM", "p": ["MÃO NA CINTURA", "MUQUE"], "c": Vector2(90, 40)},
	"cadeira": {"n": "CADEIRA EMPILHADA", "p": ["ENCOLHIDO", "DE AVIÃO"], "c": Vector2(116, 130)},
	"abajur": {"n": "ABAJUR", "p": ["DURO FEITO POSTE", "SAMBANDO"], "c": Vector2(90, 62)}}
const VOLTAS := [
	{"passos": ["disf"], "coceiras": ["mosca"], "ajuda": "", "tempo": 7.0},
	{"passos": ["lugar", "disf"], "coceiras": ["espirro", "mosca"], "ajuda": "firmino", "tempo": 9.0},
	{"passos": ["lugar", "disf", "pose"], "coceiras": ["caramelo", "espirro", "mosca"], "ajuda": "genivaldo", "tempo": 11.5}]
const AJUDA := {
	"firmino": {"b": "FIRMINO: GRITAR TRUCO", "f": ["TRUCO, marreco! Corre não, sô!", "t3b"], "sfx": "soco_mesa", "bum": "TRUCO!", "l": 0, "r": ["Hã? Que gritaria é essa aí?", "sg2"]},
	"genivaldo": {"b": "GENIVALDO: QUEBRAR O COPO", "f": ["Segura eu, senão eu caio!", "br1"], "sfx": "garrafa", "bum": "CRASH!", "l": 3, "r": ["Opa. Quem foi que quebrou isso?", "sg3"]}}
const S_ENTRA := ["Boa noite. Cadê o Adilson? Tá devendo a pensão.", "sg0"]
const S_VOLTA := [["Peraí. Eu ouvi alguém respirando.", "pz_volta1"], ["Esse bar tem enfeite demais. Vou olhar de novo.", "pz_volta2"]]
const S_ANDA := [["Tô sentindo cheiro de pensão atrasada.", "sg1"], ["Magrinho, bigode e devendo. Ninguém viu, né?", "sg4"]]
const S_BANHEIRO := ["No banheiro desse bar eu não entro. Nem com reforço.", "sg7"]
const S_ESTRANHO := ["Engraçado. Isso aqui não tava aí ontem.", "pz_estranho"]
const S_NORMAL := ["Bar arrumadinho. Tudo no lugar.", "pz_normal"]
const S_SUOU := ["Hum. Esse enfeite suou?", "pz_suou"]
const S_QUEPE := ["Olha que cabideiro bonito. Segura meu quepe aí.", "pz_quepe"]
const S_ACHOU := ["Achei! O mandado é da pensão, meu filho. Não é do fiado.", "sg6"]
const S_PEGA := {
	"santo": ["Meu santinho, me ajuda a achar o Adilson. Vou acender uma velinha.", "pz_santo"],
	"manequim": ["Camisa bonita. Será que tem do meu tamanho?", "pz_manequim"],
	"cadeira": ["Ai, minha perna. Vou sentar um pouquinho nessa cadeira.", "pz_cadeira"],
	"abajur": ["Tá escuro aqui. Onde é que acende esse abajur?", "pz_abajur"]}
const A_GRITO := {
	"santo": ["Ai! Tá quente! Tá quente! Apaga essa vela, sargento!", "pz_g_santo"],
	"manequim": ["Tira a mão! Essa camisa é emprestada!", "pz_g_manequim"],
	"cadeira": ["Ai, minhas costa! Levanta, sargento! Eu não sou cadeira não!", "pz_g_cadeira"],
	"abajur": ["Ai, minha cabeça! Larga essa cordinha, homem!", "pz_g_abajur"]}
const A_PENSA := {
	"santo": ["Eu sou um santo. Eu sou um santo.", "pz_p_santo"], "manequim": ["Eu sou de plástico. Eu sou de plástico.", "pz_p_manequim"],
	"cadeira": ["Eu sou uma cadeira. Eu sou uma cadeira.", "pz_p_cadeira"], "abajur": ["Eu sou um abajur. Eu sou um abajur.", "pz_p_abajur"]}
const A_UFA := ["Ara, essa foi por pouco.", "pe01"]
const DICA := {"mosca": "MOSCA NO NARIZ: toque quando o anel ficar VERDE!", "espirro": "LÁ VEM ESPIRRO: segura o nariz no VERDE!", "caramelo": "O CARAMELO TÁ LAMBENDO: aguenta firme no VERDE!"}
const J0 := 0.66                    # a hora certa: quando a coceira passa daqui...
const J1 := 0.92                    # ...e ainda não chegou aqui

var autoplay := false
var volta := 0
var fase := "escolhe"               # escolhe | anda | encara | passou | pega | grito | quepe | sai
var passo := 0
var lugar := "altar"
var disf := ""
var pose := 0
var usados := []                    # disfarce que ele já viu não vale de novo
var cartas := []
var tempo := 5.0
var tempo_max := 5.0
var desconfia := 0.0                # 0 a 100
var coceira := {}                   # {tipo, p, dur}
var acertos := 0
var falhas := 0
var ajudou := false
var distrai := 0.0                  # segundos que ele ainda fica de costas
var cafe_usado := false
var win := false
var done := false
var sx := -60.0
var s_dir := 1.0
var t := 0.0                        # tempo na fase
var _t := 0.0
var _ti := 0.0                      # tempo encarando
var _ic := 0                        # próxima coceira
var _careca := false
var _quepe := 0.0
var _am := {"q": "", "t": 9.0}
var _dog := 0.0
var _seg := 0.0                     # brilho de "segurou"
var _rects := []
var _btn := Rect2()
var _tex := {}
var _font: Font
var _k := 1.0
var _off := Vector2.ZERO
var _sobe := 0.0
var _shake := 0.0
var _est := []
var _balao := {}
var _voz_ate := 0.0
var _fila := []
var msg := ""
var msg_cor := UiTheme.CREAM

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = UiTheme.title_font() if UiTheme.title_font() != null else ThemeDB.fallback_font
	for q in ["salao", "santo", "manequim", "cadeira", "abajur", "moreira_careca", "moreira_vela", "quepe", "mosca", "caramelo"]: _tex[q] = load(D + q + ".png")
	_tex["s"] = load(M + "pensao_moreira.png"); _tex["am"] = load(M + "pensao_amigos.png"); _tex["a"] = load(M + "fuga_adilson_v2.png")
	_bgv = Vivo.fundo(self, _tex["salao"], "paisagem")
	lugar = LUGARES.keys()[randi() % 4]
	Sfx.play("porta", -4)
	_diz("moreira", S_ENTRA)
	_comeca()

func onde_onomato() -> Vector2: return Vector2(-1, -1)
func _hand() -> float: return float(GS.f("mg_handicap", 0.0))
func _V() -> Dictionary: return VOLTAS[volta]
func _passo() -> String: return _V()["passos"][passo]
func combina() -> bool: return LUGARES[lugar]["d"] == disf

# ------------------------------------------------------------ VOZES (uma por vez)
func _diz(quem: String, f: Array, fura := false) -> void:
	if fura: _fila.clear()
	elif _t < _voz_ate: _fila = [[quem, f, _t + 5.0]]; return
	var cam := "res://assets/audio/vox/%s/%s.ogg" % [quem, f[1]]
	var dur := 1.8
	if ResourceLoader.exists(cam): dur = (load(cam) as AudioStream).get_length()
	if autoplay: dur = 0.2
	_voz_ate = _t + dur + 0.1
	_balao = {quem: [f[0], _t, _t + dur + 0.35]}
	if not autoplay or GS.demo: Sfx.say(quem, f[1])

func _calado() -> bool: return _t >= _voz_ate and _fila.is_empty()
func _estoura(txt: String, p: Vector2, fs: int, cor: Color, dur := 1.0) -> void: _est.append({"txt": txt, "p": p, "fs": fs, "cor": cor, "t": 0.0, "dur": dur})
func _avisa(m: String, c := UiTheme.CREAM) -> void: msg = m; msg_cor = c
func _vai(f: String) -> void: fase = f; t = 0.0

# ------------------------------------------------------------ ESCOLHAS
func _comeca() -> void:
	passo = 0; disf = ""; pose = 0; desconfia = 0.0; ajudou = false; distrai = 0.0; coceira = {}; _ic = 0; _ti = 0.0
	sx = -60.0; s_dir = 1.0
	_vai("escolhe"); _abre_passo()

func _abre_passo() -> void:
	tempo_max = clampf((8.0 if volta == 0 else 5.2) - 0.6 * _hand(), 4.0, 9.0); tempo = tempo_max
	t = 0.0; cartas = []
	if volta > 0 and passo == 1: _diz("moreira", S_ANDA[volta - 1] if volta != 1 or cafe_usado else S_CAFE[0])      # a pista
	match _passo():
		"lugar":
			lugar = ""
			for l in LUGARES: if not LUGARES[l]["d"] in usados: cartas.append(l)      # só lugar que ainda tem disfarce certo
			_avisa("ELE VOLTOU! Toque no LUGAR onde você vai se enfiar.", UiTheme.YELLOW)
		"disf":
			var certo: String = LUGARES[lugar]["d"]
			var resto := DISF.keys().filter(func(q): return q != certo and not q in usados)
			resto.shuffle(); cartas = [certo] + resto.slice(0, 2); cartas.shuffle()
			_avisa("Vira o quê? O que COMBINA com: %s" % LUGARES[lugar]["n"], UiTheme.YELLOW)
		"pose":
			cartas = [0, 1]; cartas.shuffle()
			_avisa("E a pose? Faz pose de %s de verdade!" % String(DISF[disf]["n"]).to_lower(), UiTheme.YELLOW)

func _escolhe(i: int) -> void:
	if fase != "escolhe" or i < 0 or i >= cartas.size(): return
	Sfx.play("clique", -6)
	match _passo():
		"lugar": lugar = cartas[i]
		"disf": disf = cartas[i]; Sfx.play("desliza", -8); _estoura("PUF!", _cab() + Vector2(0, 30), 26, Color("ff9a1f"), 0.6)
		"pose": pose = cartas[i]
	passo += 1
	if passo < _V()["passos"].size(): _abre_passo(); return
	desconfia = (6.0 if combina() else 52.0) + (20.0 if pose == 1 else 0.0)
	_vai("anda"); _diz("adilson", A_PENSA[disf])
	_avisa("Vira paisagem... ele tá vindo olhar.", UiTheme.CREAM)

# ------------------------------------------------------------ ROTEIRO
func _process(delta: float) -> void:
	var d := minf(delta, 0.1)
	_t += d; t += d
	_shake = maxf(0.0, _shake - d * 2.5); _seg = maxf(0.0, _seg - d * 2.0); _am["t"] = float(_am["t"]) + d
	_sobe = lerpf(_sobe, 1.0 if fase == "escolhe" and _passo() != "lugar" else 0.0, 1.0 - exp(-d * 8.0))
	_dog = move_toward(_dog, 1.0 if coceira.get("tipo", "") == "caramelo" else 0.0, d * 2.6)
	for e: Dictionary in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e: Dictionary) -> bool: return float(e["t"]) < float(e["dur"]))
	if not _fila.is_empty() and _t >= _voz_ate:
		var f: Array = _fila.pop_front()
		if _t <= float(f[2]): _diz(f[0], f[1])
	if done: queue_redraw(); return
	match fase:
		"escolhe":
			sx = move_toward(sx, 18.0, 30.0 * d)
			tempo -= d
			if autoplay and t > 0.2: _escolhe(randi() % cartas.size())
			elif tempo <= 0.0: _estoura("PEGOU O QUE TINHA!", Vector2(344, 190), 26, Color("8a4ce0"), 1.0); _escolhe(randi() % cartas.size())
		"anda":
			_anda(float(LUGARES[lugar]["s"]), 125.0, d)
			if absf(sx - float(LUGARES[lugar]["s"])) < 1.0 and t > 1.0:
				s_dir = signf(float(LUGARES[lugar]["x"]) - sx); _vai("encara")
				_diz("moreira", S_NORMAL if combina() else S_ESTRANHO)
				_avisa("NÃO SE MEXE! " + ("Ele nem reparou em você." if combina() else "Ele achou esse enfeite esquisito..."), UiTheme.GREEN if combina() else UiTheme.ORANGE)
		"encara": _encara(d)
		"passou":
			if t > 0.7: _anda(760.0, 150.0, d)
			if sx >= 755.0 and _calado():
				usados.append(disf); volta += 1; _comeca()
				_diz("moreira", S_VOLTA[volta - 1], true); Sfx.play("porta", -6)
		"quepe":
			if t > 0.9: _quepe = minf(1.0, _quepe + d * 1.8)
			if t > 0.9 and not _careca: _careca = true; Sfx.play("desliza", -4)
			if t > 1.6 and _est.is_empty() and _calado() and not win:
				win = true; _estoura("VIROU CABIDEIRO!", Vector2(344, 150), 40, Color("2fb457"), 2.4); Sfx.play("vitoria", -4)
				_avisa("Ele foi embora careca. E você ganhou um quepe.", UiTheme.GREEN)
			if win: _anda(780.0, 150.0, d)
			if win and sx > 770.0 and t > 4.0 and not done: _fim()
		"pega":
			sx = move_toward(sx, float(LUGARES[lugar]["s"]) + s_dir * 26.0, 60.0 * d)
			if t > 0.8 and _calado():
				_vai("grito"); _shake = 1.0; _diz("adilson", A_GRITO[disf], true); Input.vibrate_handheld(120)
				Sfx.play("meme_trombone", -8)
				_estoura("O SANTO GRITOU!" if disf == "santo" else "AAAAI!", Vector2(_livre(), 215), 38, Color("ff5a3c"), 2.0)
		"grito":
			if t > 1.0 and _calado() and t < 90.0: t = 100.0; _diz("moreira", S_ACHOU)
			if t > 100.5 and _calado() and not done: _fim()
	queue_redraw()

func _anda(x: float, v: float, d: float) -> void:
	if absf(x - sx) > 1.0: s_dir = signf(x - sx)
	sx = move_toward(sx, x, v * d)

func _encara(d: float) -> void:
	if distrai > 0.0:
		distrai -= d
		if distrai <= 0.0: _avisa("Ele voltou a te olhar. Firme!", UiTheme.CREAM)
		return
	desconfia += d * (1.6 if combina() else 5.5)
	_ti += d
	var cs: Array = _V()["coceiras"]
	var dur: float = float(_V()["tempo"])
	if coceira.is_empty() and _ic < cs.size() and _ti >= 1.5 + (dur - 1.5) * _ic / cs.size():
		coceira = {"tipo": cs[_ic], "p": 0.0, "dur": clampf(2.5 - 0.25 * volta - 0.2 * _hand(), 1.5, 2.8)}
		_ic += 1; _avisa(DICA[coceira["tipo"]], UiTheme.YELLOW)
		Sfx.play({"mosca": "meme_grilo", "espirro": "desliza", "caramelo": "latido"}[coceira["tipo"]], -10)
	if not coceira.is_empty():
		coceira["p"] = float(coceira["p"]) + d / float(coceira["dur"])
		if autoplay and vapor() and randf() < 0.01: _cafe(); return
		if autoplay and na_hora() and randf() < 0.2: _segura()
		elif float(coceira.get("p", 0.0)) >= 1.0: _mexeu(36.0)
	_confere()
	if fase == "encara" and _ti >= dur and coceira.is_empty() and _ic >= cs.size() and _calado(): _passa()

func na_hora() -> bool: return not coceira.is_empty() and float(coceira["p"]) >= J0 and float(coceira["p"]) <= J1

func _segura() -> void:
	if fase != "encara" or coceira.is_empty() or distrai > 0.0: return
	if na_hora():
		acertos += 1; _seg = 1.0; desconfia = maxf(0.0, desconfia - 8.0)
		Sfx.play("combo", -5); Input.vibrate_handheld(35)
		_estoura({"mosca": "NEM PISCOU!", "espirro": "ENGOLIU!", "caramelo": "AGUENTOU!"}[coceira["tipo"]], _cab() + Vector2(0, -34), 26, Color("2fb457"), 0.9)
		coceira = {}; _avisa("Segurou! Continua paisagem.", UiTheme.GREEN)
	else: _mexeu(22.0)       # antes da hora também é se mexer

func _mexeu(pena: float) -> void:
	falhas += 1; desconfia += pena; _shake = 0.8
	Sfx.play("meme_bonk", -6)
	_estoura({"mosca": "TAPA NA MOSCA!", "espirro": "ATCHIM!", "caramelo": "HIHIHI!"}[coceira["tipo"]], _cab() + Vector2(0, -34), 28, Color("ff5a3c"), 1.0)
	coceira = {}; _avisa("Se mexeu! Ele desconfiou.", UiTheme.RED)
	if desconfia < 100.0: _diz("moreira", S_SUOU)
	_confere()

func _confere() -> void:
	if volta == 0: desconfia = minf(desconfia, 88.0)       # a primeira volta é pra aprender: assusta, mas não acaba
	if desconfia >= 100.0 and fase == "encara":
		desconfia = 100.0; coceira = {}; _vai("pega"); _diz("moreira", S_PEGA[disf], true)
		_avisa("Ih... ele chegou perto demais.", UiTheme.RED)

func _passa() -> void:
	if volta >= VOLTAS.size() - 1:
		_vai("quepe"); _diz("moreira", S_QUEPE, true); _avisa("Ele gostou do enfeite...", UiTheme.GREEN); return
	_vai("passou"); _estoura("PASSOU!", Vector2(344, 130), 34, Color("2fb457"), 1.2); Sfx.play("premio", -6)
	_diz("adilson", A_UFA)
	if volta == 1: _diz("moreira", S_BANHEIRO)
	_avisa("Ele foi conferir o banheiro.", UiTheme.GREEN)

## PONTO FRACO (31/12): a garrafa térmica no palquinho solta vapor de vez em quando. Tocou com vapor, ele vai atrás do cafezinho.
const TERMICA := Vector2(214.0, 330.0)
const S_CAFE := [["Que cheiro é esse? Café passado agora?", "cafe0"], ["Um golinho só. Eu tô em serviço, mas o café não tá.", "cafe1"]]
func vapor() -> bool: return not cafe_usado and fase in ["encara", "anda"] and fposmod(_t, 4.2) < 2.3
func _cafe() -> void:
	if fase != "encara" or cafe_usado or distrai > 0.0: return
	if not vapor(): _avisa("A garrafa tá fechada. Espera sair o vapor.", UiTheme.CREAM); Sfx.play("clique", -10); return
	cafe_usado = true; distrai = 4.6; desconfia = maxf(0.0, desconfia - 45.0); coceira = {}; Chefes.descobriu("moreira")
	_diz("moreira", S_CAFE[1], true); Sfx.play("derrama", -4); Input.vibrate_handheld(50)
	_estoura("PONTO FRACO!", Vector2(_livre(), 170), 36, Color("2fb457"), 1.4); _avisa("CAFEZINHO! Ele esqueceu até o mandado.", UiTheme.GREEN)

func _termica() -> void:
	var c := _p(TERMICA); var s := 58.0 * _k; var tx := Itens.tex("itens")
	draw_circle(c + Vector2(0, 1) * _k, 9.0 * _k, Color(0, 0, 0, 0.25))
	if vapor(): draw_texture_rect_region(tx, Rect2(c - Vector2(s / 2, s), Vector2(s, s)), Rect2(11 * 64, 0, 64, 64))
	else: draw_texture_rect_region(tx, Rect2(c - Vector2(s / 2, s * 0.72), Vector2(s, s * 0.72)), Rect2(11 * 64, 18, 64, 46))
	if vapor():
		for i in 3:
			var f := fposmod(_t * 0.7 + i * 0.33, 1.0)
			draw_circle(c + Vector2(sin(_t * 3.0 + i) * 6.0, -52.0 - 36.0 * f) * _k, (3.0 + 5.0 * f) * _k, Color(1, 1, 1, 0.35 * (1.0 - f)))

func _ajuda() -> void:
	if fase != "encara" or ajudou or _V()["ajuda"] == "" or distrai > 0.0: return
	ajudou = true
	var a: Dictionary = AJUDA[_V()["ajuda"]]
	_am = {"q": _V()["ajuda"], "t": 0.0}; distrai = 2.8; desconfia = maxf(0.0, desconfia - 28.0)
	if not coceira.is_empty(): coceira = {}                # de costas, pode coçar à vontade
	Sfx.play(a["sfx"], -2); _diz(_V()["ajuda"], a["f"], true); _diz("moreira", a["r"])
	_estoura(a["bum"], Vector2(_livre(), 170), 34, Color("ff9a1f"), 1.1); Input.vibrate_handheld(40)
	_avisa("DISTRAIU! Ele virou de costas. Coça à vontade!", UiTheme.GREEN)

func _fim() -> void:
	if done: return
	done = true
	finished.emit({"win": win, "rounds": volta + (1 if win else 0), "suspeitas": falhas, "score": acertos, "disfarce": disf})

# ------------------------------------------------------------ TOQUE
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if e.pressed: _toca(e.position)

func _toca(p: Vector2) -> void:
	if done: return
	if fase == "escolhe":
		if t < 0.25: return                                # toque repetido não escolhe sem querer
		for i in _rects.size(): if (_rects[i] as Rect2).has_point(p): _escolhe(i); return
	elif fase == "encara":
		if not cafe_usado and p.distance_to(_p(TERMICA + Vector2(0, -26))) < 36.0 * _k: _cafe()
		elif not ajudou and _V()["ajuda"] != "" and _btn.grow(6).has_point(p): _ajuda()
		else: _segura()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_interact") or e.is_action_pressed("ui_accept"): _segura(); get_viewport().set_input_as_handled()

# ------------------------------------------------------------ DESENHO
func _p(v: Vector2) -> Vector2: return _off + v * _k
## cabeça do Adilson, em coordenadas do cenário
func _cab() -> Vector2:
	if lugar == "": return Vector2(344, 160)
	var L: Dictionary = LUGARES[lugar]; var c: Vector2 = DISF[disf]["c"] if disf != "" else Vector2(88, 40)
	if disf == "cadeira" and pose == 1: c = Vector2(88, 60)
	return Vector2(float(L["x"]), float(L["y"])) + (c - Vector2(88, 208)) * EA

## lado da tela longe do disfarce (pra quem ajuda e pros estouros não taparem você)
func _livre() -> float: return 560.0 if lugar == "" or float(LUGARES[lugar]["x"]) < 344.0 else 170.0

var _bgv: Vivo.Fundo
static func t0v() -> float: return Time.get_ticks_msec() / 1000.0
func _draw() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0)
	_off = Vector2((W - 688.0 * _k) / 2.0, H - 384.0 * _k)
	# com os cartões abertos a cena sobe só o bastante pra ninguém ficar atrás deles
	if lugar != "" : _off.y = lerpf(_off.y, minf(_off.y, H - 122.0 - float(LUGARES[lugar]["y"]) * _k), _sobe)
	var sh := Vector2(randf_range(-5, 5), randf_range(-4, 4)) * _shake; _off += sh
	_bgv.poe(_off, _k); Vivo.ventilador(self, _k, _off, Vector2(199, 78), t0v(), 36.0, 5.0); Vivo.ventilador(self, _k, _off, Vector2(453, 86), t0v(), 36.0, 6.0)
	Vivo.poeira(self, Rect2(150, 110, 380, 170), _k, _off, t0v()); Vivo.mosca(self, _k, _off, Vector2(330, 170), t0v())
	_termica(); _adilson()
	_sargento()
	if _dog > 0.0: _caramelo()
	_amigo()
	_coceira()
	_off -= sh
	if fase == "escolhe" and _passo() == "lugar": _marca_lugares()
	_baloes()
	for e: Dictionary in _est: MgUi.estouro(self, _p(e["p"]), e["txt"], e["fs"], e["cor"], e["t"], e["dur"])
	_hud(W, H)

func _adilson() -> void:
	if lugar == "": return
	var L: Dictionary = LUGARES[lugar]; var pe := Vector2(float(L["x"]), float(L["y"]))
	_sombra(pe, 26.0)
	if disf == "":      # ainda de camisa listrada, em pânico
		var s := 0.95 * _k; var q := 1 + int(_t * 10.0) % 4
		draw_texture_rect_region(_tex["a"], Rect2(_p(pe) - Vector2(88.0, 141.0) * s, Vector2(176, 144) * s), Rect2(q * 176, 288, 176, 144)); return
	var c := pose
	var tr := 0.0
	if fase == "grito": c = 2 + (clampi(int(t * 11.0), 0, 7) if t < 0.75 else 4 + int(_t * 9.0) % 4)
	elif not coceira.is_empty(): tr = sin(_t * 52.0) * (0.6 + 2.2 * float(coceira["p"]))
	var e := EA * _k
	var o := _p(pe) - Vector2(88.0, 208.0) * e + Vector2(tr, 0)
	draw_texture_rect_region(_tex[disf], Rect2(o, Vector2(176, 208) * e), Rect2(c * 176, 0, 176, 208), Color.WHITE.lerp(Color(1.3, 1.5, 1.3), _seg * 0.6))
	if _quepe > 0.0:    # o quepe voa da cabeça dele pra sua
		var a := Vector2(sx + 2.0, CHAO - 128.0); var b := _cab() + Vector2(0, -27.0)
		if disf in ["cadeira", "abajur"] : b = pe + Vector2(0, -196.0 * EA)
		var q2 := a.lerp(b, _quepe) - Vector2(0, 46.0 * sin(_quepe * PI))
		draw_texture_rect(_tex["quepe"], Rect2(_p(q2) - Vector2(23, 14) * _k, Vector2(46, 20) * _k), false)

func _sargento() -> void:
	var s := 1.08 * _k; var pe := _p(Vector2(sx, CHAO + 4.0))
	_sombra(Vector2(sx, CHAO + 4.0), 32.0)
	var tx: Texture2D = _tex["s"]; var ln := 0; var q := 0
	var andando := (fase == "escolhe" and sx < 17.0) or fase == "anda" or (fase == "passou" and t > 0.7) or (fase == "quepe" and win)
	if andando: q = 1 + int(_t * 9.0) % 8
	elif fase == "encara" and distrai > 0.0: ln = 1; q = clampi(1 + int((2.8 - distrai) * 14.0), 1, 8)
	elif fase == "encara": ln = 2; q = clampi(int(t * 9.0), 0, 8) if t < 1.0 else 5 + int(_t * 3.0) % 3
	elif fase == "pega" and disf != "santo": ln = 2; q = 3
	elif fase == "grito" and t >= 100.0: ln = 3; q = 7 + int(_t * 6.0) % 2
	elif fase == "grito": ln = 2; q = 3
	var de := Rect2(q * 144, ln * 144, 144, 144)
	if _careca: tx = _tex["moreira_careca"]; de = Rect2((int(_t * 9.0) % 8 if andando else 7) * 144, 0, 144, 144)
	elif disf == "santo" and (fase == "pega" or (fase == "grito" and t < 100.0)): tx = _tex["moreira_vela"]; de = Rect2(0, 0, 144, 144)
	draw_set_transform(pe, 0, Vector2(s_dir if distrai <= 0.0 else 1.0, 1))
	draw_texture_rect_region(tx, Rect2(-72.0 * s, -133.0 * s, 144.0 * s, 144.0 * s), de)
	draw_set_transform(Vector2.ZERO)
	if tx == _tex["moreira_vela"]: draw_circle(_p(Vector2(sx + s_dir * 50.0, CHAO - 108.0)), (13.0 + 2.0 * sin(_t * 17.0)) * _k, Color(1.0, 0.75, 0.25, 0.25))

func _caramelo() -> void:
	var L: Dictionary = LUGARES[lugar]
	var lado := -1.0 if float(L["s"]) > float(L["x"]) else 1.0        # vem do lado contrário do sargento
	var x := float(L["x"]) + lado * lerpf(260.0, 40.0, _dog)
	var y := minf(float(L["y"]) + 6.0, CHAO) if lugar != "altar" else CHAO - 18.0
	draw_set_transform(_p(Vector2(x, y)), 0, Vector2(-lado, 1))
	draw_texture_rect_region(_tex["caramelo"], Rect2(Vector2(-48, -86) * _k, Vector2(96, 96) * _k), Rect2((int(_t * 11.0) % 8) * 96, 0, 96, 96))
	draw_set_transform(Vector2.ZERO)

## quem ajuda aparece na frente, por baixo da tela
func _amigo() -> void:
	var at := float(_am["t"])
	if _am["q"] == "" or at > 2.6: return
	var a: Dictionary = AJUDA[_am["q"]]
	var sob := clampf(at / 0.18, 0, 1) * clampf((2.6 - at) / 0.25, 0, 1)
	var c: int = clampi(int(at * 11.0), 1, 8) if at < 0.8 else [4, 5, 6, 5][int(at * 7.0) % 4]
	var e := 1.35 * _k
	draw_texture_rect_region(_tex["am"], Rect2(_p(Vector2(_livre(), 430.0 + 170.0 * (1.0 - sob))) - Vector2(80, 144) * e, Vector2(160, 144) * e), Rect2(c * 160, int(a["l"]) * 144, 160, 144))

## a tentação de se mexer: o anel fecha até o nariz; no verde é a hora de tocar
func _coceira() -> void:
	if coceira.is_empty(): return
	var p := float(coceira["p"]); var c := _cab(); var ok := na_hora()
	var cor := UiTheme.GREEN if ok else UiTheme.YELLOW
	var alvo := 21.0 * _k
	draw_arc(_p(c), alvo, 0, TAU, 40, Color(cor, 0.9), 4.0, true)
	draw_arc(_p(c), alvo + maxf(0.0, (J0 + 0.1 - p)) * 95.0 * _k, 0, TAU, 48, Color(cor, 0.95), 5.0, true)
	match coceira["tipo"]:
		"mosca":
			var r := maxf(0.0, 1.0 - p / J0)
			var m := c + Vector2(cos(_t * 7.0) * 72.0 * r + 5.0, sin(_t * 9.0) * 40.0 * r + 3.0)
			draw_texture_rect_region(_tex["mosca"], Rect2(_p(m) - Vector2(12, 12) * _k, Vector2(24, 24) * _k), Rect2((int(_t * 24.0) % 2) * 32, 0, 32, 32))
		"espirro":
			var n := clampi(1 + int(p * 5.0), 1, 5)
			_text("A".repeat(n) + ("..." if p < J0 else "!!!"), _p(c + Vector2(0, -34.0 - 8.0 * p)), 18 + int(18.0 * p), Color.WHITE.lerp(Color("ff8a6a"), p))
	if ok: _text("TOCA!", _p(c + Vector2(0, 44)), 24, UiTheme.GREEN)

func _sombra(c: Vector2, r: float) -> void:
	draw_set_transform(_p(c), 0, Vector2(1, 0.26)); draw_circle(Vector2.ZERO, r * _k, Color(0, 0, 0, 0.4)); draw_set_transform(Vector2.ZERO)

func _marca_lugares() -> void:
	_rects.clear()
	for l in cartas:
		var L: Dictionary = LUGARES[l]; var x := float(L["x"])
		var a := _p(Vector2(x - 58.0, float(L["y"]) - 140.0)); var b := _p(Vector2(x + 58.0, float(L["y"]) + 10.0))
		var r := Rect2(a, b - a); _rects.append(r)
		var pul := 0.5 + 0.5 * sin(_t * 6.0)
		draw_rect(r, Color(UiTheme.YELLOW, 0.10 + 0.10 * pul)); draw_rect(r, Color(UiTheme.YELLOW, 0.9), false, 3.0)
		var s := Vector2(r.get_center().x, r.position.y + 14.0 + 6.0 * pul)
		draw_colored_polygon(PackedVector2Array([s + Vector2(-13, -12), s + Vector2(13, -12), s + Vector2(0, 8)]), UiTheme.YELLOW)
		var ls := _duas(L["n"])
		for i in ls.size(): _text(ls[i], Vector2(r.get_center().x, r.end.y - 8.0 - 18.0 * (ls.size() - 1 - i)), MgUi.cabe(ls[i], r.size.x - 6, 17), Color.WHITE)

func _duas(s: String) -> Array:
	var i := s.find(" DE "); if i < 0: i = s.find(" DO ")
	if i < 0: i = s.find(" DA ")
	if i < 0: i = s.find(" ") if s.length() > 11 else -1
	return [s] if i < 0 else [s.substr(0, i), s.substr(i + 1)]

func _baloes() -> void:
	for q: String in _balao:
		var b: Array = _balao[q]
		if _t > float(b[2]): continue
		var c := Vector2(sx, CHAO - 134.0)
		var lado := 0
		if q == "adilson":
			c = _cab() + Vector2(0, -24.0)
			if lugar == "altar": lado = 1; c = _cab() + Vector2(26.0, 0)      # lá em cima não cabe balão sobre a cabeça
		elif q == "moreira" and fase == "escolhe": lado = 1; c = Vector2(160.0, 150.0)      # ainda na porta: fala ao lado do altar, sem tampar
		elif q == "moreira" and fase in ["encara", "pega", "grito"]: c.x -= s_dir * 62.0      # não tampa o disfarce
		if q in AJUDA: c = Vector2(_livre(), 262.0)
		c.x = clampf(c.x, 40.0, 640.0)
		MgUi.balao(self, _p(c), b[0], 230.0, 15, lado, clampf((_t - float(b[1])) / 0.16, 0.0, 1.0), Color("2b3d6b") if q == "moreira" else Color("3a2012"))

func _hud(W: float, H: float) -> void:
	MgUi.faixa(self, 0, 30, W, 0.75)
	_text(msg, Vector2(W / 2 - 60.0, 21), MgUi.cabe(msg, W - 170.0, 16), msg_cor)
	# desconfiança do sargento
	var bx := Rect2(W - 128, 9, 118, 13)
	draw_rect(bx.grow(2), Color("2a130a")); draw_rect(bx, Color("4a3a30"))
	var f := clampf(desconfia / 100.0, 0, 1)
	draw_rect(Rect2(bx.position, Vector2(bx.size.x * f, bx.size.y)), UiTheme.GREEN.lerp(UiTheme.RED, f))
	_text("DESCONFIANÇA", Vector2(W - 69, 43), 13, Color.WHITE)
	for i in 3: draw_circle(Vector2(W - 120 + i * 16, 56), 6, Color("2a130a")); draw_circle(Vector2(W - 120 + i * 16, 56), 4.5, UiTheme.GREEN if i < volta or win else (UiTheme.YELLOW if i == volta else Color("5a4a3a")))
	if fase == "escolhe":
		draw_rect(Rect2(0, 30, (W - 142.0) * clampf(tempo / tempo_max, 0, 1), 6), UiTheme.YELLOW if tempo > 2.0 else UiTheme.RED)
		if _passo() != "lugar": _cartoes(W, H)
	elif fase == "encara" and _V()["ajuda"] != "" and not ajudou:
		var tb: String = AJUDA[_V()["ajuda"]]["b"]
		var bw := minf(280.0, W * 0.4); _btn = Rect2(W - bw - 12 if float(LUGARES[lugar]["x"]) < 344.0 else 12.0, H - 58, bw, 48)
		UiTheme.desenha_botao(self, _btn, tb, UiTheme.B_PERIGO, MgUi.cabe(tb, bw - 22, 17))

## cartões com o desenho do disfarce (ou da pose)
func _cartoes(W: float, H: float) -> void:
	_rects.clear()
	var n := cartas.size(); var bw := minf(236.0, (W - 20.0 - 8.0 * (n - 1)) / n); var y := H - 112.0
	draw_rect(Rect2(0, y - 6, W, 118), Color(0.10, 0.07, 0.05, 0.94))
	for i in n:
		var r := Rect2((W - n * bw - (n - 1) * 8.0) / 2.0 + i * (bw + 8.0), y, bw, 104)
		_rects.append(r)
		RelevoBox.novo(UiTheme.B_CREME).draw(get_canvas_item(), r)
		var dq: String = cartas[i] if _passo() == "disf" else disf
		var c: int = 0 if _passo() == "disf" else int(cartas[i])
		draw_texture_rect_region(_tex[dq], Rect2(r.position + Vector2(4, 2), Vector2(82, 97)), Rect2(c * 176, 0, 176, 208))
		var nome: String = DISF[dq]["n"] if _passo() == "disf" else DISF[dq]["p"][c]
		var ls := _duas(nome)
		for j in ls.size():
			var fs := MgUi.cabe(ls[j], bw - 98.0, 18); var w := _font.get_string_size(ls[j], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(_font, Vector2(r.position.x + 88.0 + (bw - 98.0 - w) / 2.0, r.get_center().y + 4.0 + 22.0 * (j - (ls.size() - 1) * 0.5)), ls[j], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("2a1a10"))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
