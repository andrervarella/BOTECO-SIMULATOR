extends Control
## APARTAR A BRIGA (refeito em 23/12/2026 a pedido do André): todo mundo com o pé no chão do salão e dois polegares.
## O Osvaldo fica no meio, de braços abertos. Polegar ESQUERDO segura o da esquerda, polegar DIREITO segura o da direita.
## - Segurar acalma o brigão, mas cansa o braço (fôlego). Sem fôlego o braço escapa: tem que revezar.
## - Quem arma o soco pisca "!". TOCAR na hora em que o anel fecha = EMPURRÃO: ele cai sentado e esfria.
##   Só estar segurando = apara o soco, mas gasta fôlego. Nada = o soco passa.
## - Cadeira voando: toque nela pra pegar no ar.
## Ganha quando a raiva dos dois zera. Perde se o brigômetro encher ou o tempo acabar.

signal finished(result: Dictionary)

const BG := "res://assets/ui/minigames/fuga_bg1.png"
const CHAO := 352.0
const MEIO := 330.0
const LONGE := 190.0       # onde o brigão fica solto (distância do Osvaldo)
const PERTO := 118.0       # distância do soco
const BRACO := 150.0       # segurado, na ponta do braço
const JANELA := 0.42       # tocar até tanto antes do soco = empurrão
## falas com voz gravada (o balão mostra exatamente o que se ouve)
const GRITO := {
	"gumercindo": [["br0", "Eu te corto o bigode, vivente!"], ["br1", "Me larga que hoje eu apeio nesse aí!"]],
	"genivaldo": [["br0", "Eu vou bater nos dois! Cadê o outro?"], ["br1", "Segura eu, senão eu caio!"]],
	"firmino": [["br0", "Repete isso na minha cara, moleque velho!"], ["br1", "Segura meu dente que eu vou nele!"]],
}
const GRITO_MUDO := ["VEM, SE FOR HOMEM!", "ME SOLTA QUE EU RESOLVO!", "É HOJE!"]
const OSV := [["ap0", "Aqui não, rapaz! Senta essa bunda!"], ["ap1", "Vai pra trás, seu traste!"], ["ap2", "Quebrou, vai pra caderneta!"],
	["ap3", "Ai! Eu só vim separar!"], ["ap4", "Agora aperta a mão, os dois!"], ["ap5", "Acabou! Fecha a conta e chama a polícia!"]]

var pa := "naldo"
var pb := "gumercindo"
var pulso := 3
var autoplay := false
var done := false
var ganhou := false
var acertos := 0
var levou := 0
var cadeiras := 0
var brigometro := 0.0
var tempo := 50.0
var br := []               # os dois brigões
var _dedos := {}           # índice do toque -> lado
var _apertou := [-9.0, -9.0]
var cadeira := {}
var _prox_cadeira := 11.0
var _prox_soco := 1.6
var _osv_dor := 9.0
var _osv_forca := 0.0
var _so_toque := false
var _balao := {}           # {quem: -1/0/1, txt, t, dur}
var _est := []
var _po := []
var _shake := 0.0
var _t := 0.0
var _intro := 1.6
var _dica := "Um polegar de cada lado: SEGURE os dois!"
var _dica_t := 0.0
var _k := 1.0
var _off := Vector2.ZERO
var _bg: Texture2D
var _tex := {}
var _font: Font
var _tecla := [false, false]

func _init(p_a: String, p_b: String, p_pulso: int) -> void:
	pa = p_a; pb = p_b; pulso = p_pulso

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_font = ThemeDB.fallback_font
	_bg = load(BG)
	for p in [pa, pb, "osvaldo"]:
		var c := "res://assets/ui/minigames/briga_%s.png" % p
		if ResourceLoader.exists(c): _tex[p] = load(c)
	if ResourceLoader.exists("res://assets/ui/minigames/cadeira_bar.png"): _tex["cadeira"] = load("res://assets/ui/minigames/cadeira_bar.png")
	for p in [pa, pb]:
		br.append({"pid": p, "d": LONGE, "raiva": 1.0, "folego": 1.0, "est": "livre", "t": randf() * 2.0, "tmax": 1.0, "cansou": false, "z": 0.0})
	Sfx.play("meme_scratch", -8)

