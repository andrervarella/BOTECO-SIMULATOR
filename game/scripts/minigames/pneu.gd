extends "res://scripts/minigames/base_mg.gd"
## PNEU NA LADEIRA (25/12/2026): o segundo conserto do Tonhão. Polegar esquerdo bombeia o macaco, o direito gira a chave em cruz em CÍRCULOS.
## Um passo por vez: levantar, soltar 4 parafusos, tirar a roda, pôr o estepe careca, apertar. O macaco vaza: tem que bombear no meio.
## O parafuso que cai desce a ladeira: toque nele antes que suma. Roda mal apertada desce sozinha pra casa da Dona Cotinha.

const F_OI := ["Pneu furado na ladeira? Fica tranquilo. Eu só derrubei dois carros este ano.", "pn_oi"]
const F_GIRA := ["Gira, gira, gira! Parafuso enferrujado é igual cliente: só vai no grito!", "pn_gira"]
const F_MACACO := ["O macaco tá descendo! O macaco tá descendo!", "pn_macaco"]
const F_ESTEPE := ["Esse estepe já foi do meu pai. E já era careca na época.", "pn_estepe"]
const F_APERTA := ["Aperta bem! Da última vez a roda chegou antes do dono.", "pn_aperta"]
const F_OK := ["Prontinho! Se balançar, é que o carro tá feliz.", "pn_ok"]
const F_RODA := ["A roda! Segura a roda! Ela tá indo pra casa da Dona Cotinha!", "pn_roda"]
const K := 1.62                 # tamanho do carro na tela
const HUB := Vector2(287.5, 208)
const VOLTAS := 1.9
const TEMPO := 62.0

var fase := "abre"             # abre | sobe | solta | tira | poe | aperta | fim
var alto := 0.0                # 0..1 altura do macaco
var ang := 0.0                 # giro da chave
var _soma := 0.0
var feito := 0.0               # voltas dadas neste parafuso
var i_p := 0
var porcas := 4                # quantas ainda temos pra apertar
var apertadas := 0
var fuga := {}                 # parafuso rolando ladeira abaixo {x, t, pego}
var quedas := 0
var resta := TEMPO
var roda := Vector2.ZERO       # deslocamento da roda na mão
var _pega_roda := -99
var _gira := -99
var _bomba := -99
var _ga := 0.0
var _sai := 0.0                # roda furada saindo de cena
var nota := 0
var _fim_x := 0.0
var _avisou := false
var _bomb_v := 0.0
var _som := 0.0

func _abre() -> void:
	_pega("pneu", ["rua", "carro", "furado", "estepe", "cruz", "macaco"])
	_bgv = Vivo.fundo(self, _tex["rua"], "rua")
	_diz("tonhao", F_OI[0], F_OI[1])

func _roda_c() -> Vector2: return Vector2(size.x * 0.56, size.y * 0.66 - alto * 26.0)
func _porca_c(i: int) -> Vector2: return _roda_c() + Vector2.from_angle(-PI * 0.75 + i * PI * 0.5) * 17.0
func _bomba_c() -> Vector2: return Vector2(76, size.y - 84)
func _firme() -> bool: return alto > 0.25

func _passo(d: float) -> void:
	_som = maxf(0.0, _som - d); _bomb_v = move_toward(_bomb_v, 0.0, d * 6.0)
	if autoplay: _auto(d)
	if fase == "fim":
		_fim_x += d * (60.0 + t * 190.0) if nota < 2 else 0.0
		if t > 2.4 and _calado(): _acaba({"win": nota >= 2, "score": nota, "porcas": apertadas, "quedas": quedas})
		return
	if fase == "abre":
		if t > 0.8 and (_calado() or alto > 0.1): fase = "sobe"; t = 0.0
		return
	resta -= d
	if resta <= 0.0: _fim(); return
	if fase == "sobe":
		if alto >= 1.0: fase = "solta"; t = 0.0; _diz("tonhao", F_GIRA[0], F_GIRA[1])
		return
	# o macaco velho vaza devagar
	alto = maxf(0.0, alto - d * (0.055 + 0.015 * clampf(_hand(), -0.5, 1.0)))
	if alto < 0.42 and not _avisou: _avisou = true; _diz("tonhao", F_MACACO[0], F_MACACO[1], false)
	if alto > 0.7: _avisou = false
	if alto <= 0.0: _desaba()
	if not fuga.is_empty():
		fuga["t"] = float(fuga["t"]) + d; fuga["x"] = float(fuga["x"]) + d * (95.0 + 60.0 * float(fuga["t"]))
		if fuga.get("pego", false) or float(fuga["x"]) > size.x + 20.0:
			if not fuga.get("pego", false): porcas -= 1; _estoura("LÁ SE FOI UM!", Vector2(size.x * 0.72, size.y * 0.42), 28, Color("ff5a3c"), 1.2); Sfx.play("meme_trombone", -8)
			fuga = {}
	if fase == "tira" and _sai > 0.0:
		_sai += d
		if _sai > 0.7: fase = "poe"; t = 0.0; roda = Vector2(-250, 30); _diz("tonhao", F_ESTEPE[0], F_ESTEPE[1])

