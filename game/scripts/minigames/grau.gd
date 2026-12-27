extends "res://scripts/minigames/base_mg.gd"
## GRAU COM A MARMITA (25/12/2026): o cliente do Uélinton só paga inteiro se a comida chegar "com emoção".
## Direita: SEGURE pra empinar, SOLTE pra descer. Esquerda: BUZINA (acorda o gato).
## Uma novidade por vez: 1) segurar o grau no verde; 2) lombada: passe com a roda no alto; 3) gato no cone: buzine antes.

const F := {"oi": ["Eu piloto e o senhor manda no grau, tio! O cliente só paga inteiro se chegar com emoção!", "gr_oi"], "g0": ["Olha o grau, tio! Olha o grau!", "gr_grau0"], "g1": ["Só na roda de trás! Nem multa pega a gente!", "gr_grau1"],
	"caiu": ["Caiu a marmita! Não olha, tio. Finge que não viu.", "gr_caiu"], "tomba": ["Eita! Esse chão chegou rápido, hein, tio?", "gr_tomba"],
	"ok": ["Chegou quente, chegou inteira e chegou bonito! Cinco estrelas!", "gr_ok"], "meia": ["Chegou, né? O feijão ficou na rua, mas o arroz veio.", "gr_meia"]}
const PISTA := 250.0
const V := 7.6                  # metros por segundo
const BOM := Vector2(26, 50)    # faixa do grau bonito, em graus
const CAI := 76.0

var fase := "oi"               # oi | vai | tombo | chegou
var x := 0.0
var ang := 0.0                 # graus
var va := 0.0
var marmitas := 3
var emocao := 0.0              # 0 a 1
var seguido := 0.0
var segura := false
var obs := []                  # {x, tipo, est}
var _prox := 62.0
var _n := 0
var _buz := 0.0
var _dedo := -99
var _dedo_b := -99
var _solta_m := []             # marmitas voando {p, v, r}
var _balanca := 0.0
var _tranco := 0.0
var _vel := V
var tombos := 0
var _dito := 0

func _abre() -> void:
	_pega("grau", ["moto", "marmita", "marmita_cai", "lombada", "gato"]); _tex["rua"] = load("res://assets/ui/minigames/calcada_bg.png")
	_diz("uelinton", F["oi"][0], F["oi"][1])

func no_grau() -> bool: return ang >= BOM.x and ang <= BOM.y

func _passo(d: float) -> void:
	_buz = maxf(0.0, _buz - d); _tranco = maxf(0.0, _tranco - d * 3.0); _balanca = lerpf(_balanca, clampf(va * 0.006, -0.35, 0.35), 1.0 - exp(-d * 8.0))
	for m: Dictionary in _solta_m: m["v"].y += 900.0 * d; m["p"] += m["v"] * d; m["r"] += 7.0 * d
	_solta_m = _solta_m.filter(func(m: Dictionary) -> bool: return (m["p"] as Vector2).y < size.y + 60)
	match fase:
		"oi":
			if (t > 0.6 and _calado()) or segura: fase = "vai"; t = 0.0
		"vai": _anda(d)
		"tombo":
			_vel = move_toward(_vel, 0.0, d * 12.0); x += _vel * d; ang = move_toward(ang, 0.0, d * 60.0)
			if t > 1.8 and _calado(): fase = "vai"; t = 0.0; _vel = V * 0.4; ang = 0.0; va = 0.0
			if marmitas <= 0 and t > 1.7: _chega()
		"chegou":
			_vel = move_toward(_vel, 0.0, d * 5.0); x += _vel * d; ang = move_toward(ang, 0.0, d * 90.0)
			if t > 1.5 and _calado(): _acaba({"win": marmitas >= 2 and emocao >= 0.45, "score": marmitas, "marmitas": marmitas, "emocao": emocao, "tombos": tombos})

