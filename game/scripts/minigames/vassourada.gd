extends Control
## VASSOURADA (23/12/2026, 2ª versão): ação no salão do bar, com os bonecos do jogo.
## ARRASTE o dedo pra correr com o Osvaldo. Chegou perto, ele dá a vassourada sozinho e o Naldo voa
## pro lado contrário: o jogo é se posicionar pra mandar ele PORTA AFORA. Quanto mais embalado, mais longe ele voa.
## Uma novidade por rodada: 1ª salão vazio; 2ª ele volta e tem mesa no caminho; 3ª o Fiado passa correndo.
## No microfone ele canta; se terminar a música, o jogador perde.

signal finished(result: Dictionary)

const RODADAS := 3
const MUSICA := 14.0      # segundos cantando até acabar a música
const ALC := 50.0         # alcance da vassoura
const V_OSV := 235.0
# salão (coordenadas da imagem 688x384, sempre no pé do boneco)
const CHAO := Rect2(34, 152, 620, 184)
const PORTA := Vector2(565, 152)
const PORTA_M := 50.0     # meia largura do vão (a porta fica na parede de cima)
const PALCO := Vector2(66, 306)
const MESAS := [Vector2(270, 225), Vector2(425, 280)]
const PLATEIA := [["firmino", Vector2(178, 138)], ["genivaldo", Vector2(242, 138)], ["gumercindo", Vector2(306, 138)], ["zemaria", Vector2(462, 138)]]
const R_MESA := 34.0
const ESC := 1.5

var autoplay := false
var rodada := 0
var cantou := 0.0
var quebradas := 0
var golpes := 0
var os := Vector2(300, 260)
var os_v := Vector2.ZERO
var os_lado := 1
var os_tonto := 0.0
var na := PALCO
var na_v := Vector2.ZERO
var na_lado := 0
var na_voa := false
var na_tonto := 0.0
var na_giro := 0.0
var na_cai := 0.0         # voltando pela janela (altura)
var _alvo := Vector2.ZERO
var _cd := 0.0
var _golpe := 9.0
var _mira := Vector2.RIGHT
var _mesas := []          # {p, inteira}
var _dog := {}
var _dog_t := 3.0
var _cacos := []
var _t := 0.0
var _trem := 0.0
var _para := 0.0          # congela um instante na pancada
var _espera := 1.6
var _dedo := -1
var _d0 := Vector2.ZERO
var _a0 := Vector2.ZERO
var _so_toque := false
var _txt := []
var _msg := ""
var _msg_c := UiTheme.CREAM
var _msg_t := 0.0
var _fala := ""
var _fala_t := 0.0
var _fala_q := "naldo"
var _ja := {}
var _fim := false
var _k := 1.0
var _off := Vector2.ZERO
var _font: Font
var _letra: Font
var _tex := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_letra = load("res://assets/fonts/LilitaOne-Regular.ttf")
	var arq := {"bg": "ui/minigames/vassourada_bg", "osvaldo": "chars/osvaldo", "naldo": "chars/naldo", "vassoura": "props/cena/vassoura", "mesa": "props/mesa_plastico", "caco": "props/cena/fx_garrafa_quebrada", "dog": "ui/minigames/fiado_sheet"}
	for x in PLATEIA: arq[x[0]] = "chars/" + x[0]
	for x in arq: _tex[x] = load("res://assets/%s.png" % arq[x])
	_alvo = os
	Sfx.music("brega")
	_aviso("ARRASTE pra correr. Jogue o Naldo pela PORTA!", UiTheme.YELLOW, 4.0)

func _aviso(s: String, c: Color, d := 1.4) -> void: _msg = s; _msg_c = c; _msg_t = d
func _diz(quem: String, k: String, s: String, d: float) -> void:
	Sfx.say(quem, k); _fala = s; _fala_t = d; _fala_q = quem
func _uma(k: String, s: String, d: float) -> void:
	if not _ja.has(k): _ja[k] = true; _diz("naldo", k, s, d)