func _desaba() -> void:
	quedas += 1; alto = 0.3; feito = 0.0; _soma = 0.0; resta -= 5.0; Input.vibrate_handheld(150); Sfx.play("caixa_quebra", 0); Sfx.play("meme_bonk", -4)
	_est.clear(); _estoura("CRÉC!", Vector2(size.x * 0.30, size.y * 0.40), 36, Color("ff5a3c"), 1.2)

func _gira_por(da: float) -> void:
	if not fase in ["solta", "aperta"] or not _firme(): return
	var a := clampf(absf(da), 0.0, 0.6); ang += da; _soma += clampf(da, -0.6, 0.6); feito = absf(_soma) / TAU      # tem que dar a volta: sacudir vai e volta
	if _som <= 0.0 and a > 0.03: _som = 0.13; Sfx.play("catraca", -8)
	if feito < VOLTAS: return
	feito = 0.0; _soma = 0.0; Input.vibrate_handheld(25); Sfx.play("combo", -8)
	if fase == "solta":
		i_p += 1
		if i_p == 2: fuga = {"x": _roda_c().x + 30.0, "t": 0.0}      # o segundo parafuso escapa
		if i_p >= 4: fase = "tira"; t = 0.0; roda = Vector2.ZERO; _sai = 0.0
	else:
		apertadas += 1
		if apertadas >= porcas: _fim()

func _fim() -> void:
	nota = 0 if apertadas < 3 else (3 if apertadas == 4 and quedas == 0 else 2)
	fase = "fim"; t = 0.0; fuga = {}; _fim_x = 0.0; _est.clear()
	if nota >= 2: _diz("tonhao", F_OK[0], F_OK[1]); Sfx.play("vitoria", -6); _estoura("RODA NO LUGAR!", Vector2(size.x * 0.68, size.y * 0.27), 32, Color("2fb457"), 2.0)
	else: _diz("tonhao", F_RODA[0], F_RODA[1]); Sfx.play("meme_trombone", -4); _estoura("LÁ VAI A RODA!", Vector2(size.x * 0.68, size.y * 0.27), 32, Color("ff5a3c"), 2.0)

func _auto(d: float) -> void:
	if fase == "abre" or fase == "sobe" or alto < 0.55: _bombeia(d * 1.2)
	elif fase in ["solta", "aperta"]: _gira_por(d * 9.0)
	elif fase == "tira" and _sai <= 0.0: roda = Vector2(-140, 0); _solta_roda()
	elif fase == "poe": roda = roda.move_toward(Vector2.ZERO, d * 300.0); _encaixa()
	if not fuga.is_empty() and float(fuga["t"]) > 0.6: fuga["pego"] = true

func _bombeia(q: float) -> void:
	if fase == "abre": fase = "sobe"; t = 0.0
	alto = minf(1.0, alto + q); _bomb_v = 1.0
	if _som <= 0.0: _som = 0.18; Sfx.play("desliza", -12)

func _solta_roda() -> void:
	if fase == "tira" and _sai <= 0.0 and roda.length() > 80.0: _sai = 0.01; Sfx.play("meme_bonk", -8)
func _encaixa() -> void:
	if fase == "poe" and roda.length() < 26.0: roda = Vector2.ZERO; fase = "aperta"; t = 0.0; feito = 0.0; _soma = 0.0; _pega_roda = -99; Sfx.play("caixa_quebra", -10); _diz("tonhao", F_APERTA[0], F_APERTA[1])

func _aperta(id: int, p: Vector2) -> void:
	if fase == "fim": return
	if not fuga.is_empty() and p.distance_to(_fuga_p()) < 58.0:
		fuga["pego"] = true; Sfx.play("moedas", -6); _estoura("PEGOU!", Vector2(size.x * 0.72, size.y * 0.42), 26, Color("2fb457"), 0.8); return
	if fase in ["tira", "poe"] and _sai <= 0.0 and _pega_roda == -99 and p.distance_to(_roda_c() + roda) < 104.0: _pega_roda = id      # a roda ganha do macaco quando está por cima dele
	elif p.x < size.x * 0.30: _bomba = id
	elif fase in ["tira", "poe"] and _sai <= 0.0: _pega_roda = id
	elif fase in ["solta", "aperta"]: _gira = id; _ga = (p - _roda_c()).angle()