func onde_onomato() -> Vector2: return Vector2(-1, -1)
func _hand() -> float: return float(GS.f("mg_handicap", 0.0))
func _nome(p: String) -> String: return String(GS.NAMES.get(p, p)).split(" ")[0]
func _x(i: int) -> float: return MEIO + (-1.0 if i == 0 else 1.0) * float(br[i]["d"])
func _segurando(i: int) -> bool: return (_tecla[i] or _dedos.values().has(i)) and not br[i]["cansou"]
func _estoura(txt: String, x: float, y: float, fs: int, cor: Color, dur := 1.0) -> void:
	_est.append({"txt": txt, "p": Vector2(x, y), "fs": fs, "cor": cor, "t": 0.0, "dur": dur})
func _dizer(quem: int, pid: String, par: Array, dur := 2.4) -> void:
	_balao = {"quem": quem, "txt": par[1], "t": 0.0, "dur": dur}
	if par[0] != "": Sfx.say(pid, par[0])
func _avisa(s: String) -> void: _dica = Pc.t(s); _dica_t = _t

func _process(delta: float) -> void:
	var resto := minf(delta, 1.0)
	while resto > 0.0:
		var d := minf(resto, 1.0 / 60.0); _passo(d); resto -= d
	queue_redraw()

func _passo(d: float) -> void:
	_t += d; _shake = maxf(0.0, _shake - d * 3.0); _osv_dor += d
	if not _balao.is_empty():
		_balao["t"] = float(_balao["t"]) + d
		if float(_balao["t"]) > float(_balao["dur"]): _balao = {}
	for e in _est: e["t"] = float(e["t"]) + d
	_est = _est.filter(func(e): return float(e["t"]) <= float(e["dur"]))
	for p in _po: p["t"] = float(p["t"]) + d
	_po = _po.filter(func(p): return float(p["t"]) < 0.5)
	if _intro > 0.0: _intro -= d; return
	if autoplay and not done: _robo()
	var forca := 0.0
	for i in 2:
		_brigao(i, d)
		if _segurando(i) and br[i]["est"] in ["livre", "arma"] and float(br[i]["d"]) < BRACO + 6.0: forca += 0.5
	_osv_forca = forca
	if done: return
	tempo -= d
	_socos(d)
	_cadeira(d)
	if br[0]["raiva"] <= 0.0 and br[1]["raiva"] <= 0.0: _fim(true)
	elif brigometro >= 1.0 or tempo <= 0.0: _fim(false)

func _brigao(i: int, d: float) -> void:
	var b: Dictionary = br[i]
	b["t"] = float(b["t"]) + d
	var calmo: bool = float(b["raiva"]) <= 0.0
	match b["est"]:
		"livre":
			var alvo := PERTO + 14.0
			if calmo or done: alvo = LONGE - 30.0
			elif _segurando(i): alvo = BRACO
			var antes: float = b["d"]
			b["d"] = move_toward(antes, alvo, d * (150.0 if alvo > antes else 46.0))
			b["z"] = absf(sin(float(b["t"]) * 9.0)) * 5.0 if absf(alvo - float(b["d"])) > 2.0 else 0.0     # vem pulando de guarda
		"arma":
			b["z"] = 0.0
			b["d"] = move_toward(float(b["d"]), BRACO if _segurando(i) else PERTO, d * 70.0)
			b["tmax"] = float(b["tmax"]) - d
			if float(b["tmax"]) <= 0.0: _bate(i)
		"soco":
			if float(b["t"]) > 0.34: b["est"] = "livre"; b["t"] = 0.0
		"cai":
			var f := float(b["t"])
			if f < 0.35: b["d"] = move_toward(float(b["d"]), LONGE + 22.0, d * 420.0)
			b["z"] = 26.0 * sin(clampf(f / 0.35, 0.0, 1.0) * PI)
			if f - d < 0.35 and f >= 0.35:
				Sfx.play("cai_sentado", -3); _shake = maxf(_shake, 0.5)
				for j in 4: _po.append({"p": Vector2(_x(i) + randf_range(-34, 34), CHAO), "t": 0.0})
			if f > 1.7: b["est"] = "livre"; b["t"] = 0.0; b["z"] = 0.0
	# segurar esfria e cansa
	if done: return
	if _segurando(i) and b["est"] in ["livre", "arma"] and float(b["d"]) < BRACO + 6.0:
		b["raiva"] = maxf(0.0, float(b["raiva"]) - d * 0.050)
		b["folego"] = maxf(0.0, float(b["folego"]) - d * clampf(0.34 - 0.02 * pulso + 0.05 * _hand(), 0.16, 0.45))
		if float(b["folego"]) <= 0.0:
			b["cansou"] = true; Sfx.play("meme_boing", -8)
			_avisa("Cansou o braço! Solte e deixe descansar.")
	else:
		b["folego"] = minf(1.0, float(b["folego"]) + d * 0.55)
		if float(b["folego"]) > 0.35: b["cansou"] = false
		if not calmo and b["est"] == "livre": b["raiva"] = minf(1.0, float(b["raiva"]) + d * 0.010)

