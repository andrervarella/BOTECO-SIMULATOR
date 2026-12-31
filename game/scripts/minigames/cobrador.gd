extends "res://scripts/minigames/base_mg.gd"
## FUGA DO CARNÊ (25/12/2026): a loja da geladeira contratou o Expedito, que cobra o Adilson AO VIVO, correndo atrás com o microfone.
## Os dois polegares são as pernas: ESQUERDA, DIREITA, ESQUERDA... Deslize pra CIMA (ou aperte os dois juntos) pra pular.
## Uma novidade por vez: primeiro só correr; depois os obstáculos; no fim, a própria geladeira.

const FALAS := [["Devedor em fuga! Eu repito: devedor em fuga, e de chinelo!", "cb_le0"], ["Parcela três de quarenta e oito! Geladeira duas portas! E ele não tem nem a porta de casa!", "cb_le1"],
	["Dona Cotinha, a senhora é testemunha! Ele correu ou não correu?", "cb_le2"], ["O juro tá correndo mais que ele, minha gente!", "cb_le3"]]
const ABRE := ["Atenção, minha gente! Estamos ao vivo com o Adilson, que deve quarenta e cinco parcelas de uma geladeira que ficou com a ex!", "cb_intro"]
const PEGA := ["Pegamos! Adilson, fala aqui pro povo: vai ser no Pix ou na vergonha?", "cb_pega"]
const CANSA := ["Cortamos... a transmissão... O repórter... precisa... de água.", "cb_cansa"]
const A_CORRE := ["Geladeira?! Eu não tenho nem água gelada!", "cb_corre"]
const A_CANELA := ["Ai, minha canela!", "cb_canela"]
const A_DONA := ["Desculpa, dona! É emergência financeira!", "cb_dona"]
const OBST := {"bacia": "BANHO DE GRAÇA!", "galinha": "CÓÓÓ!", "cadeira": "CAPOTOU!", "muro": "TIJOLADA!", "lixo": "CASCA DE BANANA!", "bicicleta": "PEDALOU!", "geladeira": "A GELADEIRA!"}
const PISTA := 118.0            # metros até o bar
const PULO := 0.62

var fase := "abre"             # abre | corre | ganhou | pego
var v := 0.0                   # m/s
var x := 0.0
var folga := 9.0               # metros entre os dois
var ult := -1                  # última perna (0 esq, 1 dir)
var ult_t := -9.0
var ar := -1.0                 # tempo no ar (-1: no chão)
var obs := []                  # {x, tipo, bateu}
var _prox := 26.0
var tombos := 0
var pulou := 0
var tropeca := 0.0
var _ini := {}
var _anim := 0.0
var _anim_e := 0.0
var _ifala := 0
var _pfala := 5.0
var _at := 0.0
var auto_ritmo := 0.2         # robô: segundos entre passadas
var auto_pulo := 0.75
var _aviso := false
## PONTO FRACO (31/12): notícia melhor que a dívida. A vizinhança solta manchete no ar; pule nela. BOMBA para o Expedito, bobagem não.
const BOMBAS := ["O PREFEITO USA PERUCA!", "O PADRE GANHOU NO BICHO!", "A COTINHA TEM NAMORADO!", "O NALDO CANTOU AFINADO!"]
const BOBAGENS := ["O PÃO SUBIU 2 CENTAVOS", "TALVEZ CHOVA", "O FIADO LATIU", "HOJE TEM FEIRA"]
const E_FURO := ["Para tudo! Isso é furo! Repete, minha senhora, repete devagar!", "cb_furo"]
const E_BOBO := ["Isso não é notícia, minha senhora, isso é conversa de fila!", "cb_bobo"]
var anota := 0.0
var _nn := 0
var furos := 0

func _abre() -> void:
	_pega("cobrador", ["adilson", "reporter", "cansado", "bacia", "galinha", "cadeira", "muro", "lixo", "bicicleta", "geladeira", "carne"])
	_tex["rua"] = load("res://assets/ui/minigames/calcada_bg.png"); _tex["chinelo"] = load("res://assets/props/cena/chinelo.png")
	_ifala = randi() % 4
	_diz("expedito", ABRE[0], ABRE[1])

func vel_rep() -> float: return 4.75 + 1.15 * clampf(x / PISTA, 0, 1) + 0.35 * _hand() - (0.5 if int(GS.f("mgv_cobrador", 0)) <= 1 else 0.0)      # na primeira vez o Expedito corre mais devagar

