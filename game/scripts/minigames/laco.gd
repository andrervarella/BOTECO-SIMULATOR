extends "res://scripts/minigames/base_mg.gd"
## LAÇO DO CÍCERO (27/12/2026): a encomenda de frango abriu a gaiola. GIRE o dedo em círculo pra rodar o laço (quanto mais gira, mais longe vai),
## SOLTE quando o círculo do chão estiver em cima do bicho e DESLIZE pra puxar.
## Uma novidade por vez: galinha sozinha; galinha ligeira; o Fiado no meio (não é pra laçar); o bode do Prefeito, que puxa de volta.

const V := {"oi": "Óia, papai, a encomenda criou perna! Gira o braço e laça, que vaqueiro num corre atrás de galinha, visse!", "ok0": "Eita, laço bonito! No sertão isso dá casamento, papai!",
	"ok1": "Chama! Vem pro pai, penosa!", "erro": "Laçou foi o vento, papai! E o vento num dá espeto!", "fiado": "Esse aí é o Fiado, hômi! Solta, que ele cobra multa!",
	"bode": "Valei-me! O bode do Prefeito! Esse puxa mais que imposto!", "fim_ok": "Tudo laçado! Hoje tem espeto diferenciado e história pra contar!", "fim_ruim": "Fugiu tudo, papai. Hoje o espeto é de pão. Pão diferenciado."}
const CX := 452.0              # onde o Cícero pisa
const PE := 338.0
const PERTO := 62.0
const LONGE := 410.0
const ORDEM := [["galinha", 58.0], ["galinha", 70.0], ["galinha", 88.0], ["fiado", 74.0], ["galinha", 84.0], ["galinha", 104.0], ["bode", 80.0]]
const META := 4

var fase := "oi"               # oi | joga | fim
var bichos := []               # {q, x, v, dir, volta, preso}
var _prox := 0
var _espera := 0.4
var carga := 0.0
var girando := false
var rodou := 0.0               # ângulo do laço em cima da cabeça
var voo := -1.0
var vx := 0.0
var preso := {}
var _alvo := {}                # bicho que estava embaixo do aro na hora de soltar
var puxa := 0
var puxa_t := 0.0
var pegou := 0
var laçadas := 0
var erros := 0
var cic := 0.0                 # Cícero arrastado pelo bode
var _u := Vector2.ZERO
var _dir := Vector2.ZERO
var _p0 := Vector2.ZERO
var _tecla_on := false
var _bgv: Vivo.Fundo
var k := 1.0
var off := Vector2.ZERO

func _abre() -> void:
	_pega("laco", ["galinha", "bode"]); _tex["fiado"] = load("res://assets/ui/minigames/fiado_sheet.png"); _tex["cic"] = load("res://assets/ui/minigames/cicero_frente_anim.png")
	_bgv = Vivo.fundo(self, load("res://assets/ui/minigames/espetinho_bg.png"), "espetinho_rua")
	_mede(); _c("oi")
func _c(q: String, fura := true) -> void: _diz("cicero", V[q], "la_" + q, fura)
func _mede() -> void:
	k = maxf(size.x / 688.0, size.y / 384.0); off = Vector2((size.x - 688.0 * k) / 2.0, size.y - 384.0 * k)
func mira() -> float: return CX - lerpf(PERTO, LONGE, carga)
func folga() -> float: return 34.0 - 7.0 * _hand() + (8.0 if int(GS.f("mgv_laco", 0)) <= 1 else 0.0)

func _passo(d: float) -> void:
	_mede(); cic = move_toward(cic, 0.0, d * 40.0)
	match fase:
		"oi":
			if t > 0.8 and (_calado() or girando): fase = "joga"; t = 0.0
		"joga": _joga(d)
		"fim":
			if t > 1.6 and (_calado() or autoplay): _acaba({"win": pegou >= META, "score": pegou, "erros": erros})