func _pop(s: String, p: Vector2, c: Color) -> void: _txt.append({"s": s, "p": p, "t": 0.0, "c": c})

func _process(delta: float) -> void:
	var resto := minf(delta, 1.5)
	while resto > 0.0:
		var d := minf(resto, 1.0 / 60.0)
		_passo(d); resto -= d
	queue_redraw()

func _passo(d: float) -> void:
	_t += d; _msg_t -= d; _fala_t -= d; _golpe += d; _cd -= d
	_trem = maxf(0.0, _trem - d * 3.2)
	for x in _txt: x["t"] = float(x["t"]) + d
	_txt = _txt.filter(func(x): return float(x["t"]) < 0.8)
	if _fim: return
	if _para > 0.0: _para -= d; return
	if autoplay: _robo()
	_anda_osvaldo(d)
	_cachorro(d)
	if _espera > 0.0:
		_espera -= d
		na_cai = maxf(0.0, na_cai - d * 520.0)
		return
	_anda_naldo(d)
	if _cd <= 0.0 and os_tonto <= 0.0 and na_cai <= 0.0 and os.distance_to(na) < ALC: _bate()

func _anda_osvaldo(d: float) -> void:
	var tec := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if tec != Vector2.ZERO: _alvo = os + tec * 60.0
	if os_tonto > 0.0: os_tonto -= d; os_v = Vector2.ZERO; _alvo = os; _d0 = _dx; _a0 = os; return
	var ant := os
	os = os.move_toward(_alvo, V_OSV * d)
	os = _prende(os)
	for m in _mesas:
		var dm: Vector2 = os - m["p"]
		if dm.length() < R_MESA + 8.0: os = m["p"] + (dm if dm != Vector2.ZERO else Vector2.DOWN).normalized() * (R_MESA + 8.0)
	os_v = os_v.lerp((os - ant) / d, 0.25)
	if os_v.length() > 20.0: os_lado = _lado(os_v)
func _prende(p: Vector2) -> Vector2:
	return p.clamp(CHAO.position, CHAO.end)
func _lado(v: Vector2) -> int:   # linha do sprite: 0 frente, 1 direita, 2 costas, 3 esquerda
	if absf(v.x) > absf(v.y): return 1 if v.x > 0.0 else 3
	return 0 if v.y > 0.0 else 2

func _anda_naldo(d: float) -> void:
	if na_voa:
		na += na_v * d
		na_giro += na_v.length() * 0.045 * d * signf(na_v.x if na_v.x != 0.0 else 1.0)
		na_v *= pow(0.2, d)
		# porta: passou, tá na rua
		if na.y < CHAO.position.y + 6.0 and absf(na.x - PORTA.x) < PORTA_M and na_v.y < 0.0: _saiu(); return
		for m in _mesas:
			var dm: Vector2 = na - m["p"]
			if dm.length() < R_MESA + 6.0:
				var n := dm.normalized() if dm != Vector2.ZERO else Vector2.LEFT
				na = m["p"] + n * (R_MESA + 7.0); na_v = na_v.bounce(n) * 0.7; _trem = 0.6
				if m["inteira"]:
					m["inteira"] = false; quebradas += 1
					Sfx.play("garrafa", 0); _pop("CRASH!", m["p"], UiTheme.RED)
					_cacos.append(m["p"] + Vector2(randf_range(-30, 30), 26))
				else: Sfx.play("meme_boing", -8)
		if na.x < CHAO.position.x or na.x > CHAO.end.x: na_v.x *= -0.65; Sfx.play("meme_boing", -8); _trem = 0.4
		if na.y < CHAO.position.y or na.y > CHAO.end.y: na_v.y *= -0.65; Sfx.play("meme_boing", -8); _trem = 0.4
		na = _prende(na)
		if na_v.length() < 55.0: na_voa = false; na_giro = 0.0; na_tonto = 0.7
		return
	if na_tonto > 0.0: na_tonto -= d; return
	if na.distance_to(PALCO) < 8.0:
		na_lado = 0
		cantou += d * (0.75 if rodada == 0 else 1.0) * (1.0 + 0.3 * float(GS.f("mg_handicap", 0.0)))
		if cantou > 0.6: _uma("escondido", "Essa aqui é pra quem ama escondido! E bebe fiado!", 4.6)
		if cantou >= MUSICA: _acaba(false)
		return
	# volta pro microfone, desviando um pouco do Osvaldo e das mesas
	var dir := (PALCO - na).normalized()
	for m in _mesas:
		var dm2: Vector2 = na - m["p"]
		if dm2.length() < R_MESA + 26.0: dir += dm2.normalized().rotated(0.6) * 1.1
	var fora := na - os
	if fora.length() < 95.0: dir += fora.normalized() * 0.55
	na = _prende(na + dir.normalized() * [62.0, 78.0, 92.0][mini(rodada, 2)] * d)
	na_lado = _lado(dir)

