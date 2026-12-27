extends Control
## CONSERTO (refeito em 23/12/2026 a pedido do André): motor grande na tela, Tonhão de costas mexendo nele, dois polegares.
## ESQUERDA: segura a peça firme. Segurou, a agulha sobe; soltou, desce. Mantenha no VERDE.
## DIREITA: dá uma puxada na chave. Só aperta com a agulha no verde; fora dele a chave escapa e o motor ESQUENTA.
## Ferveu: KABUM! e aparecem dois furos: tapa os dois ao mesmo tempo com os dois polegares e o conserto continua.
## No fim dá na partida: segura a chave e bombeia o acelerador até o motor pegar.
## Teclado: A/seta esquerda segura; L/espaço/seta direita puxa.

signal finished(result: Dictionary)

const PUXADAS := 8.0
## parafusos na imagem do motor (688x384), escolhidos onde a chave do Tonhão alcança
const PORCAS := [Vector2(350, 297), Vector2(434, 280), Vector2(292, 262)]
const PORCA_NOME := ["TAMPA DO RADIADOR", "ALTERNADOR", "DISTRIBUIDOR"]
const FALA := {
	"ini": ["Segura firme aí, meu rei, que o bicho tá tremendo.", "ct00"],
	"rapido": ["Devagar, véi. Parafuso não é ventilador.", "ct01"],
	"bom": ["Eita, que esse foi bonito!", "ct02"],
	"bom2": ["Apertou que nem promessa de painho!", "ct03"],
	"boom": ["Vixe Maria. Corre que vai estourar.", "ct04"],
	"furo": ["Tapa os furo, véi. Com as duas mão.", "ct05"],
	"remendo": ["Tava nos plano. Tudo calculado.", "ct06"],
	"partida": ["Agora dá na partida e reza.", "ct07"],
	"pegou": ["Pegou. Pegou, minha gente. Tá ronronando.", "ct08"],
}

var title := ""
var need := 3
var gamb := 3
var hits := 0
var tries := 0
var max_tries := 6
var autoplay := false
var done := false
var pega := true              # false: o carro da história não pega de jeito nenhum (só abre o distribuidor)

var fase := "porca"           # porca | boom | furos | partida | fim
var _ft := 0.0
var agulha := 0.25
var _va := 0.0
var verde := 0.6
var aperto := 0.0             # 0..1 da porca atual
var calor := 0.0
var booms := 0
var seg_e := false            # polegar esquerdo na tela
var seg_d := false
var _dedo_e := -99
var _dedo_d := -99
var _so_toque := false
var _avisou_calor := false
var _puxa_t := 9.0            # tempo desde a última puxada
var _bom_puxa := false
var tapa := 0.0               # 0..1 dos furos tapados
var rpm := 0.0
var _no_verde := 0.0
var _partidas := 0.0
var _t := 0.0
var _trem := 0.0
var _treme_motor := 0.0
var _tranco := 2.0            # carro que não pega: de vez em quando o dono vira a chave
var _fumaca := []             # {p, v, t, dur, k, tex}
var _faisca := []
var _est := []
var _fala_txt := ""
var _fala_t := 99.0
var _dica := ""
var _dica_cor := UiTheme.CREAM
var _dica_t := 99.0
var _ultima_fala := -99.0
var _girada := 0.0
var seq := 0
var seq_t := 9.0
var _font: Font
var _bg: Texture2D
var _mot: Texture2D
var _ton: Texture2D
var _boom: Texture2D
var _fum: Array = []
var _ronco: AudioStreamPlayer
var _chia: AudioStreamPlayer
var _z := 1.6
var _off := Vector2.ZERO
var _auto_t := 0.0