func _anda(d: float) -> void:
	if autoplay: segura = ang < 33.0 + 6.0 * sin(_t * 2.0)
	_vel = move_toward(_vel, V + 0.5 * _hand(), d * 4.0); x += _vel * d
	# empinar: o polegar levanta, o peso puxa pra baixo; perto do ponto de virar, o peso puxa pra trás
	var peso := 118.0 * cos(deg_to_rad(ang + 14.0)) - (40.0 if ang > 58.0 else 0.0)
	va += ((205.0 + 14.0 * _hand() if segura else 0.0) - peso) * d; va *= exp(-d * 1.5)
	ang += va * d
	if ang <= 0.0:
		if va < -78.0: _perde_marmita("DESCEU SECO!")
		ang = 0.0; va = maxf(0.0, va)
	if ang > CAI: _tomba(); return
	if no_grau():
		emocao = minf(1.0, emocao + d / 13.0); seguido += d
		if seguido > 2.2 and _dito < 2 and _calado(): _diz("uelinton", F["g%d" % _dito][0], F["g%d" % _dito][1]); _dito += 1
	else: seguido = 0.0
	# rua: lombada, depois gato
	if x + 24.0 > _prox and _prox < PISTA - 16.0:
		obs.append({"x": _prox, "tipo": "lombada" if _n < 2 or _n % 2 == 0 else "gato", "est": 0, "t": 0.0}); _n += 1
		_prox += randf_range(29.0, 36.0) - 4.0 * clampf(_hand(), -0.6, 1.0)
	for o: Dictionary in obs:
		var f: float = float(o["x"]) - x      # distância até a roda de trás; a da frente vai 3,3 m adiante
		if o["tipo"] == "gato":
			if int(o["est"]) == 2: o["t"] = float(o["t"]) + d
			elif _buz > 0.0 and f > 2.0 and f < 17.0: o["est"] = 2; Sfx.play("meme_boing", -8); _estoura("MIAU!", Vector2(size.x * 0.72, size.y * 0.45), 26, Color("3aa0f0"), 0.8)
			elif f < 3.4 and int(o["est"]) == 0: o["est"] = 1; _perde_marmita("FREOU NO GATO!"); _vel *= 0.35; va -= 30.0
			if autoplay and f < 12.0 and f > 3.0: _buzina()
		else:
			if int(o["est"]) == 0 and f < 3.3:
				o["est"] = 1
				if ang < 12.0: _perde_marmita("LOMBADA!"); _tranco = 1.0; va += 60.0
				else: emocao = minf(1.0, emocao + 0.06); Sfx.play("combo", -8); _estoura("POR CIMA!", Vector2(size.x * 0.66, size.y * 0.3), 24, Color("2fb457"), 0.7)
			elif int(o["est"]) == 1 and f < 0.0: o["est"] = 3; va += 16.0; _tranco = 0.5; Sfx.play("soco_mesa", -14)
	obs = obs.filter(func(o: Dictionary) -> bool: return float(o["x"]) > x - 16.0)
	if x >= PISTA: _chega()

func _perde_marmita(txt: String) -> void:
	Input.vibrate_handheld(70); Sfx.play("caixa_quebra", -6); _estoura(txt, Vector2(size.x * 0.70, size.y * 0.40), 27, Color("ff5a3c"), 1.0)
	if marmitas <= 0: return
	marmitas -= 1; _solta_m.append({"p": Vector2(size.x * 0.3, size.y * 0.5), "v": Vector2(-190, -300), "r": 0.0})
	_diz("uelinton", F["caiu"][0], F["caiu"][1], false)
	if marmitas <= 0: fase = "tombo"; t = 0.0