func _arrasta(id: int, p: Vector2) -> void:
	var a: Vector2 = _dedos[id]
	if id == _bomba: _bombeia(absf(p.y - a.y) / 620.0)
	elif id == _pega_roda: roda += p - a; _solta_roda(); _encaixa()
	elif id == _gira:
		var c := _roda_c()
		if p.distance_to(c) > 16.0: var g := (p - c).angle(); _gira_por(wrapf(g - _ga, -PI, PI)); _ga = g
func _solta(id: int, _p: Vector2) -> void:
	if id == _bomba: _bomba = -99
	if id == _gira: _gira = -99
	if id == _pega_roda: _pega_roda = -99
func _tecla(k: int, on: bool) -> void:
	if not on or fase == "fim": return
	if k in [KEY_W, KEY_S, KEY_UP, KEY_DOWN]: _bombeia(0.09)
	elif k in [KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D]:
		_gira_por(0.6)
		if fase == "tira": roda = Vector2(-120, 0); _solta_roda()
		elif fase == "poe": roda = Vector2.ZERO; _encaixa()
	elif k == KEY_SPACE and not fuga.is_empty(): fuga["pego"] = true

func _fuga_p() -> Vector2:
	var x := float(fuga["x"]); return Vector2(x, size.y * 0.83 + (x - size.x * 0.56) * 0.09 - absf(sin(float(fuga["t"]) * 9.0)) * 16.0)

func _sprite(n: String, c: Vector2, k: float, rot := 0.0, mod := Color.WHITE) -> void:
	var s := (_tex[n] as Texture2D).get_size() * k
	draw_set_transform(c, rot, Vector2.ONE); draw_texture_rect(_tex[n], Rect2(-s / 2, s), false, mod); draw_set_transform(Vector2.ZERO)