func _init(p_title: String, p_need: int, p_gamb: int) -> void:
	title = p_title; need = p_need; gamb = p_gamb
	pega = not title.to_lower().contains("distribuidor")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load("res://assets/ui/minigames/motor_bg.png")
	_mot = load("res://assets/ui/minigames/motor_liga.png")
	_ton = load("res://assets/ui/minigames/tonhao_conserta.png")
	if ResourceLoader.exists("res://assets/ui/minigames/motor_boom.png"): _boom = load("res://assets/ui/minigames/motor_boom.png")
	for f in ["fx_fumaca_cinza", "fx_fumaca_preta", "fx_fumaca_leve"]: _fum.append(load("res://assets/props/cena/%s.png" % f))
	_ronco = _laco("motor_lenta"); _chia = _laco("vapor")
	_nova_porca()
	_diz("ini")
	_avisa("Esquerda: SEGURE no verde.  Direita: PUXE a chave.", UiTheme.YELLOW)

func _laco(nome: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new(); add_child(p)
	var s = Sfx._load("res://assets/audio/sfx/%s.ogg" % nome)
	if s is AudioStreamOggVorbis:
		var c: AudioStreamOggVorbis = s.duplicate(); c.loop = true; p.stream = c
	p.volume_db = -80.0
	return p

func _som_laco(p: AudioStreamPlayer, liga: bool, db: float, tom := 1.0) -> void:
	if p == null or p.stream == null: return
	if liga:
		if not p.playing: p.play()
		p.volume_db = db + Sfx.g("Efeitos"); p.pitch_scale = clampf(tom, 0.5, 2.2)
	elif p.playing: p.stop()

func _hand() -> float: return float(GS.f("mg_handicap", 0.0))
func _larg() -> float: return clampf(0.27 + 0.022 * gamb - 0.035 * hits - 0.05 * _hand(), 0.18, 0.42)

func _nova_porca() -> void:
	fase = "porca"; _ft = 0.0; aperto = 0.0; verde = 0.58
	agulha = minf(agulha, 0.3); _va = 0.0

func _diz(k: String) -> void:
	if not FALA.has(k): return
	if _t - _ultima_fala < 2.2 and k in ["rapido", "bom", "bom2"]: return
	_ultima_fala = _t
	_fala_txt = FALA[k][0]; _fala_t = 0.0
	Sfx.say("tonhao", FALA[k][1])

func _avisa(t: String, c: Color) -> void: _dica = t; _dica_cor = c; _dica_t = 0.0

func _estoura(txt: String, c: Vector2, fs: int, cor: Color, dur := 0.9, sub := "") -> void:
	_est.append({"txt": txt, "c": c, "fs": fs, "cor": cor, "t": 0.0, "dur": dur, "sub": sub})

func onde_onomato() -> Vector2: return Vector2(-1, -1)

# ------------------------------------------------------------ LÓGICA
func _process(delta: float) -> void:
	var resto := minf(delta, 1.5)
	while resto > 0.0:
		var d := minf(resto, 1.0 / 60.0)
		_passo(d); resto -= d
	queue_redraw()

func _passo(d: float) -> void:
	_t += d; _ft += d; _puxa_t += d; _fala_t += d; _dica_t += d; seq_t += d
	_trem = maxf(0.0, _trem - d * 2.6)
	for g in _fumaca: g["t"] = float(g["t"]) + d; g["p"] = Vector2(g["p"]) + Vector2(g["v"]) * d
	_fumaca = _fumaca.filter(func(g): return float(g["t"]) < float(g["dur"]))
	for g in _faisca:
		g["t"] = float(g["t"]) + d; g["v"] = Vector2(g["v"]) + Vector2(0, 700) * d; g["p"] = Vector2(g["p"]) + Vector2(g["v"]) * d
	_faisca = _faisca.filter(func(g): return float(g["t"]) < 0.45)
	for e in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e): return float(e["t"]) <= float(e["dur"]))
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): _tecla_e = true; seg_e = true
	elif _tecla_e: _tecla_e = false; seg_e = false
	if autoplay: _robo(d)
	var ligado := false
	match fase:
		"porca": ligado = _tick_porca(d)
		"boom":
			if _ft > 1.3: _abre_furos()
		"furos": _tick_furos(d)
		"partida": ligado = _tick_partida(d)
		"fim": ligado = pega and hits >= need
	_treme_motor = move_toward(_treme_motor, 1.0 if ligado else 0.0, d * 5.0)
	_som_laco(_ronco, ligado, -13.0 if fase != "fim" else -7.0, 0.85 + 0.35 * calor + (0.6 * rpm if fase == "partida" else 0.0))
	_som_laco(_chia, fase == "furos" or (fase == "porca" and calor > 0.7), -11.0 if fase == "furos" else -20.0)
	# fumaça conforme esquenta
	if fase == "porca" and calor > 0.3 and randf() < d * 7.0 * calor: _solta_fumaca(_img(Vector2(400, 165)) + Vector2(randf_range(-40, 40), 0), 2 if calor < 0.65 else 0, 1.0 + calor)
	if fase == "fim" and hits < need and randf() < d * 5.0: _solta_fumaca(_img(Vector2(400, 190)), 1, 1.8)