func _socos(d: float) -> void:
	_prox_soco -= d
	if _prox_soco > 0.0: return
	var quem := []
	for i in 2:
		if br[i]["est"] == "livre" and float(br[i]["raiva"]) > 0.0 and float(br[i]["d"]) < BRACO + 12.0: quem.append(i)
	if quem.is_empty(): return
	quem.shuffle()
	var n := 2 if (quem.size() == 2 and acertos >= 3 and randf() < 0.3) else 1      # os dois juntos só depois de pegar o jeito
	for j in n: _arma(quem[j])
	_prox_soco = randf_range(1.5, 2.5) + (0.5 if n == 2 else 0.0)

func _arma(i: int) -> void:
	var b: Dictionary = br[i]
	b["est"] = "arma"; b["t"] = 0.0; b["cedo"] = false
	b["tmax"] = clampf(1.15 - 0.03 * acertos + 0.03 * pulso - 0.1 * _hand(), 0.75, 1.3)
	b["dur"] = b["tmax"]
	if acertos < 2: _avisa("TOQUE nele quando o anel fechar no verde: EMPURRÃO!")
	if _balao.is_empty() and randf() < 0.6:
		var g: Array = GRITO.get(b["pid"], [])
		_dizer(i, b["pid"], g[randi() % g.size()] if not g.is_empty() else ["", GRITO_MUDO[randi() % GRITO_MUDO.size()]])

## O polegar encostou no lado i.
func _aperta(i: int) -> void:
	if done or _intro > 0.0: return
	_apertou[i] = _t
	var b: Dictionary = br[i]
	if b["est"] == "arma":
		if float(b["tmax"]) <= JANELA and not b.get("cedo", false): _empurra(i)
		elif not b.get("cedo", false):       # afobou: gasta braço e perde o empurrão deste soco
			b["cedo"] = true; b["folego"] = maxf(0.0, float(b["folego"]) - 0.25)
			if float(b["folego"]) <= 0.0: b["cansou"] = true
			_estoura("CEDO!", _x(i), CHAO - 190.0, 24, Color("c0562a"), 0.6); Sfx.play("meme_boing", -14)

func _empurra(i: int) -> void:
	var b: Dictionary = br[i]
	acertos += 1
	b["est"] = "cai"; b["t"] = 0.0
	b["raiva"] = maxf(0.0, float(b["raiva"]) - 0.27)
	b["folego"] = minf(1.0, float(b["folego"]) + 0.25)
	_shake = 0.6; Input.vibrate_handheld(30)
	Sfx.play("soco_mesa", -6)
	_estoura(["SENTA!", "VAI PRA LÁ!", "TOMA JEITO!"][randi() % 3], _x(i) + (-52.0 if i == 0 else 52.0), CHAO - 150.0, 24, Color("2fb457"))
	if acertos == 1 or randf() < 0.3: _dizer(-1, "osvaldo", OSV[0] if acertos % 2 == 1 else OSV[1])
	if float(b["raiva"]) <= 0.0: _estoura("ESFRIOU!", _x(i), CHAO - 215.0, 26, Color("3f9fe0"), 1.3)