func _tomba() -> void:
	fase = "tombo"; t = 0.0; tombos += 1; segura = false; _dedo = -99; va = 0.0; emocao = maxf(0.0, emocao - 0.12)
	_est.clear(); Input.vibrate_handheld(140); Sfx.play("cai_sentado", -2); _estoura("COMPROU TERRENO!", Vector2(size.x * 0.70, size.y * 0.44), 28, Color("ff5a3c"), 1.6)
	if marmitas > 0: marmitas -= 1; _solta_m.append({"p": Vector2(size.x * 0.3, size.y * 0.5), "v": Vector2(-120, -360), "r": 0.0})
	_diz("uelinton", F["tomba"][0], F["tomba"][1])

func _chega() -> void:
	fase = "chegou"; t = 0.0; segura = false
	var bom := marmitas >= 2 and emocao >= 0.45
	_diz("uelinton", F["ok" if bom else "meia"][0], F["ok" if bom else "meia"][1]) if marmitas > 0 else null
	Sfx.play("vitoria" if bom else "fracasso", -7); _estoura("ENTREGUE!" if bom else ("CHEGOU METADE!" if marmitas > 0 else "SÓ O CHEIRO!"), Vector2(size.x * 0.74, size.y * 0.44), 30, Color("2fb457") if bom else Color("ff9a1f"), 1.8)

func _buzina() -> void:
	if _buz <= 0.0: _buz = 0.45; Sfx.play("meme_apito", -8)

func _aperta(id: int, p: Vector2) -> void:
	if p.x > size.x * 0.5: _dedo = id; segura = true
	else: _dedo_b = id; _buzina()
func _solta(id: int, _p: Vector2) -> void:
	if id == _dedo: _dedo = -99; segura = false
	if id == _dedo_b: _dedo_b = -99
func _tecla(k: int, on: bool) -> void:
	if k == KEY_SPACE: segura = on
	elif k == KEY_B and on: _buzina()