func _tick_porca(d: float) -> bool:
	# o motor tremendo; no carro que não pega, o dono insiste na chave de vez em quando
	var liga := pega
	if not pega:
		_tranco -= d
		if _tranco < 0.0:
			if _tranco > -1.3: liga = true
			else: _tranco = randf_range(2.6, 4.0)
		if _tranco < 0.0 and _tranco + d >= 0.0:
			Sfx.play("motor_partida", -10); _avisa("O dono tá virando a chave! SEGURA!", UiTheme.RED)
	if _ft > 45.0: _acaba(); return false            # ninguém fica preso na mesma porca
	if calor > 0.78 and not _avisou_calor: _avisou_calor = true; _diz("boom")
	if calor < 0.5: _avisou_calor = false
	var n := float(hits)
	verde = 0.56 + (0.0 if hits == 0 else (0.10 + 0.03 * n) * sin(_ft * (0.7 + 0.18 * n)))
	_va += ((2.3 if seg_e else -2.0) + sin(_t * 13.0) * (0.5 + 0.35 * n) * (1.8 if liga and not pega else 1.0)) * d
	_va *= pow(0.12, d)
	agulha += _va * d
	if agulha <= 0.0: agulha = 0.0; _va = maxf(_va, 0.0)
	if agulha >= 1.0:
		agulha = 1.0; _va = minf(_va, 0.0); calor += 0.10 * d      # forçando demais também esquenta
	calor = maxf(0.0, calor - 0.018 * d)
	if calor >= 1.0: _kabum()
	return liga

func _puxa() -> void:
	if done: return
	if fase == "partida":
		rpm += 0.17; _girada = 1.0
		Sfx.play("clique", -8); return
	if fase != "porca": return
	var rapida := _puxa_t < 0.2
	_puxa_t = 0.0
	var b := _porca()
	if rapida:
		calor += 0.09; aperto = maxf(0.0, aperto - 0.06); _bom_puxa = false; seq = 0
		_avisa("CALMA! Uma puxada de cada vez.", UiTheme.RED); _diz("rapido")
		Sfx.play("meme_scratch", -12); return
	var dist := absf(agulha - verde)
	if dist <= _larg() * 0.5:
		var top := dist <= _larg() * 0.16
		aperto += (1.45 if top else 1.0) / PUXADAS
		_bom_puxa = true; _girada = 1.0
		Sfx.play("catraca", -3)
		for i in (9 if top else 5): _faisca.append({"p": b, "v": Vector2(randf_range(-190, 190), randf_range(-260, -60)), "t": randf() * 0.1})
		if top and _est.is_empty(): _estoura("NA MOSCA!", b + Vector2(0, -62), 20, Color("2fb457"), 0.6)
		if aperto >= 1.0: _apertou()
	else:
		_bom_puxa = false; seq = 0
		calor += 0.24 if agulha > verde else 0.15
		aperto = maxf(0.0, aperto - 0.10)
		_trem = maxf(_trem, 0.7)
		Sfx.play("soco_mesa", -8)
		_estoura("PÉIN!" if agulha > verde else "ESCAPOU!", b + Vector2(0, -60), 24, Color("ff5a3c"), 0.7)
		_avisa("Força demais! SOLTA um pouco a esquerda." if agulha > verde else "Tá frouxo! SEGURA mais a esquerda.", UiTheme.RED)
		for i in 3: _solta_fumaca(b + Vector2(randf_range(-20, 20), -10), 0, 1.0)