func _bate(i: int) -> void:
	var b: Dictionary = br[i]
	b["est"] = "soco"; b["t"] = 0.0
	if _segurando(i):
		b["folego"] = maxf(0.0, float(b["folego"]) - 0.38)
		if float(b["folego"]) <= 0.0: b["cansou"] = true
		_estoura("SEGUROU!", _x(i) + (40.0 if i == 0 else -40.0), CHAO - 165.0, 22, Color("e8a820"), 0.7)
		Sfx.play("meme_bonk", -10)
		return
	_shake = 1.0; Input.vibrate_handheld(60)
	Sfx.play("soco", -1)
	var o := 1 - i
	if br[o]["est"] in ["livre", "arma"] and float(br[o]["d"]) < BRACO and randf() < 0.45:
		# passou por cima do Osvaldo e pegou no outro
		br[o]["est"] = "cai"; br[o]["t"] = 0.0; br[o]["raiva"] = minf(1.0, float(br[o]["raiva"]) + 0.12)
		brigometro += 0.24
		_estoura("PLAFT!", _x(o), CHAO - 150.0, 42, Color("ff5a3c"))
		_avisa("O %s acertou o %s!" % [_nome(b["pid"]), _nome(br[o]["pid"])])
	else:
		levou += 1; _osv_dor = 0.0; brigometro += 0.18
		_estoura("POW!", MEIO, CHAO - 165.0, 46, Color("ff5a3c"))
		_dizer(-1, "osvaldo", OSV[3])
	brigometro = minf(1.0, brigometro)

func _cadeira(d: float) -> void:
	if cadeira.is_empty():
		_prox_cadeira -= d
		if _prox_cadeira <= 0.0:
			var esq := randf() < 0.5
			cadeira = {"p": Vector2(-30.0 if esq else 718.0, 150.0), "v": Vector2(205.0 if esq else -205.0, -120.0), "rot": 0.0}
			_prox_cadeira = randf_range(10.0, 15.0); Sfx.play("ooh", -8)
		return
	cadeira["v"] = Vector2(cadeira["v"]) + Vector2(0, 150) * d
	cadeira["p"] = Vector2(cadeira["p"]) + Vector2(cadeira["v"]) * d
	cadeira["rot"] = float(cadeira["rot"]) + d * 7.0
	var p: Vector2 = cadeira["p"]
	if absf(p.x - MEIO) < 26.0 and p.y > 170.0:
		cadeira = {}; _osv_dor = 0.0; brigometro = minf(1.0, brigometro + 0.12); _shake = 1.0
		Sfx.play("cadeira", -2); _estoura("CRÁS!", MEIO, CHAO - 180.0, 44, Color("ff9a1f")); _dizer(-1, "osvaldo", OSV[2])

func _fim(win: bool) -> void:
	if done: return
	done = true; ganhou = win; _dedos.clear(); _tecla = [false, false]
	for b in br:
		if b["est"] in ["arma", "soco"]: b["est"] = "livre"
	_dica = "Os dois esfriaram e pediram uma pra fazer as pazes. No fiado." if win else "Virou bangue-bangue! Mesa no chão e copo voando."
	_dica_t = _t
	_dizer(-1, "osvaldo", OSV[4] if win else OSV[5], 3.0)
	_estoura("APARTOU!" if win else "VIROU BAGUNÇA!", MEIO, 96.0, 44, Color("2fb457") if win else Color("8a4ce0"), 2.6)
	Sfx.play("vitoria" if win else "fracasso", -6)
	if not win: Sfx.play("caixa_quebra", -6)
	await get_tree().create_timer(2.8).timeout
	if is_inside_tree(): finished.emit({"win": win, "score": acertos, "ok": acertos, "levou": levou, "cadeiras": cadeiras})