var _bgv: Vivo.Fundo
func _draw() -> void:
	var W := size.x; var H := size.y
	var kr := maxf(W / 688.0, H / 358.0); var bo := Vector2(0, H - 358 * kr); _bgv.poe(bo, kr)
	Vivo.passaros(self, kr, bo, _t, 24.0, Color(0.1, 0.12, 0.2, 0.7))
	Vivo.gente(self, "rosi", Vector2(620, 296), 1.1, kr, bo, _t, 1); Vivo.gente(self, "dirceu", Vector2(666, 302), 1.1, kr, bo, _t, 2)
	Vivo.passante(self, "uelinton", 300.0, 1.15, kr, bo, _t, 7.0, 40.0)
	var c := _roda_c(); var treme := Vector2(0, sin(_t * 40.0) * 1.5) if alto < 0.42 and fase in ["solta", "tira", "poe", "aperta"] else Vector2.ZERO
	var pula := Vector2(0, -absf(sin(t * 9.0)) * 7.0) if fase == "fim" and nota >= 2 else Vector2.ZERO
	var chao := H * 0.66 + 112.0
	draw_set_transform(Vector2(c.x - 150, chao), 0.05, Vector2(1, 0.10)); draw_circle(Vector2.ZERO, 330, Color(0, 0, 0, 0.38)); draw_set_transform(Vector2.ZERO)
	# macaco debaixo da soleira
	var mk := 0.86; var mp := Vector2(c.x - 178, chao - 62)
	var base := c + treme + pula - HUB * K
	draw_texture_rect(_tex["carro"], Rect2(base, Vector2(423, 236) * K), false)
	draw_rect(Rect2(mp.x - 24, c.y + 40, 14, maxf(6.0, mp.y - 40 - c.y)), Color("8d949c")); draw_rect(Rect2(mp.x - 24, c.y + 40, 4, maxf(6.0, mp.y - 40 - c.y)), Color("c9d0d6"))
	draw_set_transform(mp + Vector2(0, 0), 0.10 * sin(_t * 22.0) * _bomb_v, Vector2.ONE); draw_texture_rect(_tex["macaco"], Rect2(-85 * mk, -85 * mk, 170 * mk, 170 * mk), false); draw_set_transform(Vector2.ZERO)
	# roda
	var rk := 1.42
	if fase in ["abre", "sobe", "solta"] or (fase == "tira" and _sai <= 0.0): _sprite("furado", c + treme + roda, rk)
	elif fase == "tira": _sprite("furado", c + roda + Vector2(-260 * _sai, 260 * _sai * _sai), rk, -5.0 * _sai, Color(1, 1, 1, clampf(1.6 - 2.2 * _sai, 0, 1)))
	elif fase == "poe":
		draw_arc(c, 98, 0, TAU, 40, Color(1, 0.9, 0.3, 0.55 + 0.35 * sin(_t * 7.0)), 4.0, true); _sprite("estepe", c + roda, rk)
	elif fase == "aperta" or nota >= 2: _sprite("estepe", c + treme + pula, rk, 0.05 * sin(_t * 14.0) if fase == "fim" else 0.0)
	if fase in ["abre", "sobe", "solta", "tira", "aperta"] or (fase == "fim" and nota >= 2):
		for i in 4:
			var tem := i >= i_p if fase in ["abre", "sobe", "solta", "tira"] else i < apertadas
			if tem: _porca(_porca_c(i) + treme + pula + (roda if fase == "tira" else Vector2.ZERO), 6.5, 0.0)
	if fase in ["solta", "aperta"]:
		var i := i_p if fase == "solta" else apertadas; var pc := _porca_c(mini(i, 3)) + treme
		_sprite("cruz", pc, 1.15, ang, Color.WHITE if _firme() else Color(1, 1, 1, 0.45))
		draw_arc(c, 116, -PI / 2, -PI / 2 + TAU, 48, Color(0, 0, 0, 0.45), 9.0, true); draw_arc(c, 116, -PI / 2, -PI / 2 + TAU * clampf(feito / VOLTAS, 0, 1), 48, UiTheme.GREEN, 7.0, true)
		if _gira == -99 and t > 0.4:      # mostra o gesto
			var g := _t * 3.4; draw_circle(c + Vector2.from_angle(g) * 116.0, 13, Color(1, 1, 1, 0.75)); draw_circle(c + Vector2.from_angle(g - 0.35) * 116.0, 8, Color(1, 1, 1, 0.4))
	if not fuga.is_empty():
		var fp := _fuga_p(); _porca(fp, 13, _t * 14.0); draw_arc(fp, 30 + 5 * sin(_t * 12.0), 0, TAU, 28, UiTheme.YELLOW, 4.0, true); _text("PEGA!", fp - Vector2(0, 40), 20, UiTheme.YELLOW)
	if fase == "fim" and nota < 2:
		var rx := c.x + _fim_x; _sprite("estepe" if apertadas > 0 or i_p >= 4 else "furado", Vector2(rx, c.y + 34 + _fim_x * 0.09 - absf(sin(t * 7.0)) * 26.0), rk, _fim_x * 0.012)
	_fala_em("tonhao", Vector2(150, H * 0.42), 270.0, 0, Color("3f7a3a"))
	_por_cima()
	# HUD
	var msg: String = {"abre": "Trocar o pneu antes que o carro desça", "sobe": "BOMBEIE: polegar esquerdo pra cima e pra baixo", "solta": "GIRE em volta da roda pra soltar (%d de 4)" % mini(i_p + 1, 4), "tira": "ARRASTE a roda furada pra fora",
		"poe": "ARRASTE o estepe até o círculo", "aperta": "GIRE pra apertar (%d de %d)" % [mini(apertadas + 1, porcas), porcas], "fim": "Pronto. Em tese."}[fase]
	var cor := UiTheme.CREAM
	if not fuga.is_empty(): msg = "O PARAFUSO TÁ DESCENDO! TOQUE NELE!"; cor = UiTheme.YELLOW
	elif fase in ["solta", "tira", "poe", "aperta"] and alto < 0.42: msg = "BOMBEIE O MACACO!" ; cor = Color("ff6a50")
	_topo(msg, cor)
	if fase != "fim":
		_text("FREGUÊS", Vector2(W - 190, 52), 14, UiTheme.CREAM); _barra(Rect2(W - 148, 42, 130, 9), resta / TEMPO, UiTheme.GREEN if resta > 18.0 else Color("ff5a3c"))
		var b := _bomba_c(); draw_rect(Rect2(b.x - 7, b.y - 62, 14, 124), Color(0, 0, 0, 0.55)); var hb := 124.0 * alto
		draw_rect(Rect2(b.x - 4, b.y + 59 - hb * 0.95, 8, hb * 0.95), UiTheme.GREEN if alto > 0.42 else Color("ff5a3c"))
		var py := b.y + (46.0 * sin(_t * 7.0) if fase in ["abre", "sobe"] and _bomba == -99 else 0.0)
		if _bomba != -99 and _dedos.has(_bomba): py = clampf((_dedos[_bomba] as Vector2).y, b.y - 60, b.y + 52)
		_polegar(Vector2(b.x, py), 36, Color("c23a2a"), "MACACO", _bomba != -99)

func _porca(p: Vector2, r: float, a: float) -> void:
	var h := PackedVector2Array(); var g := PackedVector2Array()
	for i in 6: h.append(p + Vector2.from_angle(a + i * TAU / 6) * (r + 2)); g.append(p + Vector2.from_angle(a + i * TAU / 6) * r)
	draw_colored_polygon(h, Color("1c1410")); draw_colored_polygon(g, Color("c7ccd2")); draw_circle(p, r * 0.45, Color("5a5f66"))