func _apertou() -> void:
	hits += 1; tries += 1; seq += 1; seq_t = 0.0
	Sfx.play("chave", -2)
	if seq >= 2: Sfx.play("combo", -6)
	_estoura("APERTOU!", _porca(hits - 1) + Vector2(0, -80), 34, Color("2fb457"), 1.0)
	calor = maxf(0.0, calor - 0.25)
	if hits >= need:
		if pega: _comeca_partida()
		else: _acaba()
		return
	_diz("bom" if hits % 2 == 1 else "bom2")
	_nova_porca()

func _kabum() -> void:
	booms += 1; tries += 1; seq = 0
	fase = "boom"; _ft = 0.0; _trem = 2.6; calor = 1.0; _dica_t = 99.0; _fala_t = 99.0
	Sfx.play("motor_explode", 2); Input.vibrate_handheld(120)
	var c := _img(Vector2(400, 215))
	_estoura("KABUM!", c + Vector2(-20, -30), 58, Color("ff5a3c"), 1.3)
	for i in 16: _solta_fumaca(c + Vector2(randf_range(-90, 90), randf_range(-50, 50)), 1 if i % 2 == 0 else 0, randf_range(1.6, 2.6))
	for i in 22: _faisca.append({"p": c, "v": Vector2(randf_range(-520, 520), randf_range(-520, -80)), "t": -randf() * 0.25})

func _abre_furos() -> void:
	if booms >= 3:   # terceira vez: vai do jeito que tá
		_acaba(); return
	fase = "furos"; _ft = 0.0; tapa = 0.0
	_diz("furo")
	_avisa("DOIS FUROS! Segure os DOIS polegares JUNTOS!", UiTheme.RED)

func _tick_furos(d: float) -> void:
	var dois := seg_e and seg_d
	tapa = clampf(tapa + (d / 1.5 if dois else -d * 0.5), 0.0, 1.0)
	for i in 2:
		var tapado: bool = seg_e if i == 0 else seg_d
		if randf() < d * (5.0 if tapado else 26.0): _solta_fumaca(_furo(i), 0, 0.7 if tapado else 1.5, Vector2(-150 if i == 0 else 150, -190))
	if tapa >= 1.0 or _ft > 14.0:
		calor = 0.3; Sfx.play("meme_tada", -8)
		_estoura("REMENDADO!", Vector2(size.x * 0.5, size.y * 0.36), 34, Color("3aa0f0"), 1.0, "COM FITA ISOLANTE")
		_diz("remendo")
		var a := aperto
		_nova_porca(); aperto = a * 0.5
		seg_d = false

func _comeca_partida() -> void:
	fase = "partida"; _ft = 0.0; rpm = 0.0; _no_verde = 0.0; _partidas = 0.0
	_diz("partida")
	_avisa("DÁ NA PARTIDA! Segure a CHAVE e bombeie o ACELERADOR.", UiTheme.YELLOW)

const RV := Vector2(0.52, 0.86)    # faixa boa do giro
func _tick_partida(d: float) -> bool:
	rpm = maxf(0.0, rpm - (0.42 + 0.25 * rpm) * d)
	if _ft > 24.0: _acaba(); return true
	if _dica_t > 4.0 and _no_verde < 0.3: _avisa("Segure a CHAVE (esquerda) e bombeie o ACELERADOR (direita).", UiTheme.YELLOW)
	if not seg_e:
		rpm = maxf(0.0, rpm - 0.9 * d); _no_verde = maxf(0.0, _no_verde - d); return false
	_partidas -= d
	if _partidas <= 0.0 and _no_verde < 0.3: _partidas = 2.2; Sfx.play("motor_partida", -6)
	if rpm > 0.98:
		rpm = 0.25; _no_verde = 0.0; _trem = 1.2
		Sfx.play("meme_boom", -6); _estoura("PÁ!", _img(Vector2(420, 190)), 44, Color("ff9a1f"), 0.8)
		_avisa("Afogou! Bombeia com jeito.", UiTheme.RED)
		for i in 7: _solta_fumaca(_img(Vector2(410, 180)) + Vector2(randf_range(-40, 40), 0), 1, 1.8)
	elif rpm >= RV.x and rpm <= RV.y: _no_verde += d
	else: _no_verde = maxf(0.0, _no_verde - d * 0.5)
	if _no_verde >= 1.8: _acaba()
	return true