func _draw() -> void:
	var W := size.x; var H := size.y; var m := 40.0; var chao := _rua(_tex["rua"], x * m) + 12.0; var rx := W * 0.33
	for o: Dictionary in obs:
		var ox := rx + float(o["x"]) * m - x * m; var tx: Texture2D = _tex[o["tipo"]]
		if o["tipo"] == "gato":
			var s := tx.get_size() * 1.15
			if int(o["est"]) == 2:      # o gato pula fora, o cone fica
				var k: float = float(o["t"])
				draw_texture_rect_region(tx, Rect2(ox - s.x / 2, chao - s.y, s.x * 0.52, s.y), Rect2(0, 0, tx.get_width() * 0.52, tx.get_height()))
				var gp := Vector2(ox + 20 + 130 * k, chao - 26 - 260 * k + 330 * k * k)
				if gp.y < H + 40: draw_texture_rect_region(tx, Rect2(gp.x, gp.y, s.x * 0.5, s.y * 0.42), Rect2(tx.get_width() * 0.5, tx.get_height() * 0.58, tx.get_width() * 0.5, tx.get_height() * 0.42))
			else: draw_texture_rect(tx, Rect2(ox - s.x / 2, chao - s.y, s.x, s.y), false)
			if int(o["est"]) == 0 and ox < W + 20: _text("BUZINE!", Vector2(minf(ox, W - 150), H * 0.50), 24, UiTheme.YELLOW)
		else:
			var sl := Vector2(84, 30); draw_texture_rect(tx, Rect2(ox - 42, chao - 20, sl.x, sl.y), false)
			if int(o["est"]) == 0 and ox > rx + 120 and ox < W + 20: _text("RODA NO ALTO!", Vector2(minf(ox, W - 170), H * 0.50), 22, UiTheme.YELLOW)
	# moto: gira em volta da roda de trás
	var g := -deg_to_rad(ang); var piv := Vector2(rx, chao - 28 - 7.0 * sin(_tranco * PI))
	if fase == "tombo": g = -deg_to_rad(maxf(ang, 0.0)) - 0.2 * sin(_t * 20.0) * _vel / V
	draw_set_transform(Vector2(rx + 60 * cos(g), chao + 2), 0, Vector2(1, 0.16)); draw_circle(Vector2.ZERO, 86, Color(0, 0, 0, 0.4))
	draw_set_transform(piv + Vector2(0, sin(_t * 34.0) * (0.8 if _vel > 1.0 else 0.0)), g, Vector2.ONE * 0.95)
	draw_texture(_tex["moto"], Vector2(-69, -213))
	if marmitas > 0:
		var mt: Texture2D = _tex["marmita"]; var hh := 24.0 + 16.0 * marmitas      # a pilha encolhe junto com a entrega
		draw_set_transform_matrix(Transform2D(g, piv) * Transform2D(_balanca, Vector2(-12, -62)))
		draw_texture_rect_region(mt, Rect2(-23, -hh, 46, hh), Rect2(0, mt.get_height() - hh, 46, hh))
	draw_set_transform(Vector2.ZERO)
	if _vel > 3.0 and ang > 8.0:
		for i in 4: draw_circle(piv + Vector2(-34 - 16 * i - fmod(_t * 60, 16), 22 - 3 * i), 7.0 - i, Color(0.9, 0.9, 0.9, 0.35 - 0.07 * i))
	if _buz > 0.0:
		for i in 3: draw_arc(piv + Vector2(150, -90).rotated(g), 18 + 16 * i + 30 * (0.45 - _buz), -0.7, 0.7, 12, Color(1, 0.9, 0.3, _buz * 2.0), 4.0, true)
	for q: Dictionary in _solta_m: draw_set_transform(q["p"], q["r"], Vector2.ONE); draw_texture(_tex["marmita_cai"], -Vector2(29, 30))
	draw_set_transform(Vector2.ZERO)
	_fala_em("uelinton", Vector2(rx + 70, chao - 190), 262.0, 0, Color("a8261c")); _por_cima()
	# HUD
	var msg := "SEGURE o polegar direito pra empinar" if emocao < 0.05 else ("No VERDE! Segure e solte devagar" if emocao < 0.25 else ("BONITO! ISSO É GRAU!" if no_grau() else ("TÁ VIRANDO! SOLTA!" if ang > BOM.y + 6 else "Levanta a roda, tio!")))
	_topo(msg, UiTheme.GREEN if no_grau() else (UiTheme.RED if ang > BOM.y + 6 else UiTheme.CREAM))
	_text("EMOÇÃO", Vector2(52, 52), 14, UiTheme.YELLOW); _barra(Rect2(90, 42, W * 0.3, 11), emocao, UiTheme.GREEN if emocao >= 0.45 else UiTheme.YELLOW); draw_rect(Rect2(90 + W * 0.3 * 0.45, 38, 3, 19), Color.WHITE)
	for i in 3: draw_texture_rect(_tex["marmita"], Rect2(W - 104 + i * 30, 36, 24, 37), false, Color.WHITE if i < marmitas else Color(0, 0, 0, 0.45))
	_barra(Rect2(W * 0.5, 45, W * 0.3 - 20, 6), x / PISTA, Color("3aa0f0"))
	# relógio do grau: arco com a faixa verde
	var c := Vector2(W - 60, H - 60); _polegar(c, 46, Color("a8261c"), "GRAU", segura)
	for f: Array in [[0.0, BOM.x, Color(UiTheme.YELLOW, 0.8)], [BOM.x, BOM.y, UiTheme.GREEN], [BOM.y, CAI, UiTheme.RED]]: draw_arc(c, 58, PI + deg_to_rad(float(f[0]) * 1.18), PI + deg_to_rad(float(f[1]) * 1.18), 16, f[2], 9.0)
	var pa := Vector2.from_angle(PI + deg_to_rad(clampf(ang, 0, CAI) * 1.18)); draw_line(c + pa * 50, c + pa * 72, Color.WHITE, 5.0, true)
	Pc.tecla(self, c + Vector2(-86, 34), "ESPAÇO")
	_polegar(Vector2(56, H - 54), 42, Color("2f78a8"), "BUZINA", _buz > 0.2)