func _joga(d: float) -> void:
	if autoplay: _robo(d)
	if _tecla_on and voo < 0.0 and preso.is_empty(): carga = minf(1.0, carga + d * 0.55); girando = true
	elif girando and voo < 0.0: carga = maxf(0.0, carga - d * 0.10)
	if girando or voo >= 0.0: rodou += d * (7.0 + 9.0 * carga)
	# solta os bichos, um por vez (o Fiado entra junto com a galinha seguinte)
	var soltos := bichos.filter(func(b: Dictionary) -> bool: return b["q"] != "fiado").size()
	if _prox < ORDEM.size() and soltos == 0:
		_espera -= d
		if _espera <= 0.0: _solta_bicho()
	for b: Dictionary in bichos:
		if b["preso"]: continue
		b["x"] = float(b["x"]) + float(b["v"]) * float(b["dir"]) * d
		if float(b["dir"]) > 0.0 and float(b["x"]) > float(b["volta"]): b["dir"] = -1.0; Sfx.play("meme_boing", -18)
	for b: Dictionary in bichos.filter(func(b: Dictionary) -> bool: return float(b["x"]) < -50.0 and float(b["dir"]) < 0.0):
		bichos.erase(b)
		if b["q"] != "fiado": erros += 1; Sfx.play("fracasso", -12); _estoura("ESCAPOU!", _pt(Vector2(90, 250)), 24, Color("ff5a3c"), 0.9)
	if voo >= 0.0:
		voo += d / 0.42
		if not _alvo.is_empty() and _alvo in bichos: vx = float(_alvo["x"])
		if voo >= 1.0: _cai()
	if not preso.is_empty(): _briga(d)
	if _prox >= ORDEM.size() and bichos.is_empty() and preso.is_empty() and voo < 0.0:
		fase = "fim"; t = 0.0; Sfx.play("vitoria" if pegou >= META else "meme_trombone", -6); _c("fim_ok" if pegou >= META else "fim_ruim")

func _solta_bicho() -> void:
	var o: Array = ORDEM[_prox]; _prox += 1; _espera = 0.7
	bichos.append({"q": o[0], "x": -40.0, "v": float(o[1]) * (1.0 + 0.18 * _hand()), "dir": 1.0, "volta": randf_range(250.0, 385.0), "preso": false})
	if o[0] == "bode": _c("bode"); Sfx.play("ooh", -8)
	elif o[0] == "fiado": Sfx.play("latido", -8); _solta_bicho(); bichos[-1]["x"] = -130.0      # a galinha vem atrás dele, com espaço pra mirar
	else: Sfx.play("meme_boing", -14)

## Quem está embaixo do aro agora (o mais perto do centro). O laço soltado em cima dele cai nele.
func _embaixo() -> Dictionary:
	var m := {}; var dm := folga()
	for b: Dictionary in bichos:
		var a := absf(float(b["x"]) - mira())
		if a < dm: dm = a; m = b
	return m
func _lanca() -> void:
	girando = false
	if voo >= 0.0 or not preso.is_empty() or fase != "joga" or carga < 0.05: return
	voo = 0.0; vx = mira(); _alvo = _embaixo(); laçadas += 1; Sfx.play("desliza", -6)

func _cai() -> void:
	voo = -1.0; carga = 0.0; var melhor := {}; var dm := folga()
	if not _alvo.is_empty() and _alvo in bichos: melhor = _alvo; dm = 0.0
	_alvo = {}
	for b: Dictionary in bichos:
		var a := absf(float(b["x"]) - vx) * (0.8 if b["q"] == "bode" else 1.0)
		if a < dm: dm = a; melhor = b
	if melhor.is_empty():
		Sfx.play("meme_bonk", -8); _estoura("NO VENTO!", _pt(Vector2(vx, 270)), 22, Color("d8c8a8"), 0.7)
		if laçadas % 3 == 0: _c("erro", false)
		return
	melhor["preso"] = true; preso = melhor; puxa_t = 0.0; Input.vibrate_handheld(50)
	if melhor["q"] == "fiado":
		Sfx.play("latido", 0); _c("fiado"); _estoura("É O FIADO!", _pt(Vector2(vx, 250)), 28, Color("ff5a3c"), 1.2); puxa = 0; return
	puxa = {"galinha": 1, "bode": 5}[melhor["q"]]; Sfx.play("combo", -4)
	_estoura("LAÇOU!", _pt(Vector2(vx, 250)), 28, Color("2fb457"), 0.8)

func _briga(d: float) -> void:
	puxa_t += d
	if autoplay and puxa > 0 and puxa_t > 0.25: _puxou()
	if preso.is_empty(): return
	if preso["q"] == "fiado":
		if puxa_t > 1.3: preso["preso"] = false; preso["dir"] = -1.0; preso["v"] = 150.0; preso = {}
		return
	if preso["q"] == "bode":
		cic = move_toward(cic, 60.0, d * 62.0); preso["x"] = float(preso["x"]) - d * 16.0
	if puxa_t > (4.5 if preso["q"] == "galinha" else 3.0):
		Sfx.play("tombo", -4); _estoura("ARREBENTOU!", _pt(Vector2(float(preso["x"]), 250)), 24, Color("ff5a3c"), 1.0)
		preso["preso"] = false; preso["dir"] = -1.0; preso["v"] = float(preso["v"]) * 1.6; preso = {}