func _acaba() -> void:
	if done: return
	done = true; fase = "fim"; _ft = 0.0; _est.clear()
	var bom := hits >= need
	if bom and pega:
		Sfx.play("motor_ronca", 0); _diz("pegou")
		_estoura("PEGOU!", _img(Vector2(420, 222)), 54, Color("2fb457"), 1.9, "VRUM VRUM!")
	elif bom:
		Sfx.play("meme_tada", -6); _diz("bom")
		_estoura("ABRIU!", _img(Vector2(400, 190)), 50, Color("2fb457"), 1.8)
	else:
		Sfx.play("meme_trombone", -6)
		_estoura("NA RAÇA!", _img(Vector2(400, 180)), 44, Color("8a4ce0"), 1.8, "MAS FOI")
	await get_tree().create_timer(2.6).timeout
	if is_inside_tree(): finished.emit({"score": hits, "tries": tries})

func _solta_fumaca(p: Vector2, tipo: int, k: float, v := Vector2.ZERO) -> void:
	if _fumaca.size() > 70: return
	_fumaca.append({"p": p, "v": (v if v != Vector2.ZERO else Vector2(randf_range(-22, 22), randf_range(-80, -40))) * randf_range(0.7, 1.2), "t": 0.0, "dur": randf_range(0.7, 1.4), "k": k, "x": tipo})

func _robo(d: float) -> void:
	_auto_t += d
	match fase:
		"porca":
			seg_e = agulha + _va * 0.25 < verde
			if _auto_t > 0.42 and absf(agulha - verde) < _larg() * 0.45: _auto_t = 0.0; _puxa()
			elif _auto_t > 3.0: _auto_t = 0.0; _puxa()
		"furos": seg_e = true; seg_d = true
		"partida":
			seg_e = true
			if rpm < 0.6 and _auto_t > 0.12: _auto_t = 0.0; _puxa()

# ------------------------------------------------------------ TOQUE (dois polegares: metade esquerda e metade direita)
var _tecla_e := false
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree(): return
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: return      # eco do toque: o Godot manda o "clique" antes do toque
	if e is InputEventScreenTouch:
		_so_toque = true; _toque(e.index, e.position, e.pressed)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not _so_toque:
		_toque(-1, e.position, e.pressed)
	elif e is InputEventKey and not e.echo and e.keycode in [KEY_L, KEY_SPACE, KEY_RIGHT, KEY_E]:
		seg_d = e.pressed
		if e.pressed: _puxa()

func _toque(id: int, p: Vector2, on: bool) -> void:
	if on:
		if p.x < size.x * 0.5: _dedo_e = id; seg_e = true
		else:
			_dedo_d = id; seg_d = true
			_puxa()
	else:   # o dedo pode ter escorregado pro outro lado: vale quem ele era quando encostou
		if id == _dedo_e: _dedo_e = -99; seg_e = false
		if id == _dedo_d: _dedo_d = -99; seg_d = false

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_dedo_e = -99; _dedo_d = -99; seg_e = false; seg_d = false

# ------------------------------------------------------------ DESENHO
func _img(p: Vector2) -> Vector2: return _off + p * _z
func _porca(i := -1) -> Vector2: return _img(PORCAS[(hits if i < 0 else i) % PORCAS.size()])
func _furo(i: int) -> Vector2: return _img(Vector2(318, 300) if i == 0 else Vector2(462, 238))