func _robo() -> void:
	for i in 2:
		var b: Dictionary = br[i]
		if b["est"] == "arma" and float(b["tmax"]) < 0.25: _aperta(i)
		_tecla[i] = b["est"] == "livre" and float(b["folego"]) > (0.15 if _tecla[i] else 0.6)
	if not cadeira.is_empty() and absf(float(cadeira["p"].x) - MEIO) < 110.0: _pega_cadeira()

func _pega_cadeira() -> void:
	_estoura("PEGOU!", cadeira["p"].x, cadeira["p"].y, 32, Color("2fb457")); cadeira = {}; cadeiras += 1
	Sfx.play("meme_tada", -6); _avisa("Pegou a cadeira no ar! O bar aplaudiu.")

# ------------------------------------------------------------ TOQUE (dois polegares)
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree(): return
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: return      # eco do toque: o Godot manda o "clique" antes do toque
	if e is InputEventScreenTouch: _so_toque = true; _toque(e.index, e.position, e.pressed)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not _so_toque: _toque(-1, e.position, e.pressed)
	elif e is InputEventKey and not e.echo and e.keycode in [KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D, KEY_L]:
		var i := 0 if e.keycode in [KEY_LEFT, KEY_A] else 1
		_tecla[i] = e.pressed
		if e.pressed: _aperta(i)

## Trocou de app ou a tela perdeu o foco: nenhum dedo fica preso.
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT: _dedos.clear(); _tecla = [false, false]

func _toque(id: int, p: Vector2, on: bool) -> void:
	if not on: _dedos.erase(id); return
	if done: return
	if not cadeira.is_empty() and p.distance_to(_p(cadeira["p"])) < 62.0: _pega_cadeira(); return
	var i := 0 if p.x < _p(Vector2(MEIO, 0)).x else 1
	_dedos[id] = i; _aperta(i)

# ------------------------------------------------------------ DESENHO
func _p(v: Vector2) -> Vector2: return _off + v * _k

func _draw() -> void:
	var W := size.x; var H := size.y
	_k = maxf(W / 688.0, H / 384.0)
	_off = Vector2((W - 688.0 * _k) / 2.0, H - 384.0 * _k)
	var sh := Vector2(randf_range(-6, 6), randf_range(-4, 4)) * _shake
	draw_set_transform(sh)
	if _bg: draw_texture_rect(_bg, Rect2(_off, Vector2(688, 384) * _k), false, Color(1.08, 1.02, 0.98).lerp(Color(1.15, 0.72, 0.62), brigometro * 0.7))
	for p in _po: draw_circle(_p(p["p"]) + Vector2(0, -4), (5.0 + 16.0 * float(p["t"])) * _k, Color(0.8, 0.72, 0.6, 0.45 * (1.0 - float(p["t"]) * 2.0)))
	_desenha_osvaldo()
	for i in 2: _desenha_brigao(i)
	if not cadeira.is_empty() and _tex.has("cadeira"):
		var cp := _p(cadeira["p"])
		draw_arc(cp, 48.0 + 5.0 * sin(_t * 14.0), 0, TAU, 36, Color(UiTheme.YELLOW, 0.9), 4.0, true)
		draw_set_transform(cp + sh, float(cadeira["rot"]), Vector2.ONE * _k)
		draw_texture(_tex["cadeira"], -Vector2(48, 48)); draw_set_transform(sh)
		_text("TOCA!", cp + Vector2(0, 66), 17, UiTheme.YELLOW)
	draw_set_transform(Vector2.ZERO)
	for i in 2: _polegar(i, W, H)
	if not _balao.is_empty():
		var q: int = _balao["quem"]
		var bx := MEIO if q < 0 else _x(q)
		var pt := _p(Vector2(bx, CHAO - 152.0))
		pt.x = clampf(pt.x, 120.0, W - 120.0)
		MgUi.balao(self, pt, _balao["txt"], 230.0, 16, 0, clampf(float(_balao["t"]) / 0.15, 0, 1), Color("3a2012") if q < 0 else Color("a8322a"))
	_hud(W, H)
	for e in _est: MgUi.estouro(self, _p(e["p"]), e["txt"], e["fs"], e["cor"], e["t"], e["dur"])