func _passo(d: float) -> void:
	tropeca = maxf(0.0, tropeca - d)
	match fase:
		"abre":
			if (t > 0.8 and _calado()) or v > 1.0: fase = "corre"; t = 0.0; _diz("adilson", A_CORRE[0], A_CORRE[1])
		"corre": _corre(d)
		"ganhou", "pego":
			v = move_toward(v, 0.0, d * 9.0); x += v * d
			if t > 1.6 and _calado(): _acaba({"win": fase == "ganhou", "score": pulou, "tombos": tombos, "furos": furos, "folga": folga})
	_anim += v * d * 1.55; _anim_e += (v if fase != "corre" else vel_rep()) * d * 1.5

func _corre(d: float) -> void:
	if autoplay: _auto(d)
	v = maxf(0.0, v - d * (1.5 + v * 0.32) * (0.25 if ar >= 0.0 else 1.0)); x += v * d      # no ar o pé não freia: pular não pode custar a corrida
	if ar >= 0.0:
		ar += d
		if ar > PULO: ar = -1.0; Sfx.play("desliza", -16)
	anota = maxf(0.0, anota - d)
	folga = minf(15.0, folga + (v - vel_rep() * (0.25 if anota > 0.0 else 1.0)) * d * (1.0 if t > 1.5 else 0.3))
	# obstáculos: só depois dos primeiros metros; a geladeira fecha a pista
	if x > 20.0 and _prox < PISTA - 12.0 and x + 16.0 > _prox:
		obs.append({"x": _prox, "tipo": ["bacia", "galinha", "cadeira", "muro", "lixo", "bicicleta"][randi() % 6], "bateu": false})
		if _nn == 0 or randf() < 0.55:      # manchete no meio do vão, na altura do pulo; a primeira é sempre bomba
			var bomba := _nn == 0 or randf() < 0.5; var L: Array = BOMBAS if bomba else BOBAGENS
			obs.append({"x": _prox + 6.0, "tipo": "noticia", "bateu": false, "txt": L[(_nn + int(_prox)) % L.size()], "bomba": bomba}); _nn += 1; _prox += 2.5
		_prox += randf_range(11.5, 15.0) - 1.6 * clampf(_hand(), -0.6, 1.0)
	elif x + 16.0 > PISTA - 7.0 and (obs.is_empty() or obs[-1]["tipo"] != "geladeira"): obs.append({"x": PISTA - 5.0, "tipo": "geladeira", "bateu": false})
	for o: Dictionary in obs:
		if o["bateu"] or absf(float(o["x"]) - x) > 0.75: continue
		if o["tipo"] == "noticia":
			if altura() > 0.3: o["bateu"] = true; _noticia(o)
			continue
		o["bateu"] = true
		if altura() > (0.42 if o["tipo"] != "geladeira" else 0.5): pulou += 1; Sfx.play("combo", -10); _estoura("PULOU!", Vector2(size.x * 0.76, size.y * 0.58), 22, Color("2fb457"), 0.6)
		else:
			tombos += 1; tropeca = 0.55; v *= 0.35; folga -= 2.2; Input.vibrate_handheld(70); ar = -1.0
			Sfx.play({"galinha": "meme_boing", "bacia": "derrama", "muro": "caixa_quebra"}.get(o["tipo"], "meme_bonk"), -3)
			_estoura(OBST[o["tipo"]], Vector2(size.x * 0.72, size.y * 0.40), 28, Color("ff5a3c"), 1.0)
			var q: Array = A_CANELA if tombos % 2 == 1 else A_DONA
			_diz("adilson", q[0], q[1], false)
	obs = obs.filter(func(o: Dictionary) -> bool: return float(o["x"]) > x - 14.0)
	_pfala -= d
	if _pfala <= 0.0 and _calado():
		var f: Array = FALAS[_ifala % 4]; _ifala += 1; _pfala = 7.5
		_diz("expedito", f[0], f[1], false)
	if folga <= 0.0: fase = "pego"; t = 0.0; folga = 0.0; _diz("expedito", PEGA[0], PEGA[1]); Sfx.play("meme_trombone", -6); _est.clear(); _estoura("AO VIVO!", Vector2(size.x * 0.76, size.y * 0.42), 34, Color("ff5a3c"), 2.0)
	elif x >= PISTA: fase = "ganhou"; t = 0.0; _diz("expedito", CANSA[0], CANSA[1]); Sfx.play("vitoria", -6); _est.clear(); _estoura("ESCAPOU!", Vector2(size.x * 0.74, size.y * 0.42), 34, Color("2fb457"), 2.0)