func _draw() -> void:
	var W := size.x; var H := size.y
	_z = maxf(W / 688.0, H / 384.0) * 1.3
	_off = Vector2(W * 0.60 - 395.0 * _z, H * 0.47 - 235.0 * _z)
	_off.x = clampf(_off.x, W - 688.0 * _z, 0.0); _off.y = clampf(_off.y, H - 384.0 * _z, 0.0)
	var sh := Vector2(randf_range(-6, 6), randf_range(-5, 5)) * minf(_trem, 1.4)
	draw_set_transform(sh)
	var luz := 1.42 + 0.05 * sin(_t * 9.0)
	draw_texture_rect(_bg, Rect2(_off, Vector2(688, 384) * _z), false, Color(luz, luz, luz))
	# o motor trabalhando: quadros do bloco tremendo + sacolejo que cresce com o calor
	if _treme_motor > 0.02 or fase == "furos":
		var fr := 1 + int(_t * (14.0 + 10.0 * calor)) % 8
		var amp := (0.8 + 2.6 * calor + (2.0 * rpm if fase == "partida" else 0.0)) * _treme_motor
		var j := Vector2(sin(_t * 61.0), cos(_t * 47.0)) * amp
		# miolo do motor (sem a borda, pra emenda não aparecer)
		draw_texture_rect_region(_mot, Rect2(_img(Vector2(246, 128)) + j, Vector2(224, 184) * _z), Rect2(fr * 256 + 16, 32, 224, 184), Color(luz, luz, luz))
	if calor > 0.02 and fase != "fim":
		draw_circle(_img(Vector2(392, 215)), 120.0 * _z * 0.55, Color(1.0, 0.25, 0.05, 0.16 * calor * (0.8 + 0.2 * sin(_t * 12.0))))
	# porcas: as apertadas brilham; a da vez tem anel de progresso
	for i in need:
		if fase == "partida" or fase == "fim": break
		if i < hits: _parafuso(_porca(i), 1.0, false)
		elif i == hits and fase == "porca": _parafuso(_porca(i), aperto, true)
	for g in _fumaca:
		if int(g["x"]) != 1: _puff(g)
	_tonhao(H)
	for g in _fumaca:
		if int(g["x"]) == 1: _puff(g)
	if fase == "boom" and _ft < 0.75:
		var c := _img(Vector2(400, 205)); var r := 190.0 * (1.0 + 0.3 * _ft)
		if _boom: draw_texture_rect_region(_boom, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), Rect2(clampi(int(_ft / 0.75 * 9.0), 0, 8) * 128, 0, 128, 128))
		if _ft < 0.08: draw_rect(Rect2(0, 0, W, H), Color(1, 0.95, 0.8, 0.75))
	for g in _faisca:
		if float(g["t"]) >= 0.0: draw_circle(g["p"], 2.6, Color(1.0, 0.85, 0.3, 1.0 - float(g["t"]) / 0.45))
	if fase == "furos":
		for i in 2:
			var fp := _furo(i); var ok: bool = seg_e if i == 0 else seg_d
			draw_arc(fp, 24 + 5 * sin(_t * 10.0), 0, TAU, 28, UiTheme.GREEN if ok else UiTheme.RED, 4.0, true)
			if ok: draw_circle(fp, 15, Color("d9d2c2")); draw_line(fp - Vector2(12, 0), fp + Vector2(12, 0), Color("9a917d"), 3.0)
	draw_set_transform(Vector2.ZERO)
	_painel(W, H)
	if _fala_t < 3.4: MgUi.balao(self, Vector2(minf(_ton_cab.x, W * 0.45), maxf(_ton_cab.y, 118.0)), _fala_txt, 230.0, 15, 0, clampf(_fala_t / 0.16, 0.0, 1.0))
	for e in _est: MgUi.estouro(self, e["c"], e["txt"], e["fs"], e["cor"], e["t"], e["dur"], e["sub"])

func _puff(g: Dictionary) -> void:
	var f: float = float(g["t"]) / float(g["dur"])
	var tx: Texture2D = _fum[int(g["x"])]
	var s := tx.get_size() * float(g["k"]) * (0.6 + 0.9 * f)
	draw_texture_rect(tx, Rect2(Vector2(g["p"]) - s / 2.0, s), false, Color(1, 1, 1, 0.85 * (1.0 - f)))