func _bate() -> void:
	_golpe = 0.0; _cd = 0.5; golpes += 1
	_mira = (na - os).normalized() if na != os else Vector2.RIGHT
	os_lado = _lado(_mira)
	var emb := clampf(os_v.length() / V_OSV, 0.0, 1.0)
	na_v = _mira * (330.0 + 330.0 * emb)
	na_voa = true; na_tonto = 0.0
	_para = 0.05 + 0.05 * emb; _trem = 0.5 + 0.7 * emb
	Sfx.play("meme_bonk", -1)
	if emb > 0.8: Sfx.play("combo", -8)
	_pop("NO CAPRICHO!" if emb > 0.8 else ["VAPT!", "TOMA!", "PLAFT!"][randi() % 3], na, UiTheme.YELLOW)
	if golpes == 2: _uma("coracao", "Ai, ai, ai... coração!", 3.0)

func _saiu() -> void:
	rodada += 1; na_voa = false; na_giro = 0.0
	Sfx.play("tombo", 0); _trem = 1.2
	_pop("PRA RUA!", PORTA + Vector2(0, 90), Color("ff6e32"))
	if rodada >= RODADAS: _acaba(true); return
	Sfx.play("vitoria", -9)
	na = PALCO; na_cai = 420.0; _espera = 1.5; na_lado = 0
	if rodada == 1:
		_mesas = []
		for m in MESAS:
			_mesas.append({"p": m, "inteira": true})
			if os.distance_to(m) < R_MESA + 10.0: os = _prende(m + Vector2(0, R_MESA + 12.0)); _alvo = os; _d0 = _dx; _a0 = os
		_aviso("VOLTOU PELA JANELA! Cuidado com as mesas.", UiTheme.YELLOW, 2.6)
		_uma("disco", "Não tô sofrendo, não. Tô investindo no próximo disco.", 3.2)
	else: _aviso("VOLTOU DE NOVO! E o Fiado tá solto.", UiTheme.YELLOW, 2.6)

func _cachorro(d: float) -> void:
	if rodada < 2: return
	if _dog.is_empty():
		_dog_t -= d
		if _dog_t <= 0.0:
			var s := 1 if randf() < 0.5 else -1
			_dog = {"p": Vector2(20.0 if s > 0 else 668.0, randf_range(190, 320)), "s": s, "av": 0.8}
			Sfx.play("latido", -3)
		return
	if float(_dog["av"]) > 0.0: _dog["av"] = float(_dog["av"]) - d; return
	_dog["p"] = (_dog["p"] as Vector2) + Vector2(250.0 * int(_dog["s"]) * d, 0)
	if os_tonto <= 0.0 and not _dog.has("ja") and os.distance_to(_dog["p"]) < 26.0:
		_dog["ja"] = true; os_tonto = 0.9; Sfx.play("tombo", -3); _pop("TROPEÇOU!", os, UiTheme.RED)
	var x: float = (_dog["p"] as Vector2).x
	if x < -40.0 or x > 728.0: _dog = {}; _dog_t = randf_range(2.6, 4.2)