func _noticia(o: Dictionary) -> void:
	if o["bomba"]:
		anota = 1.9; furos += 1; folga = minf(15.0, folga + 1.0); Chefes.descobriu("expedito"); Input.vibrate_handheld(50)
		Sfx.play("meme_boom", -8); _estoura("FURO DE REPORTAGEM!", Vector2(size.x * 0.7, size.y * 0.36), 28, Color("2fb457"), 1.3); _diz("expedito", E_FURO[0], E_FURO[1])
	else: folga -= 0.6; Sfx.play("meme_grilo", -6); _estoura("BOBAGEM!", Vector2(size.x * 0.72, size.y * 0.38), 24, Color("ff9a1f"), 0.9); _diz("expedito", E_BOBO[0], E_BOBO[1], false)

func altura() -> float: return sin(clampf(ar / PULO, 0, 1) * PI) if ar >= 0.0 else 0.0

func _auto(d: float) -> void:
	_at += d
	if _at >= auto_ritmo: _at = 0.0; _perna(1 - maxi(ult, 0))
	for o: Dictionary in obs:
		var f: float = float(o["x"]) - x
		if not o["bateu"] and (o["tipo"] != "noticia" or o["bomba"]) and f > 0.0 and f < v * PULO * 0.5 and randf() < auto_pulo: _pula()

## Uma passada. Trocar de perna empurra; repetir a mesma perna faz tropeçar.
func _perna(q: int) -> void:
	if not fase in ["abre", "corre"] or ar >= 0.0: return
	if q == ult: v *= 0.9; tropeca = maxf(tropeca, 0.12)
	else: v = minf(7.6, v + 0.95 * clampf((_t - ult_t) / 0.12, 0.35, 1.0)); Sfx.play("desliza", -22)
	ult = q; ult_t = _t

func _pula() -> void:
	if fase == "corre" and ar < 0.0 and tropeca <= 0.2: ar = 0.0; Sfx.play("meme_boing", -14)

func _aperta(id: int, p: Vector2) -> void:
	_ini[id] = [p, _t]
	for k in _ini:      # os dois polegares juntos também pulam
		if k != id and _t - float(_ini[k][1]) < 0.06: _pula(); return
	_perna(0 if p.x < size.x * 0.5 else 1)
func _arrasta(id: int, p: Vector2) -> void:
	if _ini.has(id) and (_ini[id][0] as Vector2).y - p.y > 26.0: _ini.erase(id); _pula()
func _solta(id: int, _p: Vector2) -> void: _ini.erase(id)
func _tecla(k: int, on: bool) -> void:
	if not on: return
	if k in [KEY_LEFT, KEY_A]: _perna(0)
	elif k in [KEY_RIGHT, KEY_D]: _perna(1)
	elif k in [KEY_SPACE, KEY_UP, KEY_W]: _pula()