func _sombra(x: float, r: float) -> void:
	var tr := _p(Vector2(x, CHAO))
	draw_colored_polygon(_elipse(tr, r * _k, r * 0.24 * _k), Color(0, 0, 0, 0.42))
func _elipse(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 20: o.append(c + Vector2(cos(TAU * i / 20.0) * rx, sin(TAU * i / 20.0) * ry))
	return o

## Desenha o quadro q (célula cw x 144, pé na base) com o pé em (x, CHAO - z).
func _boneco(pid: String, q: int, cw: float, x: float, z: float, dir: float, mod := Color.WHITE, esc := 1.16) -> void:
	if not _tex.has(pid): return
	var s := esc * _k
	var pe := _p(Vector2(x, CHAO - z + 4.0))
	var r := Rect2(pe.x - cw * s / 2.0, pe.y - 144.0 * s, cw * s, 144.0 * s)
	if dir < 0.0: r.size.x = -r.size.x       # largura negativa espelha sem mudar a posição
	draw_texture_rect_region(_tex[pid], r, Rect2(q * cw, 0, cw, 144), mod)

func _desenha_osvaldo() -> void:
	_sombra(MEIO, 46.0)
	var q := 0
	if done and ganhou: q = 9
	elif _osv_dor < 0.6: q = 6 + int(_osv_dor / 0.15) % 4
	elif _osv_forca > 0.0: q = [1, 2, 3, 4, 5, 4, 3, 2][int(_t * 11.0) % 8]
	else: q = [0, 1][int(_t * 2.0) % 2]
	var tr := sin(_t * 50.0) * 1.2 if _osv_forca > 0.0 else 0.0
	_boneco("osvaldo", q, 208.0, MEIO + tr, 0.0, 1.0, Color(1.3, 0.8, 0.75) if _osv_dor < 0.25 else Color.WHITE)

func _desenha_brigao(i: int) -> void:
	var b: Dictionary = br[i]
	var x := _x(i); var dir := 1.0 if i == 0 else -1.0
	var calmo: bool = float(b["raiva"]) <= 0.0
	var q: int = [0, 1, 2, 1][int(float(b["t"]) * (3.0 if calmo else 8.0)) % 4]
	var mod := Color.WHITE
	match b["est"]:
		"arma":
			var f: float = 1.0 - float(b["tmax"]) / float(b.get("dur", 1.0))
			q = 4 + clampi(int(f * 3.0), 0, 2)
			mod = Color.WHITE.lerp(Color(1.6, 0.7, 0.6), 0.5 + 0.5 * sin(_t * 26.0))
			x += sin(_t * 60.0) * 1.5
		"soco": q = 7 if float(b["t"]) < 0.12 else 8; x += dir * 14.0
		"cai": q = 9 if float(b["t"]) < 0.2 else (10 if float(b["t"]) < 0.35 else 11)
	_sombra(x, 34.0 - minf(float(b["z"]) * 0.4, 12.0))
	_boneco(b["pid"], q, 176.0, x, b["z"], dir, mod)
	if b["est"] == "cai" and float(b["t"]) > 0.35:      # estrelinhas de quem caiu sentado
		for j in 3:
			var a := _t * 5.0 + j * TAU / 3.0
			_text("★", _p(Vector2(x + cos(a) * 26.0, CHAO - 96.0 + sin(a) * 7.0)), 16, UiTheme.YELLOW)
	if b["est"] == "arma":
		var c := _p(Vector2(x, CHAO - 86.0))
		var bom: bool = float(b["tmax"]) <= JANELA and not b.get("cedo", false)
		draw_arc(c, 30.0, 0, TAU, 36, Color(0, 0, 0, 0.5), 9.0, true)
		draw_arc(c, 30.0, 0, TAU, 36, Color("3ddc6a") if bom else Color(1, 1, 1, 0.8), 5.0, true)
		draw_arc(c, 30.0 + 70.0 * maxf(0.0, float(b["tmax"]) - JANELA * 0.4), 0, TAU, 40, Color("3ddc6a") if bom else Color("ff5a3c"), 5.0, true)
		_text("AGORA!" if bom else "!", c + Vector2(0, 8), 22 if bom else 30, Color("d8ffd8") if bom else Color("ffd0c0"))
	# raiva em cima da cabeça
	if not done:
		var h := _p(Vector2(x, CHAO - 150.0 - (0.0 if b["est"] != "cai" else -50.0)))
		var r := Rect2(h.x - 44, h.y - 4, 88, 13)
		draw_rect(r.grow(2), Color("1a0e08")); draw_rect(r, Color("4a3a30"))
		draw_rect(Rect2(r.position, Vector2(88.0 * float(b["raiva"]), 12)), Color("3f9fe0").lerp(Color("f03a1c"), clampf(float(b["raiva"]) * 1.2, 0, 1)))
		_text("CALMO" if calmo else "RAIVA", h + Vector2(0, -9), 14, Color.WHITE)

func _polegar(i: int, W: float, H: float) -> void:
	if done: return
	var b: Dictionary = br[i]
	var c := Vector2(50.0 if i == 0 else W - 50.0, H - 50.0)
	var on := _segurando(i)
	draw_circle(c, 43, Color(0.08, 0.05, 0.03, 0.75))
	draw_circle(c, 32 if on else 35, Color("b8452f") if b["cansou"] else (Color("2f8f46") if on else Color("c98a2a")))
	draw_arc(c, 39, -PI / 2, -PI / 2 + TAU * float(b["folego"]), 40, Color("ff4a30") if float(b["folego"]) < 0.3 else Color("7fe08a"), 6.0, true)
	_text("CANSOU" if b["cansou"] else "SEGURA", c + Vector2(0, 5), 14, Color.WHITE); Pc.tecla(self, c - Vector2(0, 52), ["A", "D"][i])
	_text("fôlego", c + Vector2(0, 21), 13, Color(1, 1, 1, 0.8))

func _hud(W: float, H: float) -> void:
	MgUi.faixa(self, 0, 46, W, 0.72)
	_text("APARTA A BRIGA: %s x %s" % [_nome(pa).to_upper(), _nome(pb).to_upper()], Vector2(W / 2, 19), 17, UiTheme.YELLOW)
	var bw := minf(280.0, W * 0.36); var bx := W / 2 - bw / 2
	draw_rect(Rect2(bx - 2, 25, bw + 4, 15), Color("1a0e08")); draw_rect(Rect2(bx, 27, bw, 11), Color("4a3a30"))
	draw_rect(Rect2(bx, 27, bw * brigometro, 11), Color("e8b020").lerp(Color("f03a1c"), brigometro))
	_text("BRIGÔMETRO", Vector2(bx - 62, 38), 14, UiTheme.CREAM)
	_text("%ds" % int(ceil(maxf(0.0, tempo))), Vector2(bx + bw + 32, 39), 18, UiTheme.CREAM if tempo > 10.0 else UiTheme.RED.lightened(0.3))
	if _t - _dica_t < 3.2 or done:
		_dica = Pc.t(_dica)
		var fs := MgUi.cabe(_dica, W - 260, 17)
		var w := _font.get_string_size(_dica, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var st := StyleBoxFlat.new(); st.bg_color = Color(0.12, 0.07, 0.04, 0.88); st.set_corner_radius_all(12); st.border_color = UiTheme.YELLOW; st.set_border_width_all(2)
		draw_style_box(st, Rect2(W / 2 - w / 2 - 14, H - 32, w + 28, 28))
		draw_string(_font, Vector2(W / 2 - w / 2, H - 12), _dica, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTheme.CREAM)

func _text(s: String, c: Vector2, fs: int, col: Color) -> void:
	s = Pc.t(s)
	fs = maxi(fs, 13)
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.9))
	draw_string(_font, c - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