func _robo() -> void:
	var pd := (PORTA + Vector2(0, -10) - na).normalized()
	var atras := na - pd * 44.0
	var rel := os - na
	if na_voa: _alvo = _prende(na - pd * 70.0)
	elif rel.normalized().dot(-pd) > 0.93: _alvo = na
	else:   # dá a volta sem encostar
		var lado := signf(rel.cross(pd)) if rel.cross(pd) != 0.0 else 1.0
		_alvo = na - pd * 85.0 if rel.dot(-pd) > 20.0 else na + pd.orthogonal() * 80.0 * lado
	_alvo = _prende(_alvo)

func _acaba(ganhou: bool) -> void:
	_fim = true; _fala_t = 0.0
	_aviso("EXPULSO COM SUCESSO!" if ganhou else "ELE CANTOU ATÉ O FIM...", UiTheme.GREEN if ganhou else UiTheme.RED, 9.0)
	Sfx.play("vitoria" if ganhou else "meme_trombone", -4)
	if not ganhou: _diz("osvaldo", "v19_04", "Anotei. Tua conta tá ficando mais comprida que a novela das oito.", 5.0)
	await get_tree().create_timer(2.2 if ganhou else 4.8).timeout
	finished.emit({"score": rodada, "quebradas": quebradas, "golpes": golpes, "win": ganhou})

var _dx := Vector2.ZERO
func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch or e is InputEventScreenDrag: _so_toque = true
	elif _so_toque: return   # o toque também chega como mouse: vale um só
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		var id: int = e.index if e is InputEventScreenTouch else 0
		if e.pressed and _dedo < 0: _dedo = id; _dx = e.position; _d0 = _dx; _a0 = os
		elif not e.pressed and id == _dedo: _dedo = -1; _alvo = os
		accept_event()
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		var id2: int = e.index if e is InputEventScreenDrag else 0
		if id2 != _dedo: return
		_dx = e.position
		_alvo = _a0 + (_dx - _d0) / _k * 1.7
		# dedo que passou do limite não acumula: voltar responde na hora
		var pr := _prende(_alvo)
		if pr != _alvo: _d0 = _dx - (pr - _a0) * _k / 1.7; _alvo = pr
		accept_event()

# ------------------------------------------------------------------ DESENHO
func _pt(p: Vector2) -> Vector2: return _off + p * _k

func _boneco(q: String, p: Vector2, lado: int, anda: bool, giro := 0.0, alt := 0.0) -> void:
	var c := _pt(p); var s := 64.0 * ESC * _k
	draw_set_transform(c, 0, Vector2(1.0, 0.4)); draw_circle(Vector2.ZERO, 17.0 * ESC * _k * (0.6 if alt > 40.0 else 1.0), Color(0, 0, 0, 0.28))
	var col := 1 + int(_t * 11.0) % 4 if anda else 0
	draw_set_transform(c + Vector2(0, -s * 0.48 - alt * _k), giro, Vector2.ONE)
	draw_texture_rect_region(_tex[q], Rect2(-s / 2, -s / 2, s, s), Rect2(col * 64, lado * 64, 64, 64))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _estrelas(p: Vector2) -> void:
	for i in 3:
		var a := _t * 6.0 + i * TAU / 3.0
		draw_circle(_pt(p) + Vector2(cos(a) * 20, sin(a) * 7 - 60 * ESC) * _k, 3.5 * _k, UiTheme.YELLOW)