func _parafuso(c: Vector2, v: float, ativo: bool) -> void:
	var R := 15.0
	var ang := v * TAU * 1.5 + _girada * 0.5
	var h := PackedVector2Array(); var hs := PackedVector2Array()
	for k in 6: h.append(c + Vector2.from_angle(ang + k * TAU / 6.0) * R); hs.append(h[k] + Vector2(0, 4))
	draw_colored_polygon(hs, Color("2a2018"))
	draw_colored_polygon(h, Color("c9ced4") if ativo else Color("7fc98a"))
	h.append(h[0]); draw_polyline(h, Color("2a2018"), 2.5, true)
	draw_circle(c, R * 0.45, Color("7b8288") if ativo else Color("3c8a4a"))
	if ativo:
		draw_arc(c, 27, 0, TAU, 40, Color(0, 0, 0, 0.6), 9.0, true)
		draw_arc(c, 27, -PI / 2, -PI / 2 + TAU * clampf(v, 0.0, 1.0), 40, UiTheme.GREEN, 6.0, true)

var _ton_cab := Vector2(200, 120)
func _tonhao(H: float) -> void:
	var ks := H / 394.0 * 1.38
	var alvo := _porca(mini(hits, need - 1))
	var base := alvo - Vector2(228, 184) * ks
	base.y = maxf(base.y, H - 58.0 - 250.0 * ks)      # nunca descola da bancada
	_ton_x = lerpf(_ton_x, base.x, 0.12) if _ton_x > -900.0 else base.x
	var q := 0; var linha := 0
	if fase == "boom" or fase == "furos":
		linha = 1; q = mini(2 + int(_ft / 0.09), 8) if fase == "boom" else 8
		base.y += 0.0 if fase == "boom" else 3.0 * sin(_t * 18.0)
		if fase == "boom": base.x -= 40.0 * sin(clampf(_ft / 0.5, 0.0, 1.0) * PI * 0.5)
	elif _puxa_t < 0.32: q = [2, 3, 4, 5, 6, 7, 8, 8][clampi(int(_puxa_t / 0.04), 0, 7)]
	else: q = [0, 0, 1, 0, 0, 8, 0, 0][int(_t * 5.0) % 8]
	var x := _ton_x + (base.x - (alvo.x - 228.0 * ks)) + (sin(_t * 50.0) * 1.2 * _treme_motor if fase == "porca" else 0.0)
	if _puxa_t < 0.2 and fase == "porca": base.y += 9.0 * sin(_puxa_t / 0.2 * PI)     # joga o peso na chave
	draw_texture_rect_region(_ton, Rect2(x, base.y, 256 * ks, 256 * ks), Rect2(q * 256, linha * 256, 256, 256))
	_ton_cab = Vector2(x + 165 * ks, base.y + 14 * ks)
var _ton_x := -999.0