func _draw() -> void:
	var W := size.x; var H := size.y; var m := 34.0         # pixels por metro
	var chao := _rua(_tex["rua"], x * m); var ax := W * 0.56
	for o: Dictionary in obs:
		if o["tipo"] == "noticia":
			if o["bateu"]: continue
			var nx := ax + (float(o["x"]) - x) * m; var ny := chao - 150.0 + 5.0 * sin(_t * 5.0); var g: String = o["txt"]
			draw_set_transform(Vector2(nx, ny), 0.12 * sin(_t * 7.0), Vector2.ONE); draw_texture_rect_region(Itens.tex("itens"), Rect2(-26, -26, 52, 52), Rect2(13 * 64, 0, 64, 64)); draw_set_transform(Vector2.ZERO)
			var gw := _font.get_string_size(g, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 18.0; var gr := Rect2(nx - gw / 2, ny - 56, gw, 25)
			draw_rect(gr.grow(2), Color("2a130a")); draw_rect(gr, Color("fff3d8")); draw_string(_font, gr.position + Vector2(9, 18), g, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("2a130a"))
			continue
		var tx: Texture2D = _tex[o["tipo"]]; var s := tx.get_size() * (1.45 if o["tipo"] == "geladeira" else 1.0)
		var ox := ax + (float(o["x"]) - x) * m; var rot := 0.0
		if o["bateu"] and tropeca > 0.0 and absf(float(o["x"]) - x) < 2.0: rot = 0.4 * sin(_t * 30.0)
		draw_set_transform(Vector2(ox, chao + 6), 0, Vector2(1, 0.25)); draw_circle(Vector2.ZERO, s.x * 0.5, Color(0, 0, 0, 0.35))
		draw_set_transform(Vector2(ox, chao + 6), rot, Vector2.ONE); draw_texture_rect(tx, Rect2(-s.x / 2, -s.y, s.x, s.y), false); draw_set_transform(Vector2.ZERO)
	# o repórter
	var rx := ax - 62.0 - folga * m * 0.72
	_sombra(rx, chao, 46)
	# parado também respira e gesticula: quem fala balança mais
	var par := v <= 0.4 and fase != "ganhou"; var rb := (absf(sin(_t * 7.0)) * 5.0 if Sfx.voice.playing else 1.5 + 1.5 * sin(_t * 2.6)) if par else 0.0; var ab := 1.5 + 1.5 * sin(_t * 3.4 + 1.0) if par and ar < 0.0 else 0.0
	if anota > 0.0 and fase == "corre": _quadro("cansado", int(_t * 9.0) % 3, 192, Rect2(rx - 96, chao - 172, 192, 192))
	elif fase == "ganhou": _quadro("cansado", int(_t * 5.0) % 6, 192, Rect2(rx - 96, chao - 172, 192, 192))
	else: _quadro("reporter", (int(_anim_e) % 8) if v > 0.4 or fase == "corre" else 3, 192, Rect2(rx - 96, chao - 172 + rb, 192, 192 - rb))
	# o Adilson
	var al := altura() * 74.0
	_sombra(ax, chao, 34 - al * 0.15)
	var q := 2 if ar >= 0.0 else (int(_anim) % 8 if v > 0.4 else 3)
	draw_set_transform(Vector2(ax, chao + 6 - al), (0.35 * sin(_t * 26.0) if tropeca > 0.15 else 0.0) + (-0.12 if ar >= 0.0 else 0.0), Vector2.ONE)
	_quadro("adilson", q, 144, Rect2(-72, -146 + ab, 151, 151 - ab)); draw_set_transform(Vector2.ZERO)
	_fala_em("expedito", Vector2(clampf(rx + 20, 90, W - 120), chao - 168), 268.0, 0, Color("2f78a8")); _fala_em("adilson", Vector2(ax + 20, chao - 150 - al), 200.0, 0, Color("c8692a"))
	_por_cima()
	# HUD: a corrida numa linha, do carnê até o bar
	var msg := "POLEGARES: esquerda, direita, esquerda, direita!" if x < 18.0 else ("DESLIZE PRA CIMA pra pular!" if pulou + tombos < 2 else ("Manchete boa no ar? PULE nela!" if furos == 0 and _nn > 0 else "O BAR TÁ LOGO ALI!" if x > PISTA * 0.75 else "Corre! Não deixa o microfone encostar!"))
	_topo(msg, UiTheme.YELLOW if pulou + tombos < 2 and x >= 18.0 else UiTheme.CREAM)
	var r := Rect2(W * 0.24, 42, W * 0.52, 9); _barra(r, x / PISTA, UiTheme.GREEN)
	draw_texture_rect(_tex["geladeira"], Rect2(r.end.x + 6, 32, 24, 32), false)
	draw_texture_rect(_tex["carne"], Rect2(r.position.x + r.size.x * clampf((x - folga * 1.4) / PISTA, 0, 1) - 11, 36, 22, 22), false)
	if folga < 3.2 and fase == "corre": draw_rect(Rect2(0, 0, W, H), Color(1, 0.1, 0.05, 0.10 + 0.08 * sin(_t * 12.0)))
	if fase in ["abre", "corre"]:
		var alt := int(_t * 4.0) % 2
		for i in 2:
			var on := false
			for dd in _dedos.values(): on = on or ((dd as Vector2).x < W * 0.5) == (i == 0)
			_polegar(Vector2(52 if i == 0 else W - 52, H - 52), 42 + (4 if x < 8.0 and alt == i else 0), Color("c8692a") if i == 0 else Color("2f78a8"), ["ESQ", "DIR"][i], on, _tex["chinelo"])

func _sombra(px: float, cy: float, r: float) -> void:
	draw_set_transform(Vector2(px, cy + 6), 0, Vector2(1, 0.22)); draw_circle(Vector2.ZERO, maxf(8.0, r), Color(0, 0, 0, 0.4)); draw_set_transform(Vector2.ZERO)