func _puxou() -> void:
	if preso.is_empty() or puxa <= 0: return
	puxa -= 1; puxa_t = 0.0; cic = maxf(0.0, cic - 24.0); preso["x"] = float(preso["x"]) + 26.0; Sfx.play("desliza", -8); Input.vibrate_handheld(30)
	if puxa > 0: _estoura("PUXA!", _pt(Vector2(CX - 70, 200)), 22, UiTheme.YELLOW, 0.5); return
	pegou += 1; var q: String = preso["q"]; bichos.erase(preso); preso = {}
	Sfx.play("moedas" if q == "galinha" else "vitoria", -6); _estoura("NA GAIOLA!" if q == "galinha" else "BODE DOMADO!", _pt(Vector2(CX - 20, 180)), 28, Color("2fb457"), 1.0)
	if _calado(): _c("ok%d" % (pegou % 2), false)

func _robo(d: float) -> void:
	if voo >= 0.0 or not preso.is_empty(): return
	var alvo := {}
	for b: Dictionary in bichos:
		if b["q"] != "fiado" and float(b["x"]) > 40.0: alvo = b
	if alvo.is_empty(): girando = false; carga = 0.0; return
	girando = true; var fut := float(alvo["x"]);      # joga como a instrução ensina: aro em cima, solta
	var q := clampf((CX - fut - PERTO) / (LONGE - PERTO), 0.06, 1.0)
	carga = move_toward(carga, q, d * 0.9)
	if absf(carga - q) < 0.02 and _embaixo() == alvo: _lanca()

func _aperta(_id: int, p: Vector2) -> void: _u = p; _dir = Vector2.ZERO; _p0 = p
func _arrasta(_id: int, p: Vector2) -> void:
	if not preso.is_empty():
		if p.distance_to(_p0) > 62.0: _p0 = p; _puxou()
		return
	if voo >= 0.0 or p.distance_to(_u) < 7.0: return
	var m := (p - _u); _u = p
	if _dir != Vector2.ZERO:
		var a := absf(_dir.angle_to(m))
		if a < 2.2: carga = minf(1.0, carga + a * 0.052); girando = true
	_dir = m
func _solta(_id: int, _p: Vector2) -> void:
	if _sem_foco: girando = false
	else: _lanca()
func _tecla(c: int, on: bool) -> void:
	if not c in [KEY_SPACE, KEY_E, KEY_ENTER]: return
	if not preso.is_empty() or voo >= 0.0 and not on:
		if on: _puxou()
		_tecla_on = false
		return
	if _tecla_on and not on: _tecla_on = false; _lanca()
	else: _tecla_on = on and fase != "fim"; girando = girando or _tecla_on

# ------------------------------------------------------------ DESENHO
func _pt(p: Vector2) -> Vector2: return off + p * k
func _aro(c: Vector2, rx: float, ry: float, cor: Color, g := 3.0, inc := 0.0) -> void:
	var o := PackedVector2Array()
	for i in 29: o.append(c + Vector2(cos(TAU * i / 28.0) * rx, sin(TAU * i / 28.0) * ry).rotated(inc))
	draw_polyline(o, Color(0.16, 0.08, 0.03), g + 3.0, true); draw_polyline(o, cor, g, true)
func _corda(a: Vector2, b: Vector2, barriga: float) -> void:
	var o := PackedVector2Array()
	for i in 17: var u := i / 16.0; o.append(a.lerp(b, u) + Vector2(0, sin(u * PI) * barriga))
	draw_polyline(o, Color(0.16, 0.08, 0.03), 3.4 * k, true); draw_polyline(o, Color("d9a45a"), 1.8 * k, true)