func _painel(W: float, H: float) -> void:
	# topo: serviço, porcas e temperatura
	MgUi.faixa(self, 0, 46, W, 0.72)
	_text(title, Vector2(W * 0.5, 19), MgUi.cabe(title, W * 0.5, 18), UiTheme.YELLOW)
	var et := "Porca %d de %d: %s" % [mini(hits + 1, need), need, PORCA_NOME[mini(hits, need - 1) % 3]] if fase in ["porca", "boom", "furos"] else ("PARTIDA" if fase == "partida" else "")
	_text(et, Vector2(W * 0.5, 39), 14, UiTheme.CREAM)
	for i in 3:   # quantos estouros o motor ainda aguenta
		draw_circle(Vector2(26 + i * 24, 24), 9, Color("2a130a")); draw_circle(Vector2(26 + i * 24, 24), 7, Color("5a4a3a") if i < booms else Color("ff9a1f"))
	var tw := 130.0; var tx := W - tw - 16
	_text("TEMPERATURA", Vector2(tx + tw / 2, 18), 13, UiTheme.CREAM if calor < 0.7 else UiTheme.RED.lightened(0.3))
	draw_rect(Rect2(tx - 2, 24, tw + 4, 14), Color("2a130a")); draw_rect(Rect2(tx, 26, tw * clampf(calor, 0, 1), 10), Color("ffcf3a").lerp(Color("ff3a1f"), calor))
	# bancada
	draw_rect(Rect2(0, H - 58, W, 58), Color("2b1a10")); draw_rect(Rect2(0, H - 58, W, 4), Color("7a4c28")); draw_rect(Rect2(0, H - 54, W, 2), Color("150c07"))
	var bw := W * 0.42; var bx := W * 0.5 - bw / 2; var by := H - 34
	if fase == "porca":
		_medidor(bx, by, bw, agulha, verde - _larg() / 2, verde + _larg() / 2, "FIRMEZA")
	elif fase == "partida": _medidor(bx, by, bw, clampf(rpm, 0, 1), RV.x, RV.y, "GIRO DO MOTOR", _no_verde / 1.8)
	elif fase == "furos":
		draw_rect(Rect2(bx - 3, by - 3, bw + 6, 24), Color("120a06")); draw_rect(Rect2(bx, by, bw * tapa, 18), Color("3aa0f0"))
		_text("TAPANDO OS FUROS", Vector2(W * 0.5, by + 14), 14, UiTheme.CREAM)
	if _dica_t < 2.6 and fase != "fim": _text(_dica, Vector2(W * 0.5, H - 68), MgUi.cabe(_dica, W - 250, 17), _dica_cor.lightened(0.25))
	# polegares
	if fase == "fim" or fase == "boom": return
	var pe := Vector2(66, H - 74); var pd := Vector2(W - 66, H - 74)
	var chama_e := fposmod(_t * 1.4, 1.0) if not seg_e else 0.0
	var pronto := fase == "partida" or (fase == "porca" and absf(agulha - verde) <= _larg() * 0.5)
	MgUi.cap(self, pe, 44, Color("2f78a8"), 1.0 if seg_e else 0.0, chama_e)
	MgUi.cap(self, pd, 44, Color("2f8f46") if pronto and fase != "furos" else Color("b03a2a"), clampf(1.0 - _puxa_t * 5.0, 0, 1) if fase != "furos" else float(seg_d), fposmod(_t * 2.4, 1.0) if pronto or (fase == "furos" and not seg_d) else 0.0)
	var re: String = {"porca": "SEGURA", "furos": "TAPA", "partida": "CHAVE"}[fase]
	var rd: String = {"porca": "PUXA", "furos": "TAPA", "partida": "ACELERA"}[fase]
	for q in [[pe, re], [pd, rd]]: MgUi._letra(self, UiTheme.title_font() if UiTheme.title_font() != null else _font, q[1], Vector2(q[0]) - Vector2((UiTheme.title_font() if UiTheme.title_font() != null else _font).get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x / 2.0, -6), 17, Color.WHITE, 1.0)
	Pc.tecla(self, pe - Vector2(0, 58), "A"); Pc.tecla(self, pd - Vector2(0, 58), "L")
	_girada = move_toward(_girada, 0.0, 0.08)

func _medidor(x: float, y: float, w: float, v: float, a: float, b: float, nome: String, enche := -1.0) -> void:
	draw_rect(Rect2(x - 4, y - 4, w + 8, 26), Color("120a06"))
	draw_rect(Rect2(x, y, w, 18), Color("5a3a26"))
	draw_rect(Rect2(x + w * b, y, w * (1.0 - b), 18), Color("a8322a"))
	var bom := v >= a and v <= b
	draw_rect(Rect2(x + w * a, y, w * (b - a), 18), Color("4fce62") if bom else Color("2f8f46"))
	draw_rect(Rect2(x + w * (a + b) / 2 - w * (b - a) * 0.16, y, w * (b - a) * 0.32, 18), Color(1, 1, 1, 0.22))
	if enche >= 0.0: draw_rect(Rect2(x, y + 19, w * clampf(enche, 0, 1), 4), UiTheme.YELLOW)
	var nx := x + w * v
	draw_colored_polygon(PackedVector2Array([Vector2(nx, y + 2), Vector2(nx - 9, y - 13), Vector2(nx + 9, y - 13)]), Color("2a130a"))
	draw_colored_polygon(PackedVector2Array([Vector2(nx, y - 1), Vector2(nx - 6, y - 11), Vector2(nx + 6, y - 11)]), Color("fff8e6"))
	draw_rect(Rect2(nx - 2, y - 2, 4, 22), Color("fff8e6"))
	_text(nome, Vector2(x + w * 0.5, y + 14), 13, Color(1, 1, 1, 0.9))

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