func _vassoura() -> void:
	var a: float
	if _golpe < 0.2: a = _mira.angle() + lerpf(-1.5, 1.1, _golpe / 0.2)
	else: a = [-0.8, -0.95, -0.95, -2.2][os_lado] + (sin(_t * 14.0) * 0.12 if os_v.length() > 20.0 else 0.0)
	var mao := _pt(os) + Vector2([17, 10, 14, -10][os_lado], -26) * ESC * _k
	var s := Vector2(43, 44) * 1.35 * _k
	if _golpe < 0.2:
		draw_arc(mao, 50.0 * _k, _mira.angle() - 1.4, a, 18, Color(1, 1, 1, 0.55), 9.0 * _k, true)
	draw_set_transform(mao + Vector2.from_angle(a) * 28.0 * _k, a - PI * 0.75, Vector2.ONE)
	draw_texture_rect(_tex["vassoura"], Rect2(-s / 2, s), false)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func _nota(p: Vector2, a: float) -> void:
	var c := Color(UiTheme.YELLOW, a)
	draw_circle(p, 4.0 * _k, c); draw_line(p + Vector2(3.4, 0) * _k, p + Vector2(3.4, -13) * _k, c, 2.0 * _k); draw_line(p + Vector2(3.4, -13) * _k, p + Vector2(9, -9) * _k, c, 2.5 * _k)