func _draw() -> void:
	var W := size.x; var H := size.y; _bgv.poe(off, k)
	Vivo.passaros(self, k, off, _t, 60.0); Vivo.fumaca(self, _pt(Vector2(578, 236)), k, _t, Color(0.85, 0.82, 0.86), 6, 90.0)
	Vivo.gente(self, "genivaldo", Vector2(366, 250), 1.0, k, off, _t, 1); Vivo.gente(self, "zemaria", Vector2(436, 246), 1.0, k, off, _t, 2, 64.0, Color.WHITE, "festa" if t < 0.0 else "")
	Vivo.passante(self, "nalva", 252.0, 0.95, k, off, _t, 10.0, 26.0, 20.0, 330.0, Color(0.86, 0.8, 0.92))
	# onde o laço vai cair
	if fase == "joga" and voo < 0.0 and preso.is_empty() and carga > 0.03:
		var c := _pt(Vector2(mira(), PE)); var sob := _embaixo(); var em: bool = not sob.is_empty() and sob["q"] != "fiado"
		_aro(c, folga() * k, 10.0 * k, Color("6fe07a") if em else UiTheme.YELLOW, 3.0 * k)
	for b: Dictionary in bichos: _bicho(b)
	var cx := CX - cic; var pe := _pt(Vector2(cx, PE)); var s := 1.12 * k; Vivo.elipse(self, pe, 30.0 * k, 7.0 * k)
	var bob := 2.0 * absf(sin(_t * (9.0 if girando or not preso.is_empty() else 2.4)))
	draw_texture_rect_region(_tex["cic"], Rect2(pe.x - 72.0 * s, pe.y - 132.0 * s + bob * k, 144.0 * s, 144.0 * s - bob * k), Rect2((int(_t * (12.0 if girando else 6.0)) % 8) * 144, 0, 144, 144))
	var mao := _pt(Vector2(cx - 18, PE - 104))
	if voo >= 0.0:
		var q := Vector2(lerpf(cx, vx, voo), lerpf(PE - 150.0, PE - 8.0, voo) - sin(voo * PI) * 60.0); _corda(mao, _pt(q), 18.0 * k); _aro(_pt(q), 26.0 * k, lerpf(9.0, 13.0, voo) * k, Color("d9a45a"), 3.0 * k, sin(rodou) * 0.2)
	elif not preso.is_empty():
		var alt: float = {"galinha": 34.0, "bode": 58.0, "fiado": 30.0}[preso["q"]]; var c2 := _pt(Vector2(float(preso["x"]), PE - alt)); _corda(mao, c2, 5.0 * k * sin(_t * 26.0)); _aro(c2, 17.0 * k, 7.0 * k, Color("d9a45a"), 3.0 * k)
	elif fase != "fim":
		var c3 := _pt(Vector2(cx + cos(rodou) * 9.0, PE - 158.0)); _corda(mao, c3 + Vector2(cos(rodou) * 24.0, sin(rodou) * 7.0) * k, 0.0); _aro(c3, (20.0 + 16.0 * carga) * k, (6.0 + 3.0 * carga) * k, Color("d9a45a"), 3.0 * k, 0.12 * sin(rodou))
	_fala_em("cicero", _pt(Vector2(cx + 10, PE - 140)), 250.0, 0, Color("c8442a")); _por_cima()
	# HUD
	var msg := "GIRE O DEDO EM CÍRCULO e SOLTE com o aro em cima do bicho"
	if not preso.is_empty(): msg = "SOLTA ELE!" if preso["q"] == "fiado" else "DESLIZE RÁPIDO PRA PUXAR!"
	elif _prox == 4 or _prox == 5 and bichos.any(func(b: Dictionary) -> bool: return b["q"] == "fiado"): msg = "O Fiado NÃO!"
	elif pegou >= 2: msg = "Laçados: %d de 6" % pegou
	_topo(msg, UiTheme.YELLOW if not preso.is_empty() else UiTheme.CREAM)
	for i in 6: _mini(i)
	if girando and preso.is_empty() and voo < 0.0: _barra(Rect2(W * 0.5 - 90, 42, 180, 9), carga, UiTheme.YELLOW)
	if fase == "joga" and laçadas == 0 and not girando:      # mostra o gesto
		var g := Vector2(W * 0.22, H * 0.62); draw_arc(g, 40, 0, TAU * 0.85, 30, Color(1, 1, 1, 0.6), 4.0, true); MgUi.cap(self, g + Vector2.from_angle(_t * 5.0) * 40.0, 17, Color("2f78a8"), 0.0, fposmod(_t, 1.0), "hand")

func _mini(i: int) -> void:
	var q := "bode" if i == 5 else "galinha"; var l := 80.0 if q == "galinha" else 96.0; var on := i < pegou
	draw_texture_rect_region(_tex[q], Rect2(10 + i * 27, 34, 30, 30), Rect2(0, 0, l, l), Color.WHITE if on else Color(0, 0, 0, 0.45))

func _bicho(b: Dictionary) -> void:
	var q: String = b["q"]; var p := _pt(Vector2(float(b["x"]), PE)); var tr := 2.5 * sin(_t * 40.0) * k if b["preso"] else 0.0
	var l: float = {"galinha": 80.0, "bode": 96.0, "fiado": 96.0}[q]; var esc: float = {"galinha": 0.92, "bode": 1.25, "fiado": 0.95}[q] * k; var n := 6 if q == "fiado" else 8
	Vivo.elipse(self, p, l * 0.26 * esc, 5.0 * k)
	var fr := int(_t * (14.0 if q != "bode" else 11.0)) % n; var y0 := 192.0 if q == "fiado" else 0.0; var chao: float = {"galinha": 76.0, "bode": 86.0, "fiado": 83.0}[q]
	draw_set_transform(p + Vector2(tr, 0), 0, Vector2(float(b["dir"]), 1.0))
	draw_texture_rect_region(_tex[q], Rect2(-l * esc / 2.0, -chao * esc, l * esc, l * esc), Rect2(fr * l, y0, l, l)); draw_set_transform(Vector2.ZERO)