func _draw() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0)
	_off = Vector2((W - 688.0 * _k) / 2.0, (H - 384.0 * _k) * 0.5)
	_off += Vector2(sin(_t * 71.0), cos(_t * 83.0)) * 6.0 * _trem
	draw_texture_rect(_tex["bg"], Rect2(_off, Vector2(688, 384) * _k), false)
	# setas pra porta
	for i in 3:
		var a := 0.45 + 0.55 * maxf(0.0, sin(_t * 6.0 - i * 0.9))
		var q := _pt(PORTA + Vector2(0, 88 - i * 24)); var z := 11.0 * _k
		draw_polyline(PackedVector2Array([q + Vector2(-z, z * 0.6), q + Vector2(0, -z * 0.5), q + Vector2(z, z * 0.6)]), Color(UiTheme.GREEN, a), 5.0 * _k, true)
	for c in _cacos: draw_texture_rect(_tex["caco"], Rect2(_pt(c) - Vector2(22, 10) * _k, Vector2(44, 20) * _k), false)
	if not _dog.is_empty() and float(_dog["av"]) > 0.0:
		var ax: float = 46.0 if int(_dog["s"]) > 0 else W - 46.0
		if fmod(_t, 0.3) < 0.2: _t_c("FIADO!", Vector2(ax, _pt(_dog["p"]).y), 17, UiTheme.RED)
	# fregueses encostados no balcão: pulam a cada pancada
	for i in PLATEIA.size():
		var pul := absf(sin(_golpe * 13.0 + i)) * 14.0 * maxf(0.0, 0.8 - _golpe)
		var pp: Vector2 = PLATEIA[i][1]
		var ld := 0 if _golpe < 0.8 else _lado(na - pp)
		_boneco(PLATEIA[i][0], pp, ld if ld != 2 else 0, false, 0.0, pul)
	# quem está mais embaixo aparece na frente
	var L := [[na.y, "na"], [os.y, "os"]]
	for m in _mesas: L.append([(m["p"] as Vector2).y + 12.0, m])
	if not _dog.is_empty(): L.append([(_dog["p"] as Vector2).y, "dog"])
	L.sort_custom(func(a, b): return a[0] < b[0])
	for it in L:
		if it[1] is Dictionary:
			var c2 := _pt(it[1]["p"]); var ms := Vector2(75, 72) * 1.2 * _k
			draw_texture_rect(_tex["mesa"], Rect2(c2 - Vector2(ms.x / 2, ms.y * 0.62), ms), false, Color.WHITE if it[1]["inteira"] else Color(0.72, 0.66, 0.6))
		elif it[1] == "na":
			if not (_fim and rodada >= RODADAS):
				var no_mic := na.distance_to(PALCO) < 8.0 and not na_voa
				_boneco("naldo", na, na_lado, not na_voa and na_tonto <= 0.0 and not no_mic and _espera <= 0.0, na_giro + (sin(_t * 7.0) * 0.09 if no_mic else 0.0), na_cai)
				if na_tonto > 0.0: _estrelas(na)
				if no_mic and _espera <= 0.0 and not _fim:
					for i in 3:
						var u := fmod(_t * 0.7 + i / 3.0, 1.0)
						_nota(_pt(na + Vector2(30 + 14 * sin(u * 7.0 + i), -62 - 46 * u)), 1.0 - u)
		elif it[1] == "os":
			if _golpe >= 0.2 and os_lado == 2: _vassoura()
			_boneco("osvaldo", os, os_lado, os_v.length() > 20.0 and os_tonto <= 0.0, 1.4 if os_tonto > 0.25 else 0.0)
			if os_tonto > 0.0: _estrelas(os)
			elif _golpe < 0.2 or os_lado != 2: _vassoura()
		else:
			var dp := _pt(_dog["p"]); var ds := 96.0 * 1.25 * _k
			draw_set_transform(dp, 0, Vector2(float(_dog["s"]), 1.0))
			draw_texture_rect_region(_tex["dog"], Rect2(-ds / 2, -ds * 0.66, ds, ds), Rect2((int(_t * 14.0) % 6) * 96, 96, 96, 96))
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for x in _txt:
		var tt := float(x["t"])
		var s := (1.0 + 0.5 * exp(-tt * 9.0) * cos(tt * 26.0)) * minf(1.0, 0.35 + tt * 7.0)
		var fs := maxi(8, int(34 * s))
		var w := _letra.get_string_size(x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var q2 := _pt(x["p"]) + Vector2(0, -96.0 * _k - 14.0 * tt)
		q2.x = clampf(q2.x, w / 2 + 10, W - w / 2 - 10)
		draw_set_transform(q2, -0.1, Vector2.ONE)
		draw_string_outline(_letra, Vector2(-w / 2, 0), x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 11, Color(0.14, 0.07, 0.04))
		draw_string(_letra, Vector2(-w / 2, 0), x["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, x["c"])
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if _fala_t > 0.0:
		var fp := _pt((na if _fala_q == "naldo" else os) + Vector2(0, -60 * ESC))
		fp.y = maxf(fp.y, 100.0)   # nunca atrás da barra de cima
		MgUi.balao(self, fp, _fala, 210.0, 14)
	# HUD
	MgUi.faixa(self, 0, 34, W, 0.7)
	draw_string(_font, Vector2(12, 23), "EXPULSÕES", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiTheme.CREAM)
	for i in RODADAS:
		draw_circle(Vector2(108 + i * 24, 17), 9, UiTheme.GREEN if i < rodada else Color("3a302a")); draw_arc(Vector2(108 + i * 24, 17), 9, 0, TAU, 24, UiTheme.CREAM, 1.5, true)
	var bw := W * 0.3
	draw_string(_font, Vector2(W - bw - 92, 23), "A MÚSICA", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiTheme.CREAM)
	draw_rect(Rect2(W - bw - 12, 11, bw, 12), Color("3a302a"))
	draw_rect(Rect2(W - bw - 12, 11, bw * clampf(cantou / MUSICA, 0, 1), 12), UiTheme.RED if cantou > MUSICA * 0.65 else UiTheme.YELLOW)
	draw_rect(Rect2(W - bw - 12, 11, bw, 12), UiTheme.CREAM, false, 1.0)
	if _msg_t > 0.0 and _msg != "": _t_c(_msg, Vector2(W / 2, H - 18), MgUi.cabe(_msg, W - 40, 21), _msg_c)
	# mostra o gesto até o primeiro golpe
	if golpes == 0 and _dedo < 0:
		var g := _pt(os) + Vector2(sin(_t * 3.0) * 34.0, 22.0) * _k
		MgUi.cap(self, g, 15, Color("2f78a8"), 0.0, fposmod(_t * 1.2, 1.0), "hand")

func _t_c(s: String, c: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 7, Color(0, 0, 0, 0.92))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
